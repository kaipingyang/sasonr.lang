test_that("the cursor reads, tests and consumes tokens", {
  p <- new_parser(sas_lex("data a;\n  x = 12 ;"))
  expect_identical(tk_type(p), "name")
  expect_identical(tk_low(p), "data")
  expect_true(is_kw(p, c("set", "data")))
  advance(p)
  expect_identical(tk_val(p), "a")
  expect_true(tk_adjacent(p))
  expect_identical(tok_desc(p, 1L), "';'")
  expect_type(p, "name")
  expect_semi(p)
  expect_identical(c(tk_line(p), tk_col(p)), c(2L, 3L))
  expect_true(is_op(p, "=", 1L))
  expect_true(tk_int(p, 2L))
  expect_false(tk_adjacent(p, 2L, 3L))
  advance(p, 3L)
  expect_kw_err <- tryCatch(expect_kw(p, "run"), error = identity)
  expect_s3_class(expect_kw_err, "sasonr_syntax_error")
  expect_identical(
    conditionMessage(expect_kw_err),
    "Syntax error: expected RUN but found ';' (SAS line 2)"
  )
  advance(p)
  expect_true(at_eof(p))
  expect_identical(tk_type(p), "eof")
  expect_identical(tok_desc(p), "end of program")
  e <- tryCatch(expect_semi(p), error = identity)
  expect_identical(
    conditionMessage(e),
    "Syntax error: expected ';' to end statement but found end of program (SAS line 2)"
  )
})

test_that("an empty token table has no line or column", {
  p <- new_parser(sas_lex(""))
  expect_true(at_eof(p))
  expect_identical(tk_line(p), NA_integer_)
  expect_identical(tk_col(p), NA_integer_)
})
