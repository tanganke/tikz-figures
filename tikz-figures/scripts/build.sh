#!/usr/bin/env bash
# Compile standalone TikZ figures to PDF and PNG, and print only the errors and
# the warnings that usually mean the figure is wrong.
#
# Usage: scripts/build.sh [--engine pdflatex|xelatex|lualatex] [--dpi N] [--out DIR] fig.tex [more.tex ...]
#   --engine  TeX engine (default pdflatex; use xelatex for CJK labels or system fonts)
#   --dpi     PNG resolution (default 200)
#   --out     where fig.pdf / fig.png go (default: next to each .tex)
# Environment: none. figkit.sty is found through TEXINPUTS automatically
# (the skill's styles/ directory and the figure's own directory).
# Run by: the agent, after every edit, then look at the PNG.
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENGINE=pdflatex
DPI=200
OUT=""

parse_args() {
  FILES=()
  while (($#)); do
    case "$1" in
      --engine) ENGINE="$2"; shift 2 ;;
      --dpi) DPI="$2"; shift 2 ;;
      --out) OUT="$2"; shift 2 ;;
      -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
      *) FILES+=("$1"); shift ;;
    esac
  done
  ((${#FILES[@]})) || { echo "usage: $0 [--engine E] [--dpi N] [--out DIR] fig.tex ..." >&2; exit 2; }
}

report_log() {
  local log="$1"
  # Errors with two lines of context, then the warnings worth acting on.
  grep -n -A3 -E '^!|^[^ ]*.tex:[0-9]+: ' "$log" || true
  grep -E 'Missing character|Undefined control sequence|Package pgf(keys)? (Error|Warning)|Package tikz Warning|LaTeX Warning: (Reference|Font shape)|Overfull \\hbox' "$log" | sort -u | head -20 || true
}

to_png() {
  local pdf="$1" png="$2"
  if command -v pdftoppm >/dev/null; then
    pdftoppm -png -r "$DPI" -singlefile "$pdf" "${png%.png}"
  else
    magick -density "$DPI" "$pdf" -background white -alpha remove "$png"
  fi
}

build_one() {
  local tex dir name dest tmp
  tex="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
  dir="$(dirname "$tex")"; name="$(basename "$tex" .tex)"
  dest="${OUT:-$dir}"; mkdir -p "$dest"
  tmp="$(mktemp -d)"
  if (cd "$dir" && TEXINPUTS="$SKILL_DIR/styles:$dir:${TEXINPUTS:-}" \
      "$ENGINE" -interaction=nonstopmode -halt-on-error -file-line-error \
      -output-directory="$tmp" "$tex" >/dev/null 2>&1); then
    cp "$tmp/$name.pdf" "$dest/$name.pdf"
    to_png "$dest/$name.pdf" "$dest/$name.png"
    echo "OK   $name -> $dest/$name.png"
    report_log "$tmp/$name.log"
    rm -rf "$tmp"
  else
    echo "FAIL $name (log: $tmp/$name.log)"
    report_log "$tmp/$name.log"
    return 1
  fi
}

main() {
  parse_args "$@"
  local status=0
  for f in "${FILES[@]}"; do build_one "$f" || status=1; done
  exit "$status"
}

main "$@"
