# Syntax and unsupported-feature conditions of the language layer.
#
# The classes, fields and messages are those of abort_syntax() and
# abort_unsupported() of sasonr.functions: class
# c("sasonr_syntax_error" | "sasonr_unsupported", "sasonr_error"), fields
# `sas_line`, `sas_col`, `sas_token`, and the message prefix "Syntax error: " /
# "Unsupported: " with " (SAS line N)" appended when the line is known.

lang_abort <- function(msg, class, line = NULL, col = NULL, token = NULL) {
  if (!is.null(line) && length(line) == 1 && !is.na(line)) {
    msg <- sprintf("%s (SAS line %s)", msg, line)
  }
  stop(rlang::error_cnd(
    c(class, "sasonr_error"),
    sas_line = line,
    sas_col = col,
    sas_token = token,
    message = msg,
    call = NULL,
    use_cli_format = FALSE
  ))
}

lang_abort_syntax <- function(msg, line = NULL, col = NULL, token = NULL) {
  lang_abort(paste("Syntax error:", msg), "sasonr_syntax_error", line, col, token)
}

lang_abort_unsupported <- function(msg, line = NULL) {
  lang_abort(paste("Unsupported:", msg), "sasonr_unsupported", line)
}
