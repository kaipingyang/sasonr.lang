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

# A numbered syntax ERROR (`msg` ends in "(ERROR nn-322)"), with the classes,
# fields and message of abort_syntax_numbered() of sasonr: `also`, further
# numbered ERROR lines at the same token; `syserr`, the SYSERR and SYSCC value
# the stopped step sets when it differs from the default of its kind;
# `also_at`: for each element of `also`, NULL (the same token) or
# list(offset, token), the token `offset` columns after `col` the ERROR is
# drawn under; `extra_marks`: list(offset, token, code), an error number
# drawn under another token whose message is not written again;
# `unresolved_ref`: the error is at an unresolved macro variable reference
# (`&name`, left as written), whose column is that in the program line.
lang_abort_syntax_numbered <- function(
  msg,
  line,
  col,
  token,
  also = NULL,
  syserr = NULL,
  also_at = NULL,
  extra_marks = NULL,
  unresolved_ref = NULL,
  before = NULL
) {
  msg_head <- paste("Syntax error:", msg)
  msg_out <- if (!is.null(line) && length(line) == 1 && !is.na(line)) {
    paste0(msg_head, " (SAS line ", line, ")")
  } else {
    msg_head
  }
  rlang::abort(
    msg_out,
    class = c("sasonr_syntax_error", "sasonr_error"),
    sas_line = line,
    sas_col = col,
    sas_token = token,
    sas_also = also,
    sas_syserr = syserr,
    sas_wrap = TRUE,
    sas_also_at = also_at,
    sas_extra_marks = extra_marks,
    sas_unresolved_ref = unresolved_ref,
    sas_before = before
  )
}
