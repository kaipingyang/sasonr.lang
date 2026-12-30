test_that("syntax conditions carry the classes, fields and message", {
  e <- tryCatch(lang_abort_syntax("bad token", 3L, 7L, "x"), error = identity)
  expect_identical(
    class(e),
    c("sasonr_syntax_error", "sasonr_error", "rlang_error", "error", "condition")
  )
  expect_identical(conditionMessage(e), "Syntax error: bad token (SAS line 3)")
  expect_identical(e$sas_line, 3L)
  expect_identical(e$sas_col, 7L)
  expect_identical(e$sas_token, "x")
  e <- tryCatch(lang_abort_syntax("bad"), error = identity)
  expect_identical(conditionMessage(e), "Syntax error: bad")
})

test_that("unsupported conditions carry the classes and message", {
  e <- tryCatch(lang_abort_unsupported("feature", 2L), error = identity)
  expect_s3_class(e, c("sasonr_unsupported", "sasonr_error"))
  expect_identical(conditionMessage(e), "Unsupported: feature (SAS line 2)")
  expect_identical(e$sas_line, 2L)
})

test_that("numbered syntax conditions carry the classes, fields and message", {
  e <- tryCatch(
    lang_abort_syntax_numbered(
      "Expecting an arithmetic operator. (ERROR 388-185)",
      4L,
      12L,
      ")",
      also = "ERROR 76-322: Syntax error, statement will be ignored."
    ),
    error = identity
  )
  expect_identical(
    class(e),
    c("sasonr_syntax_error", "sasonr_error", "rlang_error", "error", "condition")
  )
  expect_identical(
    conditionMessage(e),
    "Syntax error: Expecting an arithmetic operator. (ERROR 388-185) (SAS line 4)"
  )
  expect_identical(e$sas_line, 4L)
  expect_identical(e$sas_col, 12L)
  expect_identical(e$sas_token, ")")
  expect_identical(e$sas_also, "ERROR 76-322: Syntax error, statement will be ignored.")
  expect_true(e$sas_wrap)
  expect_null(e$sas_syserr)
  e <- tryCatch(lang_abort_syntax_numbered("bad (ERROR 22-322)", NULL, NULL, ";"), error = identity)
  expect_identical(conditionMessage(e), "Syntax error: bad (ERROR 22-322)")
})
