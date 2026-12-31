test_that("data set options read values, variable lists and RENAME pairs", {
  p <- new_parser(sas_lex(
    "(keep=x y drop=z rename=(a=b) in=ina firstobs=2k obs=max)"
  ))
  o <- parse_ds_options(p, "input", parse_where = function(p) stop("no WHERE="))
  expect_identical(
    o$keep,
    list(list(kind = "name", name = "x", text = "x"), list(kind = "name", name = "y", text = "y"))
  )
  expect_identical(o$drop[[1]]$name, "z")
  expect_identical(o$rename, c(a = "b"))
  expect_identical(o$in_var, "ina")
  expect_identical(o$firstobs, 2048)
  expect_identical(o$obs, 2^63 - 1)
  expect_true(at_eof(p))

  p <- new_parser(sas_lex("(label='Data')"))
  o <- parse_ds_options(p, "data_output", parse_where = function(p) stop("no WHERE="))
  expect_identical(o$label, "Data")
  expect_true(at_eof(p))
})

test_that("a WHERE= expression comes from the supplied parser", {
  seen <- NULL
  parse_where <- function(p) {
    seen <<- p$pos
    advance(p, 3L)
    list(node = "dummy")
  }
  p <- new_parser(sas_lex("(keep=x where=(x > 1) obs=2)"))
  o <- parse_ds_options(p, "input", parse_where = parse_where)
  expect_identical(seen, 8L)
  expect_identical(o$where, list(node = "dummy"))
  expect_identical(o$obs, 2)
  expect_true(at_eof(p))
})

test_that("WHERE= without an expression parser fails loud", {
  e <- tryCatch(
    parse_ds_options(new_parser(sas_lex("(where=(x > 1))")), "input"),
    error = identity
  )
  expect_s3_class(e, "sasonr_unsupported")
  expect_identical(
    conditionMessage(e),
    "Unsupported: WHERE= without a parse_where expression parser (SAS line 1)"
  )
})

test_that("an option outside its context fails loud", {
  e <- tryCatch(
    parse_ds_options(new_parser(sas_lex("(label='x')")), "input"),
    error = identity
  )
  expect_s3_class(e, "sasonr_unsupported")
  expect_identical(
    conditionMessage(e),
    "Unsupported: data set option LABEL= on input data set (SAS line 1)"
  )
  e <- tryCatch(
    parse_ds_options(new_parser(sas_lex("(keep=x compress=yes)")), "input"),
    error = identity
  )
  expect_s3_class(e, "sasonr_unsupported")
})
