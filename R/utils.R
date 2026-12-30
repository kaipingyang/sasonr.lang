# Source text in UTF-8.  A string marked latin1 is read as ISO-8859-1 (the
# LATIN1 encoding, whose code points are the byte values): enc2utf8() would
# read it as CP1252 and turn the bytes 0x80-0x9F into other characters.
# (The same helper as src_utf8() of sasonr.functions; sasonr.lang depends on
# no other sasonr package.)
src_utf8 <- function(x) {
  l <- Encoding(x) == "latin1"
  if (any(l)) {
    x[l] <- iconv(x[l], "ISO-8859-1", "UTF-8")
  }
  enc2utf8(x)
}
