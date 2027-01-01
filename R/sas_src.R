#' The SAS source of a step
#'
#' Provenance of a step verb in a script: the program lines it came from and
#' its text, written as the source echo of the log. A verb called without it
#' runs the same computation; the log then echoes a SAS form of the call.
#' @param lines Integer program line numbers of the step.
#' @param text The SAS text of the step (after macro resolution).
#' @param col The column of the first character of `text` in its program
#'   line (a step that starts after other text on that line): the columns of
#'   the NOTE places on that line count from there.
#' @param places The program columns of the text on lines with macro
#'   references, for the NOTE places there: groups of four whole numbers
#'   (line, first and last column in `text`, the number added to give the
#'   program column); `(line, 0, 0, n)` says that the line and the `n`
#'   lines after it have no column that is program text. A NOTE place on such a line outside these runs stops
#'   with an "unsupported" error.
#' @param end `TRUE` when the program ends with this text: a PROC SQL step
#'   without QUIT ends here (its NOTE on the pages it printed).
#' @param macro `TRUE` when `text` is the program text with macro code that
#'   the macro processor resolves when the step runs: references to macro
#'   variables whose values are known only then (set by `SELECT ... INTO :`
#'   in an earlier step), or calls of macros the program defines. The step's
#'   attributes and log come from the resolved text.
#' @return A `sas_src` object.
#' @examples
#' sas_src(8:10, "proc sort data=adsl out=bysubj;\n  by descending age;\nrun;")
#' sas_src(4L, "data a; a = .; x = 1 + a; run;", col = 21L)
#' @export
sas_src <- function(lines, text, col = 1L, places = NULL, end = FALSE, macro = FALSE) {
  lines <- vctrs::vec_cast(lines, integer())
  if (!length(lines) || anyNA(lines)) {
    rlang::abort("`lines` must be line numbers.", class = "sasonr_error")
  }
  if (!rlang::is_string(text)) {
    rlang::abort("`text` must be a single string.", class = "sasonr_error")
  }
  col <- vctrs::vec_cast(col, integer())
  if (length(col) != 1L || is.na(col) || col < 1L) {
    rlang::abort("`col` must be one column number.", class = "sasonr_error")
  }
  if (!is.null(places)) {
    places <- vctrs::vec_cast(places, integer())
    if (!length(places) || length(places) %% 4L != 0L || anyNA(places)) {
      rlang::abort("`places` must be groups of four whole numbers.", class = "sasonr_error")
    }
  }
  if (!rlang::is_bool(end)) {
    rlang::abort("`end` must be TRUE or FALSE.", class = "sasonr_error")
  }
  if (!rlang::is_bool(macro)) {
    rlang::abort("`macro` must be TRUE or FALSE.", class = "sasonr_error")
  }
  x <- list(lines = lines, text = text, col = col, places = places, end = end)
  if (macro) {
    x$macro <- TRUE
  }
  structure(x, class = "sas_src")
}

#' @export
print.sas_src <- function(x, ...) {
  cat("<sas_src> lines ", min(x$lines), "-", max(x$lines), "\n", x$text, "\n", sep = "")
  invisible(x)
}
