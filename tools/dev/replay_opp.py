"""replay_opp.py OPPONENTS LOG...: every car's place in a race and in its replay, tick by tick (replay_opp.sh)."""
import re, sys
n = int(sys.argv[1]) + 1; bad = 0
for path in sys.argv[2:]:
    runs = {1: {}, 2: {}}
    for l in open(path, errors='replace'):
        if ' peek ' not in l: continue
        v = [int(x, 16) for x in re.findall(r'=([0-9a-f]+)\(', l)]
        if len(v) < 4 + 3 * n or v[0] not in runs: continue
        t = v[1] - v[2] - (v[3] & 0xff if v[0] == 2 else 0)
        c = v[-3 * n:]
        c = [(x - (1 << 32) if x >> 31 else x) / 65536 for x in c]
        if t > 0: runs[v[0]].setdefault(t, [tuple(c[i:i + 3]) for i in range(0, 3 * n, 3)])
    ts = sorted(set(runs[1]) & set(runs[2]))
    print(f'{path}: {len(runs[1])} race ticks, {len(runs[2])} replay ticks, {len(ts)} in both')
    if len(ts) < 1000: bad = 1; print('FAIL too few')
    for i in range(n):
        d = [(t, max(abs(a - b) for a, b in zip(runs[1][t][i], runs[2][t][i]))) for t in ts]
        first = next((t for t, x in d if x > 0), None); unit = next((t for t, x in d if x > 1), None)
        near = min((max(abs(a - b) for a, b in zip(runs[1][t][0], runs[1][t][i])) for t in ts), default=0) if i else 0
        ok = unit is None; bad |= not ok
        print(('OK  ' if ok else 'FAIL'), 'player    ' if not i else f'opponent {i}', f'at most {max((x for _, x in d), default=0):.4f} units off; first off at tick {first}, over a unit at {unit}'
              + (f'; nearest to the player {near:.0f}' if i else ''))
sys.exit(bad)
