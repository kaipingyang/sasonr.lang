# Format specifications ----------------------------------------------------
#
# The syntax of a format or informat specification in program text
# (`name w.d`, `$name w.`, `w.d`) and of the format argument of the PUT and
# INPUT functions.  What a format does is not part of the language layer.

# A format specification at the cursor: `$` (adjacent), then a name with its
# period or a number with a period.
is_format_ahead <- function(p) {
  k <- 0L
  if (is_op(p, "$")) {
    if (!tk_adjacent(p, 0L, 1L)) {
      return(FALSE)
    }
    k <- 1L
  }
  t <- tk_type(p, k)
  if (t == "num") {
    return(grepl(".", tk_val(p, k), fixed = TRUE))
  }
  if (t == "name") {
    if (tk_type(p, k + 1L) == "dot" && tk_adjacent(p, k, k + 1L)) {
      return(TRUE)
    }
    if (
      tk_type(p, k + 1L) == "num" && tk_adjacent(p, k, k + 1L) && startsWith(tk_val(p, k + 1L), ".")
    ) {
      return(TRUE)
    }
  }
  FALSE
}

# The format specification at the cursor: list(name, w, d, char, text)
# (`w`, `d` NA when absent; `text` as written back, e.g. "$char8.").
parse_format <- function(p) {
  line <- tk_line(p)
  char <- FALSE
  if (is_op(p, "$")) {
    char <- TRUE
    advance(p)
  }
  name <- ""
  w <- NA_integer_
  d <- NA_integer_
  if (tk_type(p) == "num") {
    parts <- strsplit(tk_val(p), ".", fixed = TRUE)[[1]]
    w <- as.integer(parts[1])
    if (length(parts) > 1 && nzchar(parts[2])) {
      d <- as.integer(parts[2])
    }
    advance(p)
  } else if (tk_type(p) == "name") {
    sp <- split_trailing_digits(tk_low(p))
    name <- sp$base
    w <- sp$width
    advance(p)
    if (tk_type(p) == "dot" && tk_adjacent(p, -1L, 0L)) {
      advance(p)
      if (tk_type(p) == "num" && tk_adjacent(p, -1L, 0L) && !grepl(".", tk_val(p), fixed = TRUE)) {
        d <- as.integer(tk_val(p))
        advance(p)
      }
    } else if (tk_type(p) == "num" && tk_adjacent(p, -1L, 0L) && startsWith(tk_val(p), ".")) {
      d <- as.integer(substring(tk_val(p), 2L))
      advance(p)
    } else if (isTRUE(p$fmt_no_period) && tk_type(p) == "rbrace") {
      # a format in brackets (PROC FORMAT label [fmt]) needs no period
    } else {
      lang_abort_syntax("a format name must end with a period", line)
    }
  } else {
    lang_abort_syntax(paste("expected a format but found", tok_desc(p)), line)
  }
  text <- paste0(if (char) "$", name, if (!is.na(w)) w, ".", if (!is.na(d)) d)
  list(name = name, w = w, d = d, char = char, text = text)
}


# "date9" -> list(base = "date", width = 9L); no trailing digits: width NA.
split_trailing_digits <- function(s) {
  cp <- utf8ToInt(s)
  is_digit <- cp >= 48L & cp <= 57L
  k <- length(cp)
  while (k > 0 && is_digit[k]) {
    k <- k - 1L
  }
  base <- if (k > 0) intToUtf8(cp[seq_len(k)]) else ""
  digits <- if (k < length(cp)) intToUtf8(cp[(k + 1L):length(cp)]) else ""
  list(base = base, width = if (nzchar(digits)) as.integer(digits) else NA_integer_)
}

# The second argument of PUT(x, format [-l|-r|-c]) and INPUT(s, [?|??]
# informat), from the token after the first argument up to and including the
# closing parenthesis: list(fmt, qq, align) (`fmt` as parse_format() gives
# it, `qq` "", "?" or "??", `align` NULL or "l", "r", "c").  `name` is "put"
# or "input", `line` the line of the call.
parse_put_input_format <- function(p, name, line) {
  # PUT(x) / INPUT(s): the parser expects an operator at `)` and ignores the
  # statement
  if (tk_type(p) == "rparen") {
    lang_abort_syntax_numbered(
      "Expecting an arithmetic operator. (ERROR 388-185)",
      line,
      tk_col(p),
      ")",
      also = "ERROR 76-322: Syntax error, statement will be ignored."
    )
  }
  if (tk_type(p) != "comma") {
    lang_abort_syntax(paste0("expected ',' and a format in ", toupper(name), "()"), line)
  }
  advance(p)
  qq <- ""
  if (name == "input" && is_op(p, "?")) {
    qq <- if (is_op(p, "?", 1L) && tk_adjacent(p, 0L, 1L)) "??" else "?"
    advance(p, nchar(qq))
  }
  if (!is_format_ahead(p) && !(is_op(p, "$") && tk_type(p, 1L) %in% c("num", "dot"))) {
    lang_abort_syntax(paste0("expected a format in ", toupper(name), "()"), line)
  }
  fmt <- parse_format(p)
  align <- NULL
  if (
    name == "put" &&
      is_op(p, "-") &&
      tk_type(p, 1L) == "name" &&
      tk_low(p, 1L) %in% c("l", "r", "c")
  ) {
    align <- tk_low(p, 1L)
    advance(p, 2L)
  }
  expect_type(p, "rparen", paste0("')' to close ", toupper(name), "()"))
  list(fmt = fmt, qq = qq, align = align)
}
