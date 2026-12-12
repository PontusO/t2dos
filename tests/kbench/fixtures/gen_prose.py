#!/usr/bin/env python3
"""Generate prose.txt - the kbench fixture (deterministic, pure ASCII).

A prose-shaped text for the string-wall twins: linecount (the wc shape),
wordfreq (the grep shape), hexfmt and checksum (byte loops over the same
bytes). The word bag weights the eight wordfreq targets high enough that
every target matches hundreds of times, and the separators mix single
spaces, double spaces and tabs so the word-splitting branch runs.

Sizes the twins assume: the file stays under the 32768-byte text buffer
they read into (bench_kiln.py re-checks this before any run).

Rerun only to deliberately move the fixture - the digests in the twins'
comments are pinned to these exact bytes.
"""
import random

random.seed(20261212)

# 40 pick-slots: the targets sit on several slots each, the plain words once
pat = [None] * 40
for slot, w in ((0, 'kernel'), (5, 'kernel'), (11, 'kernel'),
                (1, 'memory'), (9, 'memory'), (27, 'memory'),
                (2, 'buffer'), (17, 'buffer'), (33, 'buffer'),
                (3, 'value'), (21, 'value'),
                (4, 'runner'), (25, 'runner'), (31, 'runner'), (37, 'runner'),
                (6, 'system'), (14, 'system'), (29, 'system'),
                (7, 'the'), (8, 'the'), (12, 'the'), (16, 'the'), (20, 'the'),
                (24, 'the'), (28, 'the'), (32, 'the'), (36, 'the'),
                (10, 'and'), (13, 'and'), (19, 'and'), (35, 'and')):
    pat[slot] = w
plain = ['of', 'line', 'word', 'byte', 'stream', 'table', 'frame', 'stack',
         'probe', 'clock', 'thread', 'block', 'cell', 'queue', 'index']
free = [i for i in range(40) if pat[i] is None]
for i, w in zip(free, plain):
    pat[i] = w

out = []
size = 0
while size < 27500:
    line = []
    for _ in range(4 + random.randrange(9)):
        line.append(pat[random.randrange(40)])
    parts = []
    for w in line:
        r = random.randrange(23)
        if parts and r == 0:
            parts.append('  ')          # a double space between words
        elif parts and r == 1:
            parts.append('\t')          # a tab between words
        elif parts:
            parts.append(' ')
        parts.append(w)
    out.append(''.join(parts))
    size += len(out[-1]) + 1
    if random.randrange(11) == 0:
        out.append('')                  # a blank line: a paragraph break
        size += 1

text = '\n'.join(out) + '\n'
with open('prose.txt', 'w') as f:
    f.write(text)
print('%d bytes, %d lines' % (len(text), text.count('\n')))
