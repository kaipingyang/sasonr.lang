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
