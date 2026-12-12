#!/bin/bash
# ASAN/UBSAN over the kiln suite on both driver paths (4a pattern, 4b2 head):
# every case in tests/kiln/*.kiln compiled with -S and to a .bin by the
# sanitizer build of the kiln compiler. A hit is a sanitizer report or a
# crash signal; error cases exiting nonzero are not hits.
#
# Usage: bash tools/san_kiln.sh   (from anywhere; the repo root is derived
# from the script location). The sanitizer kiln is built at build/kiln-asan
# if missing or older than src/kiln (gcc -O1 -g -fsanitize=address,undefined
# over the sorted sources, the 4a pattern); set SAN=/path/to/kiln to reuse
# an existing build.
#
# Expected output: "san suite: <4 x cases> runs, hits: 0" - every case through
# both driver paths plain AND with -O (compile with -S, compile to a .bin; the
# phase-21 -O legs ride the same matrix). Runtime class: a few minutes (plus
# the one-off sanitizer build when build/kiln-asan is missing/stale).
#
# Promoted from /tmp/opencode/kiln_san_suite.sh (phase 4b2 review).
cd "$(dirname "$0")/.." || exit 1
export ASAN_OPTIONS=detect_leaks=0
# WHY leaks stay off: the kiln compiler deliberately does not free its
# malloc'd pool/arena at exit (one-shot host tool), so LeakSanitizer would
# report that arena on every single run. A hits-with-leaks-off run is the
# real signal; a hits-with-leaks-on run only proves the protocol broke.
SAN=${SAN:-build/kiln-asan}
if [ ! -x "$SAN" ] || [ -n "$(find src/kiln -name '*.c' -newer "$SAN" -print -quit)" ]; then
  echo "building sanitizer kiln -> $SAN"
  mkdir -p "$(dirname "$SAN")"   # a bare checkout has no build/ for the default target
  # shellcheck disable=SC2046
  gcc -O1 -g -fsanitize=address,undefined -fno-omit-frame-pointer \
      -w -I . -I src/kiln -o "$SAN" $(ls src/kiln/*.c | sort) || exit 1
fi
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
runs=0; hits=0
for f in tests/kiln/*.kiln; do
  # the -O legs (phase 21): every case also through the peephole passes, both
  # driver paths - the refuse-paths (rules declining) are as much under test
  # as the folds
  for mode in "-S -o /dev/null" "-o $TMP/s.bin" "-O -S -o /dev/null" "-O -o $TMP/s.bin"; do
    out=$($SAN $mode "$f" 2>&1); rc=$?
    runs=$((runs+1))
    if echo "$out" | grep -qE "AddressSanitizer|LeakSanitizer|runtime error" || [ $((rc > 128 ? rc : 0)) -gt 128 ]; then
      hits=$((hits+1)); echo "HIT $f ($mode) rc=$rc"; echo "$out" | head -5
    fi
  done
done
echo "san suite: $runs runs, hits: $hits"
