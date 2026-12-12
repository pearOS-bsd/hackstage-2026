#!/usr/bin/env python3
"""An ORIGINAL minor-key trap piano loop in F minor (F G Ab Bb C Db Eb), for GarageBand's Musical Typing, as a REEF_KEYS
string. Made for the demo, in the general style the public data gives for Romanian melodic trap (minor key, sparse piano,
half-time feel, rolling hi-hat imitation); no melody, chord sequence or lyric of any existing song.
usage: trap.py [START_SECONDS] -> keys on stdout (cmd+K at 95, R at 100, tune from START, stop, rewind, play), run length on stderr
Musical Typing, a = C4:  a C4, w Db4, e Eb4, f F4, g G4, y Ab4, u Bb4, k C5, o Db5, p Eb5.  120 BPM: an eighth = 0.25 s."""
import sys
T0 = float(sys.argv[1]) if len(sys.argv) > 1 else 103.0
E8 = 0.25
# melody, per bar (eighth, key, length in eighths)
M1 = [(0,'k',2),(2,'u',1),(3,'y',1),(4,'g',2),(6,'f',2)]          # Fm
M2 = [(0,'o',2),(2,'k',1),(3,'u',1),(4,'y',4)]                    # Db
M3 = [(0,'k',1),(1,'p',1),(2,'o',2),(4,'k',2),(6,'y',2)]          # Ab
M4 = [(0,'u',2),(2,'g',1),(3,'e',1),(4,'g',1),(5,'f',3)]          # Eb back to Fm
# bass stabs: root on the 1 and the "and" of the 3 (eighth 5): Fm Db Ab Eb
BASS = ['f','w','a','e']
# hi-hat imitation: the high Eb on every eighth, a short roll of 16ths at the end of each bar (from the 3rd pass)
def hats(roll):
    h = [(i, 'p', 0.45) for i in (1,3,5)]
    if roll: h += [(6.0,'p',0.3),(6.5,'p',0.3),(7.0,'p',0.3),(7.5,'p',0.3)]
    return h
ev = []
motif = [M1, M2, M3, M4]
for rep in range(3):
    for b, bar in enumerate(motif):
        base = (rep * 4 + b) * 8
        for (e, k, ln) in bar:
            ev.append((base + e, k, ln))
        ev.append((base, BASS[b], 1))
        ev.append((base + 5, BASS[b], 1))
        if rep >= 1:
            for (e, k, ln) in hats(rep == 2):
                ev.append((base + e, k, ln))
# last chord: F minor, held
last = 12 * 8
ev += [(last, 'f', 8), (last, 'y', 8), (last, 'k', 8)]
items = ["95:cmd+k", "100:r"]
end = T0
for (e, k, ln) in sorted(ev):
    t = T0 + e * E8
    items.append("%.3f:%s/%d" % (t, k, max(90, int(ln * E8 * 1000 * 0.9))))
    end = max(end, t + ln * E8)
stop = end + 1.5
items += ["%.3f:Space" % stop, "%.3f:Return" % (stop + 2), "%.3f:Space" % (stop + 4)]
print(";".join(items))
print("%.0f" % (stop + 4 + (end - T0) + 10), file=sys.stderr)
