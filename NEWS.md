# sasonr.lang (development version)

## sasonr.lang 0.0.0.9001

* The operator table of SAS expressions: binding powers, associativity and
  the rules of conditions and prefix operators for the DATA step, WHERE and
  PROC SQL.
* `parse_sas_constant()` reads the SAS constants of an expression.
* The parser of format specifications and of the format argument of the PUT
  and INPUT functions.
* Numbered syntax errors.

## sasonr.lang 0.0.0.9000

* First development version of the language layer of sasonr.
* The SAS lexer, the lossless token table, the token cursor of the
  statement parsers and the walkers of syntax trees.
