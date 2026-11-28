#!/usr/bin/env bash
# Compile the regression decks under every option set and summarise problems.
#
#   tests/check.sh                 every default variant (the ALL list below)
#   tests/check.sh serif fallback  only these variants
#   REALDECK=/path/to/deck tests/check.sh realdeck-serif realdeck-sans
#   HIRES=1 tests/check.sh default  also render every page at 110 dpi
#
# Variants:
#   default hei serif en sectionpage info mathdefault nologo fallback nonjuvisual
#   dept progress covered notes contrast allopts deptnonjv
#                    tests/stress.tex with one option set (see pretex_for below)
#   template         template.tex
#   edge             tests/edge.tex (review edge cases)
#   progress41       tests/progress41.tex: progress=bar on a 45-frame deck (first-pass overflow)
#   notespages       tests/notespages.tex: notes=show pages of normal, standout and closing frames
#   biblatex         tests/biblatex.tex (biblatex style=authoryear, tests/refs.bib; latexmk
#                    runs biber): \cite, \slidecite, \figsource[key], bibliography frames
#   biblatex-gb      the same deck with style=gb7714-2015 (numeric labels)
#   examples         every examples/*.tex that has a \documentclass, compiled from inside
#                    examples/ (one result line per file, named ex-<file>); skipped with a
#                    note while examples/ has none. EXAMPLES_DIR=... overrides the folder.
#   manual           docs/manual.tex, compiled from inside docs/; skipped with a note while
#                    it does not exist. MANUAL_TEX=... overrides the file.
#   realdeck-serif realdeck-serifcm realdeck-sans
#                    a copy of the deck in $REALDECK (main.tex + assets/), not in ALL
#   <name>           any other name compiles tests/<name>.tex if that file exists
#
# Output goes to build/tests/<variant>/ (override with OUT=..., absolute or relative to the
# current directory). For each variant the summary prints: errors (lines starting with ! or
# file:line:), Missing character warnings, Overfull \hbox warnings, page count, PDF size and
# compile time, and a contact sheet of all pages is written to <variant>/sheet.png.
#
# Exit status: 1 if any variant has errors, missing characters, no PDF, a timeout or a
# failed latexmk run (e.g. biber); skipped variants do not count. Overfull boxes do not count.
#
# Optional tools: pdftoppm + ImageMagick (magick or montage) for sheet.png and HIRES pages,
# pdfinfo for the page count (falls back to the .log). Without them the summary still works;
# a note says what was skipped. Each latexmk run is limited to TIMEOUT seconds (default 300).
# biber (biblatex variants): TeX Live's biber for macOS is a universal binary that extracts
# the part for this machine with `lipo -extract_family`, which some macOS lipo versions reject
# ("biber: extracting arm64 binary with lipo failed"). scripts/biber-shim.sh then makes a copy
# thinned to this machine's architecture once in build/biber-<arch>/, which is put first on
# PATH for the biblatex, examples and manual variants (a note says so). Elsewhere biber is
# used as installed.
#
# Test hooks understood by the theme (defined before \documentclass via pretex):
#   \GroupReportTestFallback     pretend no system fonts exist (TeX Live fonts only)
#   \GroupReportTestNoNjuvisual  pretend njuvisual/xsavebox are not installed
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=${OUT:-$ROOT/build/tests}
case $OUT in /*) ;; *) OUT=$PWD/$OUT ;; esac   # run() cds into the source dir
TIMEOUT=${TIMEOUT:-300}
EXAMPLES_DIR=${EXAMPLES_DIR:-$ROOT/examples}
MANUAL_TEX=${MANUAL_TEX:-$ROOT/docs/manual.tex}
case $EXAMPLES_DIR in /*) ;; *) EXAMPLES_DIR=$PWD/$EXAMPLES_DIR ;; esac
case $MANUAL_TEX in /*) ;; *) MANUAL_TEX=$PWD/$MANUAL_TEX ;; esac
ALL="default hei serif en sectionpage info mathdefault nologo fallback nonjuvisual template edge"
ALL="$ALL dept progress covered notes contrast allopts deptnonjv progress41 notespages biblatex biblatex-gb examples manual"
FAILED=""

have() { command -v "$1" >/dev/null 2>&1; }
note() { printf 'note: %s\n' "$*" >&2; }

if have timeout; then TIMEOUT_CMD="timeout $TIMEOUT"
elif have gtimeout; then TIMEOUT_CMD="gtimeout $TIMEOUT"
else TIMEOUT_CMD=""; note "no timeout/gtimeout command; latexmk runs without a time limit"
fi
if have magick; then MONTAGE="magick montage"
elif have montage; then MONTAGE="montage"
else MONTAGE=""
fi
have pdftoppm || note "pdftoppm not found; no sheet.png or HIRES pages"
[ -n "$MONTAGE" ] || ! have pdftoppm || note "ImageMagick (magick/montage) not found; no sheet.png"
have pdfinfo || note "pdfinfo not found; page counts are read from the .log"

pretex_for() { # prints the pretex of a stress.tex variant; fails for other names
  case "$1" in
    default)      printf '%s' '' ;;
    hei)          printf '%s' '\def\GRtestoptions{cjk=hei}' ;;
    serif)        printf '%s' '\def\GRtestoptions{font=serif}' ;;
    en)           printf '%s' '\def\GRtestoptions{lang=en}' ;;
    sectionpage)  printf '%s' '\def\GRtestoptions{sectionpage=true}' ;;
    info)         printf '%s' '\def\GRtestoptions{footline=info}' ;;
    mathdefault)  printf '%s' '\def\GRtestoptions{math=default}' ;;
    nologo)       printf '%s' '\def\GRtestoptions{logo=none}' ;;
    fallback)     printf '%s' '\def\GroupReportTestFallback{}' ;;
    nonjuvisual)  printf '%s' '\def\GroupReportTestNoNjuvisual{}' ;;
    dept)         printf '%s' '\def\GRtestoptions{department=cs}' ;;
    progress)     printf '%s' '\def\GRtestoptions{progress=bar}' ;;
    covered)      printf '%s' '\def\GRtestoptions{covered=transparent}' ;;
    notes)        printf '%s' '\def\GRtestoptions{notes=right}' ;;
    contrast)     printf '%s' '\def\GRtestoptions{contrast=high}' ;;
    allopts)      printf '%s' '\def\GRtestoptions{department=ai,progress=bar,covered=transparent,notes=show,contrast=high,lang=en,footline=info,sectionpage=true}' ;;
    deptnonjv)    printf '%s' '\def\GroupReportTestNoNjuvisual{}\def\GRtestoptions{department=cs}' ;;
    *)            return 1 ;;
  esac
}

BIBER_CHECKED=0
fix_biber() { # make biber runnable (see the header and scripts/biber-shim.sh); once per run
  [ $BIBER_CHECKED = 1 ] && return 0
  BIBER_CHECKED=1
  have biber || { note "biber not found; biblatex variants will fail"; return 0; }
  local dir
  dir=$(bash "$ROOT/scripts/biber-shim.sh")
  [ -z "$dir" ] || { PATH="$dir$PATH"; export PATH; }
}

summarise() { # name dir job seconds latexmk-exit-status
  local name=$1 dir=$2 job=$3 secs=$4 rc=$5 log="$2/$3.log" pdf="$2/$3.pdf"
  local err miss over pages size why=""
  err=$(grep -cE '^!|^[^ ]+\.(tex|sty|cls|def|cfg):[0-9]+:( |$)' "$log" 2>/dev/null); miss=$(grep -c 'Missing character' "$log" 2>/dev/null)
  over=$(grep -c 'Overfull \\hbox' "$log" 2>/dev/null)
  if have pdfinfo; then pages=$(pdfinfo "$pdf" 2>/dev/null | awk '/^Pages/{print $2}')
  else # TeX wraps log lines at 79 characters, so join them before matching
    pages=$(tr -d '\n' < "$log" 2>/dev/null | grep -o 'Output written on [^(]*([0-9]* page' | tail -n 1 | sed 's/.*(//; s/ page//')
  fi
  size=$( [ -f "$pdf" ] && wc -c < "$pdf" | tr -d ' ')
  [ -f "$pdf" ] || why="$why no-pdf"
  [ -f "$log" ] || why="$why no-log"
  [ "${err:-0}" = 0 ] || why="$why errors"
  [ "${miss:-0}" = 0 ] || why="$why missing-chars"
  case $rc in
    0) ;;
    124|137) why="$why timeout(${TIMEOUT}s)" ;;
    *) why="$why latexmk-exit-$rc" ;;
  esac
  printf "%-16s errors=%-3s missing=%-3s overfull=%-3s pages=%-4s size=%-9s time=%ss%s\n" \
    "$name" "${err:-?}" "${miss:-?}" "${over:-?}" "${pages:-?}" "${size:-?}" "$secs" "${why:+   FAIL:$why}"
  [ -z "$why" ] || FAILED="$FAILED $name"
  if [ -f "$pdf" ] && have pdftoppm; then
    if [ -n "$MONTAGE" ]; then
      rm -f "$dir"/s-*.png
      pdftoppm -r 40 -png "$pdf" "$dir/s" && $MONTAGE "$dir"/s-*.png -tile 6x -geometry +3+3 -background '#777' "$dir/sheet.png"
      rm -f "$dir"/s-*.png
    fi
    if [ "${HIRES:-0}" = 1 ]; then rm -f "$dir"/p-*.png; pdftoppm -r 110 -png "$pdf" "$dir/p"; fi
  fi
}

run() { # name srcdir texfile pretex [extra TEXINPUTS dirs]
  local name=$1 src=$2 tex=$3 pre=$4 extra=${5:-} dir="$OUT/$1" job t0 rc
  job=$(basename "$tex" .tex)
  rm -rf "$dir"; mkdir -p "$dir"
  t0=$SECONDS
  # The trailing ':' keeps TeX's default search path; max_print_line stops TeX from wrapping
  # log lines (long absolute paths would otherwise hide file:line: errors from the grep).
  ( cd "$src" && max_print_line=${max_print_line:-10000} TEXINPUTS="$ROOT:$src:${extra:+$extra:}${TEXINPUTS:+$TEXINPUTS:}" \
      $TIMEOUT_CMD latexmk -xelatex -interaction=nonstopmode -file-line-error \
      -outdir="$dir" ${pre:+-usepretex="$pre"} "$tex" >"$dir/latexmk.out" 2>&1 )
  rc=$?
  summarise "$name" "$dir" "$job" $((SECONDS - t0)) "$rc"
}

realdeck() { # name options
  local name=$1 opts=$2 src="$OUT/$1-src"
  [ -n "${REALDECK:-}" ] || { echo "$name: skipped (set REALDECK=/path/to/deck)"; return; }
  rm -rf "$src"; mkdir -p "$src"
  cp -R "$REALDECK"/*.tex "$REALDECK"/assets "$src"/ 2>/dev/null
  cp "$ROOT"/beamer*GroupReport.sty "$src"/
  [ -d "$ROOT/assets" ] && cp -R "$ROOT/assets/." "$src/assets/" 2>/dev/null
  if [ -n "$opts" ]; then
    sed -i.bak "s/\\\\usetheme{GroupReport}/\\\\usetheme[$opts]{GroupReport}/" "$src/main.tex"
  fi
  run "$name" "$src" main.tex ''
}

examples() { # every standalone deck in $EXAMPLES_DIR, compiled from inside that folder
  local f any=0
  if [ -d "$EXAMPLES_DIR" ]; then
    for f in "$EXAMPLES_DIR"/*.tex; do
      [ -f "$f" ] && grep -q '^[^%]*\\documentclass' "$f" || continue
      any=1
      run "ex-$(basename "$f" .tex)" "$EXAMPLES_DIR" "$(basename "$f")" ''
    done
  fi
  [ $any = 1 ] || printf '%-16s skipped (no .tex with \\documentclass in %s)\n' examples "$EXAMPLES_DIR"
}

manual() { # the manual; build/examples is on TEXINPUTS so it can show pages of the examples
  if [ -f "$MANUAL_TEX" ]; then
    run manual "$(cd "$(dirname "$MANUAL_TEX")" && pwd)" "$(basename "$MANUAL_TEX")" '' "$ROOT/build/examples"
  else
    printf '%-16s skipped (%s does not exist)\n' manual "$MANUAL_TEX"
  fi
}

[ $# -gt 0 ] && LIST="$*" || LIST=$ALL
for v in $LIST; do
  case "$v" in
    template)        run template "$ROOT" template.tex '' ;;
    edge)            run edge "$ROOT/tests" edge.tex '' ;;
    biblatex)        fix_biber; run biblatex "$ROOT/tests" biblatex.tex '' ;;
    biblatex-gb)     fix_biber; run biblatex-gb "$ROOT/tests" biblatex.tex '\def\GRbibstyle{gb7714-2015}' ;;
    examples)        fix_biber; examples ;;
    manual)          fix_biber; manual ;;
    realdeck-serif)  realdeck realdeck-serif 'font=serif' ;;
    realdeck-serifcm) realdeck realdeck-serifcm 'font=serif,math=default' ;;
    realdeck-sans)   realdeck realdeck-sans '' ;;
    *)
      if pre=$(pretex_for "$v"); then run "$v" "$ROOT/tests" stress.tex "$pre"
      elif [ -f "$ROOT/tests/$v.tex" ]; then run "$v" "$ROOT/tests" "$v.tex" ''
      else printf '%-16s FAIL: unknown variant (no tests/%s.tex)\n' "$v" "$v"; FAILED="$FAILED $v"
      fi ;;
  esac
done

if [ -n "$FAILED" ]; then echo "FAILED:$FAILED"; exit 1; fi
exit 0
