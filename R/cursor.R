# The token cursor of the statement parsers: a parser state over a token
# table (sas_lex()) and the functions that read, test and consume its tokens.

new_parser <- function(tokens) {
  p <- new.env(parent = emptyenv())
  p$type <- tokens$type
  p$value <- tokens$value
  p$low <- tolower(tokens$value)
  p$line <- tokens$line
  p$col <- tokens$col
  p$n <- nrow(tokens)
  p$pos <- 1L
  p$arrays <- character()
  p$where_ctx <- FALSE
  # variables named so far (recorded only during the statement-level error
  # recovery of errors.R: the variables compiled when a statement fails)
  p$seen <- NULL
  p
}

tk_type <- function(p, k = 0L) {
  j <- p$pos + k
  if (j > p$n) "eof" else p$type[j]
}
tk_val <- function(p, k = 0L) {
  j <- p$pos + k
  if (j > p$n) "" else p$value[j]
}
tk_low <- function(p, k = 0L) {
  j <- p$pos + k
  if (j > p$n) "" else p$low[j]
}
tk_line <- function(p, k = 0L) {
  if (p$n == 0) {
    return(NA_integer_)
  }
  p$line[min(p$pos + k, p$n)]
}
# An integer constant: a number token with no decimal point or exponent
# (where the grammar takes an integer constant, `2.5` is a syntax error, not 2).
tk_int <- function(p, k = 0L) tk_type(p, k) == "num" && grepl("^[0-9]+$", tk_val(p, k))
# (tk_type() and tk_val() inlined: these two run several times per token)
is_kw <- function(p, kw, k = 0L) {
  j <- p$pos + k
  j <= p$n && p$type[j] == "name" && match(p$low[j], kw, 0L) > 0L
}
is_op <- function(p, op, k = 0L) {
  j <- p$pos + k
  j <= p$n && p$type[j] == "op" && match(p$value[j], op, 0L) > 0L
}
advance <- function(p, k = 1L) {
  p$pos <- p$pos + k
  invisible(p)
}
at_eof <- function(p) p$pos > p$n

tok_desc <- function(p, k = 0L) {
  if (tk_type(p, k) == "eof") "end of program" else paste0("'", tk_val(p, k), "'")
}

expect_type <- function(p, type, what = type) {
  if (tk_type(p) != type) {
    lang_abort_syntax(paste0("expected ", what, " but found ", tok_desc(p)), tk_line(p))
  }
  advance(p)
}
expect_semi <- function(p, what = "statement") {
  if (tk_type(p) != "semi") {
    lang_abort_syntax(paste0("expected ';' to end ", what, " but found ", tok_desc(p)), tk_line(p))
  }
  advance(p)
}
expect_kw <- function(p, kw) {
  if (!is_kw(p, kw)) {
    lang_abort_syntax(paste0("expected ", toupper(kw), " but found ", tok_desc(p)), tk_line(p))
  }
  advance(p)
}

# Two tokens touch (no whitespace between them).
tk_adjacent <- function(p, k1 = 0L, k2 = 1L) {
  a <- p$pos + k1
  b <- p$pos + k2
  if (b > p$n) {
    return(FALSE)
  }
  p$line[a] == p$line[b] && p$col[b] == p$col[a] + nchar(p$value[a])
}

tk_col <- function(p, k = 0L) {
  if (p$n == 0) {
    return(NA_integer_)
  }
  p$col[min(p$pos + k, p$n)]
}
