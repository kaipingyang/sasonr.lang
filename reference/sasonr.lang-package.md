# sasonr.lang: Tools for SAS Program Text

Tokenise SAS code into tokens with their line and column, keep a
lossless token table that gives back the source text, read tokens with a
cursor when writing a parser, and walk syntax trees. It is the language
layer that the parsers of 'sasonr' share, and a base for tools that read
SAS code, such as linters, formatters and code analysers. Inspired by
the public SAS 9.4 documentation, it implements similar language tools
in R to help SAS programmers work in R more easily. Features it does not
support fail loud instead of being approximated. Compatibility with SAS
is not guaranteed. sasonr.lang is not affiliated with, endorsed by, or
sponsored by SAS Institute Inc. SAS is a registered trademark of SAS
Institute Inc.

## See also

Useful links:

  - <https://kaipingyang.github.io/sasonr.lang/>

  - Report bugs at <https://github.com/kaipingyang/sasonr.lang/issues>

## Author

**Maintainer**: Kaiping Yang <1260146556@qq.com> \[copyright holder\]

Authors:

  - Kaiping Yang <1260146556@qq.com> \[copyright holder\]
