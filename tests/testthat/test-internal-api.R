test_that("the exports are exactly the internal API list", {
  f <- system.file("internal_api.txt", package = "sasonr.lang")
  x <- readLines(f)
  x <- x[nzchar(x) & !startsWith(x, "#")]
  expect_identical(sort(getNamespaceExports("sasonr.lang")), sort(x))
})
