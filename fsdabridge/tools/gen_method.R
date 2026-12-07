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

# Split at the commas that are not inside (), [], {} or quotes.
split_top = function(s) {
  ch = strsplit(s, "")[[1]]; out = character(); cur = ""; depth = 0; inq = FALSE; prev = ""
  for (c in ch) {
    if (c == "'" && (inq || prev %in% c("", ",", "(", "[", "{", "="))) inq = !inq
    if (!inq && c %in% c("(", "[", "{")) depth = depth + 1
    if (!inq && c %in% c(")", "]", "}")) depth = depth - 1
    if (!inq && depth == 0 && c == ",") { out = c(out, cur); cur = "" } else cur = paste0(cur, c)
    if (c != " ") prev = c
  }
  c(out, cur)
}

# "name: text" lines of the help -> first sentence of each argument
describe = function(help, names) {
  sapply(names, function(nm) {
    pat = paste0("^\\s{0,12}", nm, "\\s*:\\s*(.*)$")
    i = grep(pat, help)[1]
    if (is.na(i)) return(NA_character_)
    blk = help[i + 0:3]                       # the entry: up to 4 lines, until a blank or "Example"
    end = which(trimws(blk) == "" | grepl("^\\s*(Example|Data Types)", blk)); end = end[end > 1][1]
    if (!is.na(end)) blk = blk[1:(end - 1)]
    blk[1] = sub(pat, "\\1", blk[1])
    txt = trimws(paste(blk, collapse = " "))
    s = trimws(strsplit(gsub("\\.\\s+", ".\n", txt), "\n")[[1]])
    d = if (length(s) > 1 && nchar(s[1]) < 35) paste(s[1], s[2]) else s[1]
    d = if (grepl("\\.$", d)) d else paste0(d, " ...")
    paste0(toupper(substring(d, 1, 1)), substring(d, 2))
  })
}

# Break a list of code pieces into lines of at most 78 characters.
wrap = function(items, first, indent) {
  out = character(); cur = first
  for (k in seq_along(items)) {
    piece = paste0(items[k], if (k < length(items)) ", " else "")
    if (nchar(cur) + nchar(trimws(piece, "right")) > 78 && cur != first) {
      out = c(out, trimws(cur, "right")); cur = strrep(" ", indent)
    }
    cur = paste0(cur, piece)
  }
  c(out, cur)
}

generate = function(name, path) {
  lines = readLines(path, warn = FALSE)
  warn = character()

  # function line
  k = grep("^function\\b", lines)[1]
  if (is.na(k)) stop(name, ": not a function file")
  args = trimws(strsplit(sub("^[^(]*\\((.*)\\).*$", "\\1", lines[k]), ",")[[1]])
  required = setdiff(args[args != ""], "varargin")
  if (length(required)) warn = c(warn, paste0("positional args made required (", paste(required, collapse = ", "), "): check by hand if any is optional in MATLAB"))

  # options struct (balanced parentheses, continuation lines joined)
  opts = character(); defaults = character()
  s = grep("^\\s*options\\s*=\\s*struct\\(", lines)[1]
  if (!is.na(s)) {
    txt = gsub("\\.\\.\\.", " ", paste(lines[s:min(s + 25, length(lines))], collapse = " "))
    txt = sub("^.*?struct\\(", "", txt, perl = TRUE)
    depth = 1; ch = strsplit(txt, "")[[1]]
    for (i in seq_along(ch)) { depth = depth + (ch[i] == "(") - (ch[i] == ")"); if (depth == 0) break }
    parts = trimws(split_top(substr(txt, 1, i - 1)))
    opts = gsub("'", "", parts[seq(1, length(parts), 2)])
    vals = parts[seq(2, length(parts), 2)]
    defaults = ifelse(grepl("^'[^']+'$", vals), paste0('"', gsub("'", "", vals), '"'), NA)
  } else if ("varargin" %in% args) warn = c(warn, "no options struct found: options NOT generated")

  # help text (the comment block after the function line)
  end = which(!grepl("^\\s*%", lines[-(1:k)]))[1] + k - 1
  help = sub("^\\s*%\\s?", "", lines[(k + 1):end])
  desc = describe(help, c(required, opts))
  if (anyNA(desc)) warn = c(warn, paste("no help line for:", paste(names(desc)[is.na(desc)], collapse = ", ")))
  extra = setdiff(unique(sub(".*Example - '([A-Za-z0-9_]+)'.*", "\\1", grep("Example - '[A-Za-z0-9_]+'", help, value = TRUE))), c(opts, required))
  if (length(extra)) warn = c(warn, paste("in the help but not in the options struct, check by hand:", paste(extra, collapse = ", ")))

  # roxygen block
  is_plot = grepl("plot", name, ignore.case = TRUE)
  first = trimws(sub(paste0("^", name, "\\s*"), "", help[1], ignore.case = TRUE))
  first = sub("\\.$", "", paste0(toupper(substring(first, 1, 1)), substring(first, 2)))
  dtext = paste0("@description ", first, " (FSDA `", name, "`).", if (is_plot) " Produces a MATLAB figure.")
  dflt = c(rep(NA, length(required)), defaults)
  params = mapply(function(nm, d, df) {
    d = if (is.na(d)) "See the FSDA help." else d
    if (!is.na(df)) d = paste0(sub("\\.?$", ".", d), " FSDA default: `", df, "`.")
    paste0("@param ", nm, " ", d)
  }, c(required, opts), desc, dflt)
  rox = c(dtext, params, if (is_plot) "@return Invisibly `NULL`." else "@return A list with the outputs of the FSDA function.")
  rox = unlist(lapply(gsub("%", "\\\\%", rox), function(l) paste0("#' ", strwrap(l, 74, exdent = 2))))

  # method
  head = wrap(c(required, paste0(opts, " = NULL")), paste0(name, " = function("), nchar(name) + 12)
  call = wrap(c(paste0('"', name, '"'), required, paste0(opts, " = ", opts), if (is_plot) "nargout = 0"), "  self$call(", 12)
  code = c(rox, head[-length(head)], paste0(head[length(head)], ") {"),
           call[-length(call)], paste0(call[length(call)], ")"),
           if (is_plot) c("  render_figures(private$h)", "  invisible(NULL)"), "},")
  list(code = paste0("    ", code), warn = warn)
}

# ---- run ----
root = Sys.getenv("FSDA_ROOT")
names = commandArgs(trailingOnly = TRUE)
if (!nzchar(root) || length(names) == 0) stop("usage: FSDA_ROOT=<FSDA toolbox> Rscript tools/gen_method.R <function> [...]")
for (nm in names) {
  hits = list.files(root, paste0("^", nm, "\\.m$"), recursive = TRUE, full.names = TRUE)
  if (!length(hits)) stop("no ", nm, ".m under ", root)
  g = generate(nm, hits[1])
  cat(g$code, sep = "\n"); cat("\n")
  for (w in g$warn) message("WARNING [", nm, "]: ", w)
}
