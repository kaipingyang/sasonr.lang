# Tokenize SAS source code

Splits SAS program text into tokens with their line and column. Keywords
are not reserved: every word is a `name` token.

## Usage

``` r
sas_lex(text, lossless = FALSE)
```

## Arguments

  - text:
    
    SAS source (character; multiple elements are joined by newlines).

  - lossless:
    
    If `TRUE`, return the lossless token table instead: every character
    of the source belongs to one row, comments, whitespace and line
    feeds included, so `paste0(tok$text, collapse = "")` gives the
    source back.

## Value

A tibble with columns `type`, `value`, `line`, `col`; with `lossless =
TRUE`, a tibble with columns `id`, `kind`, `text`, `value`, `line`,
`col`, `end_line`, `end_col`, where `kind` is a token type or one of
`ws`, `newline`, `comment` (and `error` for characters that do not form
a token).

## Examples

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
