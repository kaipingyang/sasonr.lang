test_that("constant tokens become constant nodes with their source text", {
  p <- new_parser(sas_lex("x = 1.5e3 'a''b' '01jan2020'd '10:00't '01jan2020:10:00'dt '41'x;"))
  advance(p, 2L)
  k <- parse_sas_constant(p)
  expect_identical(k, list(node = "num", kind = "num", text = "1.5e3", line = 1L, col = 5L))
  expect_identical(
    parse_sas_constant(p)[c("node", "kind", "text")],
    list(node = "str", kind = "str", text = "a'b")
  )
  expect_identical(
    parse_sas_constant(p)[c("node", "kind", "text")],
    list(node = "num", kind = "date", text = "01jan2020")
  )
  expect_identical(parse_sas_constant(p)[c("node", "kind")], list(node = "num", kind = "time"))
  expect_identical(parse_sas_constant(p)[c("node", "kind")], list(node = "num", kind = "datetime"))
  expect_identical(
    parse_sas_constant(p)[c("node", "kind", "text")],
    list(node = "str", kind = "hexstr", text = "41")
  )
  expect_identical(tk_type(p), "semi")
  for (m in c(".", ".A", "._")) {
    p <- new_parser(sas_lex(paste0("x = ", m, ";")))
    advance(p, 2L)
    expect_identical(
      parse_sas_constant(p)[c("node", "kind", "text")],
      list(node = "missing", kind = "missing", text = m)
    )
  }
})

test_that("other tokens are no constant and are not consumed", {
  for (src in c("x", "(", "-", ";", "'a'n", "&m")) {
    p <- new_parser(sas_lex(src))
    expect_null(parse_sas_constant(p))
    expect_identical(p$pos, 1L)
  }
})
