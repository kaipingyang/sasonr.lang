test_that("example program token counts match README and sas_lex help", {
  prog <- "/* block comment */
data work.b;
  set work.a;
  if x > 1 then y = x * 2;
  s = 'ok';
  d = '01JAN2027'd;
run;
* note;
proc sql;
  create table c as select x, count(*) as n from b group by x;
quit;
proc print data=c; run;"
  tok <- sas_lex(prog)
  counts <- table(tok$type)
  expect_equal(nrow(tok), 63L)
  expect_identical(
    names(counts),
    c("comma", "date", "dot", "lparen", "name", "num", "op", "rparen", "semi", "str")
  )
  expect_identical(as.integer(counts), c(1L, 1L, 2L, 1L, 36L, 2L, 7L, 1L, 11L, 1L))
  expect_identical(sum(tok$type == "comment"), 0L)
  expect_identical(sum(tok$line %in% c(1L, 8L)), 0L)
  expect_identical(sum(tok$type == "op" & tok$value == "*"), 2L)
  expect_identical(sum(sas_lex(prog, lossless = TRUE)$kind == "comment"), 2L)

  find_up <- function(rel) {
    base_dirs <- unique(c(
      testthat::test_path("..", ".."),
      getwd(),
      file.path(getwd(), ".."),
      file.path(getwd(), "00_pkg_src", "sasonr.lang"),
      file.path(getwd(), "..", "00_pkg_src", "sasonr.lang")
    ))
    paths <- file.path(base_dirs, rel)
    hits <- paths[file.exists(paths)]
    if (length(hits)) normalizePath(hits[[1L]], mustWork = FALSE) else NA_character_
  }
  get_prog <- function(lines_in) {
    body <- paste(lines_in, collapse = "\n")
    m <- regexpr('prog <- "[^"]*"', body)
    if (m < 0L) {
      return(NULL)
    }
    eval(parse(text = regmatches(body, m)))
  }
  rmd <- find_up("README.md")
  if (!is.na(rmd)) {
    expect_identical(get_prog(readLines(rmd, warn = FALSE)), prog)
  }
  rlex <- find_up(file.path("R", "lex.R"))
  if (!is.na(rlex)) {
    src_lines <- sub("^#' ?|^#", "", readLines(rlex, warn = FALSE))
    expect_identical(get_prog(src_lines), prog)
  }
})
