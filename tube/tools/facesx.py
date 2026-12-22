#!/usr/bin/env python3
"""facesx.py SRC OUT: the parasite's copy of the face lists (master/src/
gfx-faces.asm, faces.py's), with the pirates' and the hermit's face lists
shared with their originals': the Cobra Mk III (pirate, type 24) uses the
Cobra Mk III's (11), the Python (pirate, 26) the Python's (12), the rock
hermit (15) the asteroid's (7), as each pair's lists differ only in the hue
ramps of their faces (asserted here: the same face count, normals and
vertices). The hues the shared list does not give are in a table a type,
FC_HUE24, FC_HUE26 and FC_HUE15 (a byte a face, in the list's order), which
f_ship patches its hue fetch to read for those types (gfx-frame.asm, IF
_TPART = 1). The hermit's detail list, the asteroid's again, is shared too;
the pirates' detail lists keep their own colours. And every empty detail
list (two zero bytes) is the first one's (the CPC plan's M8). Run by
tube/build.sh."""
import re, sys

PAIRS = ((24, 11), (26, 12), (15, 7))
src, out = sys.argv[1], sys.argv[2]
L = open(src, encoding='latin-1').read().split('\n')


def block(name):
    """the lines of the list .name, to the next label or blank line"""
    i = L.index('.' + name)
    j = i + 1
    while j < len(L) and L[j].startswith(' EQUB'):
        j += 1
    return i, j


def hues(name):
    i, j = block(name)
    rows = [re.match(r' EQUB (\d+) \+ 16 \* (\d+),(.*?)\s*\\', l) for l in L[i + 1:j]]
    assert all(rows), name
    return [(int(m.group(1)), int(m.group(2)), m.group(3)) for m in rows]


drop = set()
tabs = []
for t, o in PAIRS:
    a, b = hues('FC_S%d_F' % t), hues('FC_S%d_F' % o)
    assert len(a) == len(b) and all(x[0] == y[0] and x[2] == y[2] for x, y in zip(a, b)), (t, o)
    tabs.append((t, [x[1] for x in a]))
    i, j = block('FC_S%d_F' % t)
    drop.update(range(i, j))
# the hermit's detail list is the asteroid's
i15, j15 = block('FC_S15_D')
i7, j7 = block('FC_S7_D')
assert [l.split('\\')[0] for l in L[i15 + 1:j15]] == [l.split('\\')[0] for l in L[i7 + 1:j7]]
drop.update(range(i15, j15))
# M8: every empty detail list (no fins, no details: two zero bytes) is the
# first one's
empty = []
for k, l in enumerate(L):
    m = re.match(r'^\.(FC_S\d+_D)$', l)
    if m and k not in drop:
        i, j = block(m.group(1))
        if [x.split('\\')[0].strip() for x in L[i + 1:j]] == ['EQUB 0', 'EQUB 0']:
            empty.append(m.group(1))
for n in empty[1:]:
    i, j = block(n)
    drop.update(range(i, j))
R = []
for k, l in enumerate(L):
    if k in drop:
        continue
    for t, o in PAIRS:
        l = re.sub(r'^ EQUW FC_S%d_F(\s)' % t, r' EQUW FC_S%d_F\1' % o, l)
    l = re.sub(r'^ EQUW FC_S15_D(\s)', r' EQUW FC_S7_D\1', l)
    for n in empty[1:]:
        l = re.sub(r'^ EQUW %s(\s)' % n, r' EQUW %s\1' % empty[0], l)
    R.append(l)
R[0] = '\\ build/gfx-faces-t.asm -- the parasite\'s gfx-faces.asm, by tube/tools/facesx.py; do not edit.'
R.append('\\ the hue ramps of the shared face lists, a byte a face (tube/tools/facesx.py)')
for t, h in tabs:
    R.append('.FC_HUE%d' % t)
    R.append(' EQUB ' + ', '.join(str(x) for x in h))
open(out, 'w', encoding='latin-1').write('\n'.join(R) + '\n')
print('facesx: %d lines of lists shared, %d empty detail lists as one' % (len(drop), len(empty)))
