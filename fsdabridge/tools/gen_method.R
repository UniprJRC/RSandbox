#!/usr/bin/env Rscript
# Prototype generator: reads the MATLAB source of an FSDA function and prints
# its R6 method with the roxygen block, ready to paste into R/fsda_r6.R.
#
#   FSDA_ROOT=/path/to/FSDA/toolbox Rscript tools/gen_method.R yXplot
#
# From the .m file it takes:
#   - the function line     -> positional arguments (required in R)
#   - options = struct(...) -> name-value options (optional in R, default NULL)
#   - the help text         -> one-line description of each argument
# A function whose name contains "plot" is called with nargout = 0.
# Warnings are printed for what must be checked by hand.

# ---- small helpers ----

# Split at the commas that are not inside (), [], {} or quotes.
split_top = function(s) {
  out = character()
  cur = ""
  prev = ""
  depth = 0
  inq = FALSE
  for (c in strsplit(s, "")[[1]]) {
    if (c == "'" && (inq || prev %in% c("", ",", "(", "[", "{", "="))) {
      inq = !inq
    }
    if (!inq && c %in% c("(", "[", "{")) depth = depth + 1
    if (!inq && c %in% c(")", "]", "}")) depth = depth - 1
    if (!inq && depth == 0 && c == ",") {
      out = c(out, cur)
      cur = ""
    } else {
      cur = paste0(cur, c)
    }
    if (c != " ") prev = c
  }
  c(out, cur)
}

# Upper-case the first letter.
capital = function(s) {
  paste0(toupper(substring(s, 1, 1)), substring(s, 2))
}

# Break a list of code pieces into lines of at most 78 characters.
wrap = function(items, first, indent) {
  out = character()
  cur = first
  for (k in seq_along(items)) {
    piece = paste0(items[k], if (k < length(items)) ", " else "")
    too_long = nchar(cur) + nchar(trimws(piece, "right")) > 78
    if (too_long && cur != first) {
      out = c(out, trimws(cur, "right"))
      cur = strrep(" ", indent)
    }
    cur = paste0(cur, piece)
  }
  c(out, cur)
}

# ---- reading the .m file ----

# Names and quoted-string defaults from "options = struct(...)".
read_options = function(lines, start) {
  txt = paste(lines[start:min(start + 25, length(lines))], collapse = " ")
  txt = gsub("\\.\\.\\.", " ", txt)          # join continuation lines
  txt = sub("^.*?struct\\(", "", txt, perl = TRUE)

  # find the parenthesis that closes struct(
  ch = strsplit(txt, "")[[1]]
  depth = 1
  for (i in seq_along(ch)) {
    depth = depth + (ch[i] == "(") - (ch[i] == ")")
    if (depth == 0) break
  }

  parts = trimws(split_top(substr(txt, 1, i - 1)))
  vals = parts[seq(2, length(parts), 2)]
  quoted = paste0('"', gsub("'", "", vals), '"')
  list(names = gsub("'", "", parts[seq(1, length(parts), 2)]),
       defaults = ifelse(grepl("^'[^']+'$", vals), quoted, NA))
}

# "name: text" lines of the help -> first sentence of each argument
describe = function(help, names) {
  sapply(names, function(nm) {
    pat = paste0("^\\s{0,12}", nm, "\\s*:\\s*(.*)$")
    i = grep(pat, help)[1]
    if (is.na(i)) return(NA_character_)

    # the entry: up to 4 lines, until a blank line or "Example"
    blk = help[i + 0:3]
    stops = trimws(blk) == "" | grepl("^\\s*(Example|Data Types)", blk)
    end = which(stops)
    end = end[end > 1][1]
    if (!is.na(end)) blk = blk[1:(end - 1)]

    blk[1] = sub(pat, "\\1", blk[1])
    txt = trimws(paste(blk, collapse = " "))
    s = trimws(strsplit(gsub("\\.\\s+", ".\n", txt), "\n")[[1]])
    d = if (length(s) > 1 && nchar(s[1]) < 35) paste(s[1], s[2]) else s[1]
    d = if (grepl("\\.$", d)) d else paste0(d, " ...")
    capital(d)
  })
}

