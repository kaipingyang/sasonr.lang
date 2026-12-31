# Data set options ---------------------------------------------------------
#
# The syntax of the data set options after a data set name: values, variable
# lists and the WHERE= condition.  The options of the DATA step, WHERE and
# PROC SQL use the same syntax.  The layer knows only the tokens: it does not
# interpret the options.
#
# WHERE= needs an expression parser that belongs to the caller (the DATA step
# parser or the SQL parser).  `parse_where` is that parser, as a function of
# the cursor, called at the same token.  Without one WHERE= fails loud.

parse_ds_options <- function(p, context, parse_where = NULL) {
  advance(p)
  opts <- list()
  while (tk_type(p) != "rparen") {
    line <- tk_line(p)
    if (tk_type(p) != "name" || !is_op(p, "=", 1L)) {
      lang_abort_syntax(paste("expected a data set option but found", tok_desc(p)), line)
    }
    opt <- tk_low(p)
    advance(p, 2L)
    if (opt %in% c("keep", "drop")) {
      items <- list()
      n <- 0L
      while (tk_type(p) == "name" && !is_op(p, "=", 1L)) {
        n <- n + 1L
        items[n] <- list(parse_varlist_item(p))
      }
      opts[[opt]] <- items
    } else if (opt == "rename") {
      opts$rename <- parse_rename_pairs(p, paren = TRUE)
    } else if (opt == "where") {
      expect_type(p, "lparen", "'(' after WHERE=")
      if (!is.function(parse_where)) {
        lang_abort_unsupported("WHERE= without a parse_where expression parser", line)
      }
      opts$where <- parse_where(p)
      expect_type(p, "rparen", "')'")
    } else if (opt == "in" && context == "input") {
      opts$in_var <- tk_low(p)
      expect_type(p, "name", "a variable name after IN=")
    } else if (opt == "label" && context == "data_output") {
      # the data set label of a DATA step output (at most 256 characters)
      if (!tk_type(p) %in% c("str", "str_macro")) {
        lang_abort_syntax("expected a quoted label after LABEL=", line)
      }
      opts$label <- substr(tk_val(p), 1L, 256L)
      advance(p)
    } else if (opt %in% c("firstobs", "obs") && context == "input") {
      # n, nK / nM / nG / nT (multiples of 1024), MIN or MAX (the largest count);
      # MIN is 1 for FIRSTOBS= and 0 for OBS=
      if (tk_type(p) == "name" && tk_low(p) %in% c("min", "max")) {
        opts[[opt]] <- if (tk_low(p) == "min") (if (opt == "firstobs") 1 else 0) else 2^63 - 1
        advance(p)
      } else {
        v <- as.numeric(tk_val(p))
        expect_type(p, "num", "a number")
        if (tk_type(p) == "name" && tk_adjacent(p, -1L, 0L)) {
          k <- match(tk_low(p), c("k", "m", "g", "t"))
          if (is.na(k)) {
            lang_abort_syntax(
              paste0("invalid value for data set option ", toupper(opt), "="),
              line
            )
          }
          v <- v * 1024^k
          advance(p)
        }
        opts[[opt]] <- v
      }
    } else {
      lang_abort_unsupported(
        paste0("data set option ", toupper(opt), "= on ", sub("data_", "", context), " data set"),
        line
      )
    }
  }
  advance(p)
  opts
}

# Variable-list items shared by OF lists, KEEP= and DROP=.
parse_varlist_item <- function(p) {
  nm <- tk_low(p)
  if (tk_type(p, 1L) == "lbrace" && is_op(p, "*", 2L) && tk_type(p, 3L) == "rbrace") {
    advance(p, 4L)
    return(list(kind = "array", name = nm))
  }
  if (is_op(p, "-", 1L) && is_op(p, "-", 2L) && tk_type(p, 3L) == "name") {
    to <- tk_low(p, 3L)
    advance(p, 4L)
    return(list(kind = "pos_range", from = nm, to = to))
  }
  if (is_op(p, "-", 1L) && tk_type(p, 2L) == "name") {
    to <- tk_low(p, 2L)
    text <- tk_val(p)
    advance(p, 3L)
    return(list(kind = "range", from = nm, to = to, text = text))
  }
  if (is_op(p, ":", 1L) && tk_adjacent(p, 0L, 1L)) {
    advance(p, 2L)
    return(list(kind = "prefix", prefix = nm))
  }
  advance(p)
  if (nm %in% c("_numeric_", "_character_", "_all_")) {
    return(list(kind = "special", name = nm))
  }
  list(kind = "name", name = nm, text = tk_val(p, -1L))
}

parse_rename_pairs <- function(p, paren) {
  if (paren) {
    expect_type(p, "lparen", "'(' after RENAME=")
  }
  out <- character()
  while (tk_type(p) == "name" && is_op(p, "=", 1L) && tk_type(p, 2L) == "name") {
    out[tk_low(p)] <- tk_low(p, 2L)
    advance(p, 3L)
  }
  if (paren) {
    expect_type(p, "rparen", "')'")
  }
  out
}
