#!/usr/bin/env python3
"""Generate the prelude image the kiln binary carries.

  genprelude.py SRC OUT   e.g. tools/genprelude.py src/kiln/prelude.kiln src/kiln/prelude_img.c

The source's bytes become a NUL-terminated char array the driver lexes as the
program's implicit first source. The output is byte-stable on purpose (fixed
header, sixteen decimal values per line): make regenerates the file from the
source and make check diffs a fresh run against the committed one, so any
drift - edited source or a nondeterministic generator - fails like a stale
golden does. The committed prelude_img.c is what the board build compiles:
this script is PC-only and never runs there.
"""
import sys

HEADER = (
    "// prelude_img.c - generated from src/kiln/prelude.kiln by\n"
    "// tools/genprelude.py: the prelude as the bytes the driver lexes.\n"
    "// Do not edit - `make` regenerates it and `make check` fails when the\n"
    "// two disagree. The trailing 0 is the lexer's end of the source.\n"
    "char prelude_img[] = {\n"
)


def main():
    if len(sys.argv) != 3:
        raise SystemExit('usage: genprelude.py SRC OUT')
    data = open(sys.argv[1], 'rb').read() + b'\x00'
    vals = [str(b) for b in data]
    out = [HEADER]
    for i in range(0, len(vals), 16):        # sixteen to a line, like emit_bytes
        out.append('  ' + ', '.join(vals[i:i + 16]) + ',\n')
    out.append('};\n')
    open(sys.argv[2], 'w').write(''.join(out))


if __name__ == '__main__':
    main()