# Options shown in the help as "Example - 'name'".
help_options = function(help) {
  pat = "Example - '([A-Za-z0-9_]+)'"
  found = grep(pat, help, value = TRUE)
  unique(sub(paste0(".*", pat, ".*"), "\\1", found))
}

# ---- generating ----

generate = function(name, path) {
  lines = readLines(path, warn = FALSE)
  warn = character()

  # function line -> positional arguments
  k = grep("^function\\b", lines)[1]
  if (is.na(k)) stop(name, ": not a function file")
  inside = sub("^[^(]*\\((.*)\\).*$", "\\1", lines[k])
  args = trimws(strsplit(inside, ",")[[1]])
  required = setdiff(args[args != ""], "varargin")
  if (length(required)) {
    warn = c(warn, paste0(
      "positional args made required (", paste(required, collapse = ", "),
      "): check by hand if any is optional in MATLAB"))
  }

  # options struct -> name-value options
  opts = character()
  defaults = character()
  s = grep("^\\s*options\\s*=\\s*struct\\(", lines)[1]
  if (!is.na(s)) {
    found = read_options(lines, s)
    opts = found$names
    defaults = found$defaults
  } else if ("varargin" %in% args) {
    warn = c(warn, "no options struct found: options NOT generated")
  }

  # help text (the comment block after the function line)
  end = which(!grepl("^\\s*%", lines[-(1:k)]))[1] + k - 1
  help = sub("^\\s*%\\s?", "", lines[(k + 1):end])
  desc = describe(help, c(required, opts))
  if (anyNA(desc)) {
    missing = paste(names(desc)[is.na(desc)], collapse = ", ")
    warn = c(warn, paste("no help line for:", missing))
  }
  extra = setdiff(help_options(help), c(opts, required))
  if (length(extra)) {
    warn = c(warn, paste(
      "in the help but not in the options struct, check by hand:",
      paste(extra, collapse = ", ")))
  }

  # roxygen block
  is_plot = grepl("plot", name, ignore.case = TRUE)
  title = sub(paste0("^", name, "\\s*"), "", help[1], ignore.case = TRUE)
  title = sub("\\.$", "", capital(trimws(title)))
  dtext = paste0("@description ", title, " (FSDA `", name, "`).",
                 if (is_plot) " Produces a MATLAB figure.")
  dflt = c(rep(NA, length(required)), defaults)
  params = mapply(function(nm, d, df) {
    d = if (is.na(d)) "See the FSDA help." else d
    if (!is.na(df)) {
      d = paste0(sub("\\.?$", ".", d), " FSDA default: `", df, "`.")
    }
    paste0("@param ", nm, " ", d)
  }, c(required, opts), desc, dflt)
  returns = if (is_plot) {
    "@return Invisibly `NULL`."
  } else {
    "@return A list with the outputs of the FSDA function."
  }
  rox = gsub("%", "\\\\%", c(dtext, params, returns))
  rox = lapply(rox, function(l) paste0("#' ", strwrap(l, 74, exdent = 2)))
  rox = unlist(rox)

  # method
  signature = wrap(c(required, paste0(opts, " = NULL")),
                   paste0(name, " = function("), nchar(name) + 12)
  call = wrap(c(paste0('"', name, '"'), required, paste0(opts, " = ", opts),
                if (is_plot) "nargout = 0"),
              "  self$call(", 12)
  n = length(signature)
  m = length(call)
  code = c(rox,
           signature[-n], paste0(signature[n], ") {"),
           call[-m], paste0(call[m], ")"),
           if (is_plot) c("  render_figures(private$h)", "  invisible(NULL)"),
           "},")
  list(code = paste0("    ", code), warn = warn)
}

# ---- run ----

root = Sys.getenv("FSDA_ROOT")
names = commandArgs(trailingOnly = TRUE)
if (!nzchar(root) || length(names) == 0) {
  stop("usage: FSDA_ROOT=<FSDA toolbox> ",
       "Rscript tools/gen_method.R <function> [...]")
}
for (nm in names) {
  hits = list.files(root, paste0("^", nm, "\\.m$"),
                    recursive = TRUE, full.names = TRUE)
  if (!length(hits)) stop("no ", nm, ".m under ", root)
  g = generate(nm, hits[1])
  cat(g$code, sep = "\n")
  cat("\n")
  for (w in g$warn) message("WARNING [", nm, "]: ", w)
}
