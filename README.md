# sasonr.lang

`sasonr.lang` is the language layer of
[sasonr](https://kaipingyang.github.io/sasonr/): the SAS tokeniser, the
lossless token table, the token cursor of the statement parsers, the walkers
of syntax trees and the syntax condition classes.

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

The tokeniser behind `sasonr::sas_lex()` splits SAS text into tokens with
their line and column.

```r
sasonr::sas_lex("x = 1;")
#> # A tibble: 4 × 4
#>   type  value  line   col
#>   <chr> <chr> <int> <int>
#> 1 name  x         1     1
#> 2 op    =         1     3
#> 3 num   1         1     5
#> 4 semi  ;         1     6
```
