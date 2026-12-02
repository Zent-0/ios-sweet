#!/bin/bash
# lavender: the gold cores (Kryo 260 Gold, ARMv8.0) have no LSE. osfmk/arm/commpage/commpage_asm.s uses
# `casa` in the two preemption-free-zone routines (pfz_trylock_and_enqueue / _dequeue). Replace each
# with an equivalent load-acquire/store-exclusive loop (same result registers, only w12/w13 clobbered
# and restored through the stack). Runs inside the xnu source tree (build.sh runs patches/*.sh there).
set -euo pipefail
python3 - <<'PY'
import re
p = 'osfmk/arm/commpage/commpage_asm.s'
s = open(p).read()
pat = re.compile(r'^([ \t]*)casa[ \t]+w10,[ \t]*w11,[ \t]*\[(x[0-9]+)\][^\n]*$', re.M)
def repl(m):
    ind, base = m.group(1), m.group(2)
    return '\n'.join(ind + l for l in [
        '// lavender: casa w10, w11, [%s] as an LL/SC loop (no LSE on ARMv8.0)' % base,
        'stp x12, x13, [sp, #-16]!',
        '1:',
        'ldaxr w12, [%s]' % base,
        'cmp w12, w10',
        'b.ne 2f',
        'stxr w13, w11, [%s]' % base,
        'cbnz w13, 1b',
        '2:',
        'clrex',
        'mov w10, w12',
        'ldp x12, x13, [sp], #16',
    ])
s2, n = pat.subn(repl, s)
if n != 2:
    raise SystemExit('expected 2 casa instructions in %s, found %d' % (p, n))
open(p, 'w').write(s2)
print('lavender: replaced %d casa instructions in %s' % (n, p))
PY
