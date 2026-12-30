test_that("infix operators carry their binding power and kind per context", {
  o <- sas_infix("binary", "or", "or", "data")
  expect_identical(
    o,
    list(
      kind = "binary",
      op = "or",
      bp = 10L,
      right = FALSE,
      cond = FALSE,
      excl = FALSE,
      ntok = 1L,
      negate = FALSE
    )
  )
  expect_identical(sas_infix("binary", "**", "**", "where")$bp, 100L)
  expect_true(sas_infix("binary", "**", "**", "sql")$right)
  expect_true(sas_infix("in", "in", "in", "data")$cond)
  expect_false(sas_infix("in", "in", "in", "data")$excl)
  expect_true(sas_infix("in", "in", "in", "sql")$excl)
  expect_identical(sas_infix("in", "in", "in", "where", ntok = 2L, negate = TRUE)$ntok, 2L)
  expect_null(sas_infix("binary", "min", "min", "sql"))
  expect_null(sas_infix("between", "between", "between", "data"))
})

test_that("the loop state follows the operator applied", {
  expect_identical(
    sas_op_after(sas_infix("cmp", "=", "cmp", "data")),
    list(cond_bp = NA_integer_, used = "cmp")
  )
  expect_identical(
    sas_op_after(sas_infix("in", "in", "in", "data")),
    list(cond_bp = 50L, used = "cond")
  )
  expect_identical(
    sas_op_after(sas_infix("in", "in", "in", "sql")),
    list(cond_bp = 40L, used = "excl")
  )
  expect_identical(
    sas_op_after(sas_infix("binary", "+", "+", "sql")),
    list(cond_bp = NA_integer_, used = "")
  )
})

test_that("operators that may not follow a condition are syntax errors", {
  p <- new_parser(sas_lex("+"))
  st <- sas_op_after(sas_infix("in", "in", "in", "data"))
  e <- tryCatch(sas_op_check(st, sas_infix("binary", "+", "+", "data"), p), error = identity)
  expect_s3_class(e, "sasonr_syntax_error")
  expect_identical(
    conditionMessage(e),
    "Syntax error: unexpected '+' after a condition (IN, BETWEEN, LIKE, CONTAINS or IS) (SAS line 1)"
  )
  st <- list(cond_bp = NA_integer_, used = "cmp")
  e <- tryCatch(sas_op_check(st, sas_infix("in", "in", "in", "sql"), p), error = identity)
  expect_match(conditionMessage(e), "a condition cannot take a comparison", fixed = TRUE)
  st <- sas_op_after(sas_infix("in", "in", "in", "sql"))
  e <- tryCatch(sas_op_check(st, sas_infix("cmp", "=", "cmp", "sql"), p), error = identity)
  expect_s3_class(e, "sasonr_syntax_error")
  expect_null(sas_op_check(
    list(cond_bp = NA_integer_, used = ""),
    sas_infix("cmp", "=", "cmp", "data"),
    p
  ))
})

test_that("prefix operators follow the rules of their context", {
  p <- new_parser(sas_lex("not"))
  expect_identical(sas_prefix_op("not", "data", 1L, p)$bp, 90L)
  expect_identical(sas_prefix_op("not", "sql", 1L, p)$bp, 40L)
  e <- tryCatch(sas_prefix_op("not", "sql", 70L, p), error = identity)
  expect_identical(
    conditionMessage(e),
    "Syntax error: unexpected 'not' inside an operand (SAS line 1)"
  )
  e <- tryCatch(sas_prefix_op("not", "where", 1L, p, operand_of = "**"), error = identity)
  expect_s3_class(e, "sasonr_syntax_error")
  e <- tryCatch(sas_prefix_op("not", "where", 1L, p, operand_of = "+"), error = identity)
  expect_s3_class(e, "sasonr_unsupported")
  expect_identical(
    conditionMessage(e),
    "Unsupported: NOT as an operand of + in a WHERE expression (SAS line 1)"
  )
  p <- new_parser(sas_lex("-"))
  expect_identical(sas_prefix_op("neg", "data", 1L, p, sign = "pos")$bp, 90L)
  e <- tryCatch(sas_prefix_op("neg", "sql", 1L, p, sign = "pos"), error = identity)
  expect_identical(
    conditionMessage(e),
    "Syntax error: unexpected '-' after a prefix sign (SAS line 1)"
  )
})

test_that("comparisons build chains", {
  a <- list(node = "var", name = "a")
  b <- list(node = "var", name = "b")
  c1 <- list(node = "var", name = "c")
  d <- list(node = "var", name = "d")
  cmp <- sas_op_compare(a, "<", FALSE, b, 1L, FALSE)
  expect_identical(
    cmp,
    list(node = "compare", op = "<", colon = FALSE, lhs = a, rhs = b, line = 1L)
  )
  ch <- sas_op_compare(cmp, "=", TRUE, c1, 1L, TRUE)
  expect_identical(ch, list(node = "chain", ops = c("<", "=:"), args = list(a, b, c1), line = 1L))
  e <- tryCatch(sas_op_compare(ch, "<", FALSE, d, 1L, TRUE), error = identity)
  expect_s3_class(e, "sasonr_unsupported")
  ch2 <- sas_op_compare(sas_op_compare(a, "<", FALSE, b, 1L, FALSE), "<", FALSE, c1, 1L, TRUE)
  expect_identical(sas_op_compare(ch2, ">", FALSE, d, 1L, TRUE)$ops, c("<", "<", ">"))
  e <- tryCatch(
    sas_op_compare(sas_op_compare(a, "=", TRUE, b, 2L, FALSE), "<", FALSE, c1, 2L, TRUE, "sql"),
    error = identity
  )
  expect_identical(
    conditionMessage(e),
    "Unsupported: a comparison chain that starts with a truncated comparison in PROC SQL (SAS line 2)"
  )
})
