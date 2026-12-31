test_that("mv_valid_name checks SAS macro variable names", {
  expect_true(mv_valid_name("x"))
  expect_true(mv_valid_name("_a1"))
  expect_true(mv_valid_name(paste0(strrep("a", 32L))))
  expect_false(mv_valid_name(""))
  expect_false(mv_valid_name(paste0(strrep("a", 33L))))
  expect_false(mv_valid_name("1a"))
  expect_false(mv_valid_name("a-b"))
  expect_false(mv_valid_name(NA_character_))
  expect_false(mv_valid_name(c("a", "b")))
})

test_that("mac_auto_write allows ordinary names and protects automatic ones", {
  ses <- list(line = 7L)
  expect_invisible(mac_auto_write(ses, "mine", "INTO"))
  expect_invisible(mac_auto_write(ses, "syspbuff", "%LET"))
  expect_invisible(mac_auto_write(ses, "syscc", "%LET"))
  expect_error(
    mac_auto_write(ses, "syscc", "INTO"),
    "INTO of the automatic macro variable SYSCC",
    class = "sasonr_unsupported"
  )
  expect_error(
    mac_auto_write(ses, "sysdate9", "%LET"),
    "read-only in sasonr\\) \\(SAS line 7\\)",
    class = "sasonr_unsupported"
  )
})
