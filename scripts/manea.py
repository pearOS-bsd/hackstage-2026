#!/usr/bin/env python3
"""An original manea in D Hijaz (D Eb F# G A Bb C D) for GarageBand's Musical Typing, as a REEF_KEYS string.
usage: manea.py [START_SECONDS]  -> prints the keys string (cmd+K at 95, R at 100, the tune from START, stop, rewind, play back)
Keys (Musical Typing, a = C4): s D, e Eb, t F#, g G, h A, u Bb, k C5, l D5. 120 BPM: one eighth note = 0.25 s."""
import sys
T0 = float(sys.argv[1]) if len(sys.argv) > 1 else 103.0
E8 = 0.25
# (eighth, key, length in eighths) per bar of 8 eighths
A1 = [(0,'g',1),(1,'h',1),(2,'u',2),(4,'h',1),(5,'g',1),(6,'t',2)]
A2 = [(0,'e',2),(2,'t',1),(3,'g',1),(4,'h',4)]
A3 = [(0,'g',1),(1,'h',1),(2,'u',2),(4,'k',2),(6,'u',1),(7,'h',1)]
A4 = [(0,'g',2),(2,'t',1),(3,'e',1),(4,'s',4)]
B5 = [(0,'h',1),(1,'u',1),(2,'k',2),(4,'l',2),(6,'k',1),(7,'u',1)]
B6 = [(0,'k',2),(2,'u',1),(3,'h',1),(4,'g',2),(6,'t',2)]
B7 = [(0,'u',1),(1,'h',1),(2,'g',1),(3,'t',1),(4,'e',2),(6,'t',1),(7,'g',1)]
B8 = [(0,'h',2),(2,'g',1),(3,'t',1),(4,'s',4)]
END = [(0,'g',1),(1,'h',1),(2,'u',2),(4,'k',1),(5,'u',1),(6,'h',2)]
FIN = [(0,'e',1),(1,'t',1),(2,'g',2),(4,'s',4)]
bars = [A1,A2,A3,A4, B5,B6,B7,B8, A1,A2,END,FIN]
ev = []
for b, bar in enumerate(bars):
    base = b * 8
    for (e, k, ln) in bar:
        ev.append((base + e, k, ln))
    # the "dum" under the tune: D on the first and the fifth eighth (not on the last bar, a long D there)
    ev.append((base, 's', 1))
    if b != len(bars) - 1:
        ev.append((base + 4, 's', 1))
# closing chord: D + A + D, held
last = (len(bars)) * 8
ev += [(last, 's', 8), (last, 'h', 8), (last, 'l', 8)]
items = ["95:cmd+k", "100:r"]
end = T0
for (e, k, ln) in sorted(ev):
    t = T0 + e * E8
    items.append("%.3f:%s/%d" % (t, k, max(120, int(ln * E8 * 1000 * 0.92))))
    end = max(end, t + ln * E8)
stop = end + 1.5
items += ["%.3f:Space" % stop, "%.3f:Return" % (stop + 2), "%.3f:Space" % (stop + 4)]
print(";".join(items))
print("%.1f" % (stop + 4 + len(bars) * 8 * E8 + 8), file=sys.stderr)   # seconds: when to stop the run
