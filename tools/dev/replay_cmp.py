"""replay_cmp.py RACE.log REPLAY.log: the player's car in a race and in its replay, tick by tick (used by
replay_long.sh and replay_setup.sh; the two may be one log). Both runs log INSANE_PEEK=$PEEK (below)."""
import re, sys

# race mode (1 race, 2 replay), ticks recorded or read, ticks not driven yet, replay at its end, the setup's type,
# the last record's ticks (playing: those not taken from it yet), the player's car: its place (16.16)
PEEK = '1c54d04,1c119a0,155d3a8,1c3a12c,1c4d944,1c3f160,1c4d988>30:3'

def runs(path):
    """{mode: ({tick: (x, y, z)}, {setup types}, reached its end)}"""
    out = {1: ({}, set(), False), 2: ({}, set(), False)}
    line = re.compile(r'peek \d+((?: [0-9a-f]+(?:=[0-9a-f]+\(\S+\)|>-))+)')
    for l in open(path, errors='replace'):
        m = line.search(l)
        if not m: continue
        v = re.findall(r'=([0-9a-f]+)\(', m[1])
        if len(v) != 9: continue            # (no car yet)
        v = [int(x, 16) for x in v]
        if v[0] not in out: continue
        at, types, end = out[v[0]]
        t = v[1] - v[2] - (v[5] & 0xff if v[0] == 2 else 0)
        types.add(v[4])
        place = tuple((x - (1 << 32) if x >> 31 else x) / 65536 for x in v[6:])
        if t: at.setdefault(t, place)
        else: at[t] = place                 # (put in its place while the race loads: the last one)
        out[v[0]] = at, types, end or (v[0] == 2 and v[3] == 1 and t > 0)
    return out

def compare(race, replay, since=0, until=1 << 60):
    """(ticks compared, last one, farthest apart, first tick apart by over a unit or None)"""
    n = last = far = 0
    first = None
    for t in sorted(set(race) & set(replay)):
        if not since <= t < until: continue
        d = max(abs(a - b) for a, b in zip(race[t], replay[t]))
        n += 1; last = t; far = max(far, d)
        if d > 1 and first is None: first = t
    return n, last, far, first

def tick_at(b, offset):
    """the race's tick whose record holds the file's byte `offset`; and the file's ticks"""
    p = b.index(0, 1) + 1
    n = b[p + 14]; p += 15
    kinds = []
    for _ in range(n):
        kinds.append(b[p])
        p = b.index(0, b.index(0, p + 1) + 1) + 5
    t = 0; at = None
    while p < len(b) and b[p] != 0xa7:
        t += b[p]; p += 1
        for k in kinds:
            if k in (1, 4): p += 1 + bin(b[p] & 0x7f).count('1')
        if at is None and p > offset: at = t
    return at, t

if __name__ == '__main__':
    a, b = runs(sys.argv[1])[1], runs(sys.argv[2])[2]
    print('race: %d ticks, setup %s; replay: %d ticks, setup %s, end %s' % (len(a[0]), a[1], len(b[0]), b[1], b[2]))
    print('compared %d, last tick %d, at most %.3f apart, first over 1 unit: %s' % compare(a[0], b[0]))
