test_that("ast_fold() visits children in order and combines their results", {
  tree <- list(node = "add", args = list(list(node = "num", v = 1), list(node = "num", v = 2)))
  seen <- character(3)
  k <- 0L
  sum_tree <- function(e) {
    k <<- k + 1L
    seen[k] <<- e$node
    if (e$node == "num") {
      return(e$v)
    }
    ast_open(e$args, function(vals) Reduce(`+`, vals))
  }
  expect_identical(ast_fold(tree, sum_tree), 3)
  expect_identical(seen, c("add", "num", "num"))
})

test_that("ast_fold() walks deep trees without recursion", {
  deep <- list(node = "num", v = 1)
  for (i in seq_len(5000)) {
    deep <- list(node = "neg", args = list(deep))
  }
  step <- function(e) {
    if (e$node == "num") e$v else ast_open(e$args, function(vals) -vals[[1]])
  }
  expect_identical(ast_fold(deep, step), 1)
})

test_that("ast_set() sets and drops elements", {
  e <- list(a = 1)
  expect_identical(ast_set(e, "b", list(2)), list(a = 1, b = list(2)))
  expect_identical(ast_set(e, "a", NULL), setNames(list(), character()))
})

test_that("list_field_values() and list_walk() see every nested list", {
  x <- list(line = 1L, kids = list(list(line = 2L), list(other = 3, deep = list(line = 4L))))
  v <- unlist(list_field_values(x, "line"))
  expect_identical(sort(v), c(1L, 2L, 4L))
  expect_identical(list_field_values(1, "line"), list())
  n <- 0L
  list_walk(x, function(y) n <<- n + 1L)
  expect_identical(n, 5L)
})
