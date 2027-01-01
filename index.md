# sasonr.lang

`sasonr.lang` provides tools for SAS program text in R: tokenise SAS
code into tokens with their line and column, keep a lossless token table
that gives back the source text, read tokens with a cursor when writing
a parser, and walk syntax trees. It is the language layer that the
parsers of [sasonr](https://kaipingyang.github.io/sasonr/) share, and a
base for tools that read SAS code, such as linters, formatters and code
analysers.

Inspired by the public SAS 9.4 documentation, sasonr.lang implements
similar language tools in R to help SAS programmers work in R more
easily. Features it does not support fail loud instead of being
approximated. Compatibility with SAS is not guaranteed. sasonr.lang is
not affiliated with, endorsed by, or sponsored by SAS Institute Inc. SAS
is a registered trademark of SAS Institute Inc.

## Installation

Install from GitHub:

``` r
remotes::install_github("kaipingyang/sasonr.lang")
```

## Example

`sas_lex()` splits SAS text into tokens with their line and column. This
program uses a block comment `/* block comment */` on line 1 and a
statement comment `* note;` on line 8, a DATA step with a string and a
date literal, a PROC SQL step and PROC PRINT:

``` r
library(sasonr.lang)
old_opt <- options(cli.unicode = FALSE)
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

cat(prog, sep = "\n")
#> /* block comment */
#> data work.b;
#>   set work.a;
#>   if x > 1 then y = x * 2;
#>   s = 'ok';
#>   d = '01JAN2027'd;
#> run;
#> * note;
#> proc sql;
#>   create table c as select x, count(*) as n from b group by x;
#> quit;
#> proc print data=c; run;
tok <- sas_lex(prog)
head(tok, 20)
#> # A tibble: 20 x 4
#>    type  value  line   col
#>    <chr> <chr> <int> <int>
#>  1 name  data      2     1
#>  2 name  work      2     6
#>  3 dot   .         2    10
#>  4 name  b         2    11
#>  5 semi  ;         2    12
#>  6 name  set       3     3
#>  7 name  work      3     7
#>  8 dot   .         3    11
#>  9 name  a         3    12
#> 10 semi  ;         3    13
#> 11 name  if        4     3
#> 12 name  x         4     6
#> 13 op    >         4     8
#> 14 num   1         4    10
#> 15 name  then      4    12
#> 16 name  y         4    17
#> 17 op    =         4    19
#> 18 name  x         4    21
#> 19 op    *         4    23
#> 20 num   2         4    25
table(tok$type)
#>
#>  comma   date    dot lparen   name    num     op rparen   semi    str
#>      1      1      2      1     36      2      7      1     11      1
sum(tok$line %in% c(1L, 8L))
#> [1] 0
sum(tok$type == "op" & tok$value == "*")
#> [1] 2
options(old_opt)
lines <- strsplit(prog, "\n", fixed = TRUE)[[1]]
sas_src(9:11, paste(lines[9:11], collapse = "\n"))
#> <sas_src> lines 9-11
#> proc sql;
#>   create table c as select x, count(*) as n from b group by x;
#> quit;
```

The two comment-only lines (1 and 8) give no tokens (`sum()` is 0),
`table()` has no comment rows, and `*` is still an operator token (`2`
here: the multiply in `y = x * 2` and the `*` of `count(*)`). The last
call builds a `sas_src()` record for the PROC SQL lines (9 to 11) with
their program line numbers. The `cli.unicode` setting is restored before
printing the `sas_src()` record.

With `lossless = TRUE` every character of the source, comments and
blanks included, belongs to one row, so the table gives the source text
back. The two comment spans that `sas_lex()` left out above are found
under `kind`:

``` r
sum(sas_lex(prog, lossless = TRUE)$kind == "comment")
#> [1] 2
```
