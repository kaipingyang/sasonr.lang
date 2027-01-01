test_that("sas_src builds the source text record with defaults", {
  x <- sas_src(8:10, "proc sort data=a out=b;\nrun;")
  expect_s3_class(x, "sas_src")
  expect_identical(
    names(x),
    c("lines", "text", "col", "places", "end")
  )
  expect_identical(x$lines, 8:10)
  expect_identical(x$text, "proc sort data=a out=b;\nrun;")
  expect_identical(x$col, 1L)
  expect_null(x$places)
  expect_false(x$end)
  expect_false("macro" %in% names(x))
})

test_that("sas_src casts whole numbers and keeps optional fields", {
  x <- sas_src(c(4, 5), "data a; run;", col = 21, places = c(4, 1, 3, 0), end = TRUE)
  expect_identical(x$lines, c(4L, 5L))
  expect_identical(x$col, 21L)
  expect_identical(x$places, c(4L, 1L, 3L, 0L))
  expect_true(x$end)
  expect_identical(names(x), c("lines", "text", "col", "places", "end"))

  m <- sas_src(2L, "data a; x = &n; run;", macro = TRUE)
  expect_identical(
    names(m),
    c("lines", "text", "col", "places", "end", "macro")
  )
  expect_true(m$macro)
})

test_that("sas_src validates its arguments", {
  expect_error(sas_src(integer(), "x"), class = "sasonr_error")
  expect_error(sas_src(c(1L, NA), "x"), class = "sasonr_error")
  expect_error(sas_src(1.5, "x"))
  expect_error(sas_src(1L, c("a", "b")), class = "sasonr_error")
  expect_error(sas_src(1L, 1), class = "sasonr_error")
  expect_error(sas_src(1L, "x", col = 0L), class = "sasonr_error")
  expect_error(sas_src(1L, "x", col = NA_integer_), class = "sasonr_error")
  expect_error(sas_src(1L, "x", col = c(1L, 2L)), class = "sasonr_error")
  expect_error(sas_src(1L, "x", places = 1:3), class = "sasonr_error")
  expect_error(sas_src(1L, "x", places = integer()), class = "sasonr_error")
  expect_error(
    sas_src(1L, "x", places = c(1L, NA, 1L, 1L)),
    class = "sasonr_error"
  )
  expect_error(sas_src(1L, "x", end = NA), class = "sasonr_error")
  expect_error(sas_src(1L, "x", end = 1L), class = "sasonr_error")
  expect_error(sas_src(1L, "x", macro = NA), class = "sasonr_error")
  expect_error(sas_src(1L, "x", macro = 1L), class = "sasonr_error")
})

test_that("print.sas_src prints the line range and text and returns x invisibly", {
  x <- sas_src(8:10, "proc print data=a;\nrun;")
  out <- capture.output(ret <- withVisible(print(x)))
  expect_identical(out, c("<sas_src> lines 8-10", "proc print data=a;", "run;"))
  expect_identical(ret$value, x)
  expect_false(ret$visible)
})
