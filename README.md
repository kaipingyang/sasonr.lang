# sasonr.lang

`sasonr.lang` provides tools for SAS program text in R: tokenise SAS code
into tokens with their line and column, keep a lossless token table that
gives back the source text, read tokens with a cursor when writing a parser, and
walk syntax trees. It is the language layer that the parsers of
[sasonr](https://kaipingyang.github.io/sasonr/) share, and a base for tools
that read SAS code, such as linters, formatters and code analysers.

Inspired by the public SAS 9.4 documentation, sasonr.lang implements similar
language tools in R to help SAS programmers work in R more easily. Features
it does not support fail loud instead of being approximated. Compatibility
with SAS is not guaranteed. sasonr.lang is not affiliated with, endorsed by,
or sponsored by SAS Institute Inc. SAS is a registered trademark of SAS
Institute Inc.

## Installation

Install from GitHub:

```r
remotes::install_github("kaipingyang/sasonr.lang")
```

## Example

`sas_lex()` splits SAS text into tokens with their line and column.

```r
library(sasonr.lang)

sas_lex("x = 1;")
#> # A tibble: 4 × 4
#>   type  value  line   col
#>   <chr> <chr> <int> <int>
#> 1 name  x         1     1
#> 2 op    =         1     3
#> 3 num   1         1     5
#> 4 semi  ;         1     6
```

With `lossless = TRUE` every character of the source, comments and blanks
included, belongs to one row, so the table gives the source text back.
