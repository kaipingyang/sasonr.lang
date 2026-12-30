# SAS constants in expressions ---------------------------------------------
#
# The constants of the SAS 9.4 documentation, SAS Language Reference:
# Concepts, "SAS Constants in Expressions": numeric, character, date, time
# and datetime constants, hexadecimal character constants and missing
# values.  They are the same in the DATA step, WHERE and PROC SQL.

# The SAS constant at the cursor as a constant node with its source text:
#   node  "num" (numeric, date, time, datetime), "str" (character,
#         hexadecimal) or "missing"
#   kind  the token type: "num", "str", "date", "time", "datetime", "hexstr"
#         or "missing"
#   text  the token as the lexer gives it (a character or hexadecimal
#         constant without its quotes, a missing value as ".", ".A", ...)
#   line, col
# and advances past it.  NULL, without advancing, when the token at the cursor
# is not a constant.  The value of a numeric, date, time, datetime or
# hexadecimal constant is computed by the caller.
parse_sas_constant <- function(p) {
  t <- tk_type(p)
  node <- switch(
    t,
    num = ,
    date = ,
    time = ,
    datetime = "num",
    str = ,
    hexstr = "str",
    missing = "missing",
    NULL
  )
  if (is.null(node)) {
    return(NULL)
  }
  out <- list(node = node, kind = t, text = tk_val(p), line = tk_line(p), col = tk_col(p))
  advance(p)
  out
}
