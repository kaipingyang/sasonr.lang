# Changelog

## sasonr.lang (development version)

  - Documentation: fuller `sas_lex()` and `sas_src()` example in the
    README and reference page with comments, DATA step, PROC SQL and
    date literals (0.0.0.9006).

  - `sas_src()` and its `print()` method move here from sasonr as the
    public source text record of a step (0.0.0.9005).

  - Internal: `mv_valid_name`, `mac_auto_write`, the automatic macro
    variable name lists and the code-point helpers
    `is_alpha_cp`/`is_name_cp` join the internal API (0.0.0.9004).

### sasonr.lang 0.0.0.9003

  - `sas_lex()` is documented here as the public tokeniser of the
    package (it was documented only through sasonr).
  - The parser building blocks listed under 0.0.0.9001 and 0.0.0.9002
    are internal API exported for sasonr, not meant to be called
    directly.

### sasonr.lang 0.0.0.9002

  - The syntax of data set options (`parse_ds_options()`, with
    `parse_varlist_item()` and `parse_rename_pairs()`), shared by the
    DATA step and PROC SQL. The WHERE= expression is read by a parser
    the caller passes in.

### sasonr.lang 0.0.0.9001

  - The operator table of SAS expressions: binding powers, associativity
    and the rules of conditions and prefix operators for the DATA step,
    WHERE and PROC SQL.
  - `parse_sas_constant()` reads the SAS constants of an expression.
  - The parser of format specifications and of the format argument of
    the PUT and INPUT functions.
  - Numbered syntax errors.

### sasonr.lang 0.0.0.9000

  - First development version of the language layer of sasonr.
  - The SAS lexer, the lossless token table, the token cursor of the
    statement parsers and the walkers of syntax trees.
