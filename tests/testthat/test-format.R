cursor_at <- function(src, k) {
  p <- new_parser(sas_lex(src))
  advance(p, k)
  p
}

test_that("format specifications are recognised and read", {
  expect_true(is_format_ahead(cursor_at("put x date9.;", 2L)))
  expect_true(is_format_ahead(cursor_at("put x $char8.;", 2L)))
  expect_true(is_format_ahead(cursor_at("put x 8.2;", 2L)))
  expect_false(is_format_ahead(cursor_at("put x y;", 2L)))
  expect_false(is_format_ahead(cursor_at("put x 8;", 2L)))
  expect_identical(
    parse_format(cursor_at("put x date9.;", 2L)),
    list(name = "date", w = 9L, d = NA_integer_, char = FALSE, text = "date9.")
  )
  expect_identical(
    parse_format(cursor_at("put x $char8.;", 2L)),
    list(name = "char", w = 8L, d = NA_integer_, char = TRUE, text = "$char8.")
  )
  expect_identical(
    parse_format(cursor_at("put x comma9.2;", 2L)),
    list(name = "comma", w = 9L, d = 2L, char = FALSE, text = "comma9.2")
  )
  expect_identical(
    parse_format(cursor_at("put x 8.2;", 2L)),
    list(name = "", w = 8L, d = 2L, char = FALSE, text = "8.2")
  )
  e <- tryCatch(parse_format(cursor_at("put x best;", 2L)), error = identity)
  expect_identical(
    conditionMessage(e),
    "Syntax error: a format name must end with a period (SAS line 1)"
  )
  e <- tryCatch(parse_format(cursor_at("put x ';", 2L)), error = identity)
  expect_s3_class(e, "sasonr_syntax_error")
})

test_that("the format argument of PUT and INPUT", {
  p <- cursor_at("put(x, 8.2 -l)", 3L)
  f <- parse_put_input_format(p, "put", 1L)
  expect_identical(f$fmt$text, "8.2")
  expect_identical(f$qq, "")
  expect_identical(f$align, "l")
  expect_true(at_eof(p))
  p <- cursor_at("input(s, ?? comma9.2)", 3L)
  f <- parse_put_input_format(p, "input", 1L)
  expect_identical(f$qq, "??")
  expect_null(f$align)
  expect_identical(names(f), c("fmt", "qq", "align"))
  expect_identical(parse_put_input_format(cursor_at("input(s, ? 8.)", 3L), "input", 1L)$qq, "?")
  e <- tryCatch(parse_put_input_format(cursor_at("put(x)", 3L), "put", 1L), error = identity)
  expect_identical(
    conditionMessage(e),
    "Syntax error: Expecting an arithmetic operator. (ERROR 388-185) (SAS line 1)"
  )
  expect_identical(e$sas_col, 6L)
  expect_identical(e$sas_also, "ERROR 76-322: Syntax error, statement will be ignored.")
  e <- tryCatch(parse_put_input_format(cursor_at("put(x 8.)", 3L), "put", 1L), error = identity)
  expect_identical(
    conditionMessage(e),
    "Syntax error: expected ',' and a format in PUT() (SAS line 1)"
  )
  e <- tryCatch(parse_put_input_format(cursor_at("put(x, y)", 3L), "put", 1L), error = identity)
  expect_identical(conditionMessage(e), "Syntax error: expected a format in PUT() (SAS line 1)")
  e <- tryCatch(parse_put_input_format(cursor_at("put(x, 8. -z)", 3L), "put", 1L), error = identity)
  expect_s3_class(e, "sasonr_syntax_error")
})
