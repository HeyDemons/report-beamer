#!/usr/bin/env bash
# Make biber runnable on macOS. Prints a directory followed by ':' to put first on PATH, or
# nothing when biber runs as installed (always the case on Linux, e.g. in CI):
#
#   PATH="$(bash scripts/biber-shim.sh)$PATH" latexmk -xelatex deck.tex
#
# TeX Live's biber for macOS is a universal (x86_64 + arm64) binary that, when it starts,
# extracts the part for this machine with `lipo -extract_family`; some macOS lipo versions
# reject that option ("biber: extracting arm64 binary with lipo failed"). If `biber --version`
# fails on macOS, a copy thinned to this machine's architecture is made once in
# build/biber-<arch>/ (next to this script's parent folder) and that folder is printed; a note
# on stderr says so. Used by the Makefile, scripts/package.sh and tests/check.sh.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
command -v biber >/dev/null 2>&1 || exit 0
biber --version >/dev/null 2>&1 && exit 0
if [ "$(uname -s)" != Darwin ] || ! command -v lipo >/dev/null 2>&1; then
  echo "note: biber does not run (biber --version fails); biblatex decks will fail" >&2
  exit 0
fi
arch=$(uname -m)
dir="$ROOT/build/biber-$arch"
if [ ! -x "$dir/biber" ] || ! "$dir/biber" --version >/dev/null 2>&1; then
  # thin into a temporary file first, so that parallel make jobs never run a half-written copy
  mkdir -p "$dir" &&
    lipo "$(command -v biber)" -thin "$arch" -output "$dir/biber.$$" 2>/dev/null &&
    mv -f "$dir/biber.$$" "$dir/biber"
  rm -f "$dir/biber.$$"
fi
if [ -x "$dir/biber" ] && "$dir/biber" --version >/dev/null 2>&1; then
  echo "note: biber does not run as installed; using a copy thinned to $arch in $dir" >&2
  printf '%s:' "$dir"
else
  echo "note: biber does not run (biber --version fails); biblatex decks will fail" >&2
fi
exit 0
