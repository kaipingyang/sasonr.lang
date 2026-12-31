# Macro variable names and automatic macro variable write rules (language
# facts shared by the macro processor and PROC SQL; spec 29 section 6.1 A6).

is_alpha_cp <- function(c) (c >= 65L & c <= 90L) | (c >= 97L & c <= 122L) | c == 95L
is_name_cp <- function(c) is_alpha_cp(c) | (c >= 48L & c <= 57L)

# Macro Language: Reference: a macro variable name has 1 to 32 characters,
# starts with a letter or underscore, and otherwise holds letters, digits and
# underscores.
mv_valid_name <- function(name) {
  if (!is.character(name) || length(name) != 1L || is.na(name)) {
    return(FALSE)
  }
  cp <- utf8ToInt(name)
  length(cp) > 0L && length(cp) <= 32L && is_alpha_cp(cp[1L]) && all(is_name_cp(cp))
}

# SAS 9.4 automatic macro variables (Macro Language: Reference, Fifth Edition,
# Table 12.9 "Automatic Macro Variables", with SYSODSGRAPHICS from the
# dictionary): the read-and-write ones, then the read-only ones.
mac_auto_rw <- c(
  "sysbuffr",
  "syscc",
  "syscmd",
  "sysdevic",
  "sysdmg",
  "sysdsn",
  "sysfilrc",
  "syslast",
  "syslckrc",
  "syslibrc",
  "sysmsg",
  "sysparm",
  "syspbuff",
  "sysrc"
)
# fmt: skip
mac_auto_ro <- c(
  "sysaddrbits", "syscharwidth", "sysdatastepphase", "sysdate", "sysdate9", "sysday", "sysencoding",
  "sysendian", "sysenv", "syserr", "syserrortext", "syshostinfolong", "syshostname",
  "sysincludefiledevice", "sysincludefiledir", "sysincludefilefileref", "sysincludefilename",
  "sysindex", "sysinfo", "sysjobid", "syslogapplname", "sysmacroname", "sysmaxlong", "sysmenv",
  "sysncpu", "sysnobs", "sysodsescapechar", "sysodsgraphics", "sysodspath", "sysprinttolist",
  "sysprinttolog", "sysprocessid", "sysprocessmode", "sysprocessname", "sysprocname", "sysscp",
  "sysscpl", "syssite", "syssizeoflong", "syssizeofptr", "syssizeofunicode", "sysstartid",
  "sysstartname", "systcpiphostname", "systime", "systimezone", "systimezoneident",
  "systimezoneoffset", "sysuserid", "sysver", "sysvlong", "sysvlong4", "syswarningtext"
)

# An assignment of automatic macro variable `name` (`how`: the statement,
# `ses$line`: the SAS line for the error message).  SYSPBUFF is local to a
# macro defined with PARMBUFF and an ordinary variable there; a %LET of the
# read-and-write SYSCC, SYSRC or SYSFILRC is allowed.
mac_auto_write <- function(ses, name, how) {
  if (!name %in% c(mac_auto_rw, mac_auto_ro) || name == "syspbuff") {
    return(invisible())
  }
  if (how == "%LET" && name %in% c("syscc", "sysrc", "sysfilrc")) {
    return(invisible())
  }
  lang_abort_unsupported(
    paste0(
      how,
      " of the automatic macro variable ",
      toupper(name),
      if (name %in% mac_auto_ro) " (read-only in sasonr)" else " (not implemented)"
    ),
    ses$line
  )
}
