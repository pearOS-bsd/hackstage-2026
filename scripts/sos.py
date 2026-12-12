#!/usr/bin/env python3
"""Approximate recreation of the hook of 5GANG - SOS (official video, Selly's channel; used with the group's consent, for this
event only) for GarageBand's Musical Typing, as a REEF_KEYS string.
The facts come from analysing the official audio with librosa (analyze_song.py): about 152 BPM, F minor, chords per bar (Fm,
Fm, Bb, Bb, Gm, Fm, Db, Fm ...), and the sung line around C Bb Ab G found by pitch tracking the mix (not a note by note
transcription: the real vocal melody needs the producer's MIDI).
usage: sos.py [START_SECONDS] -> keys on stdout, run length on stderr.
       sos.py --rel [ZERO]  -> the same keys from R (record) on, with every time minus ZERO (default: the time of R, so
                               "0.000:r;3.000:..."); for REEF_KEYS_FIFO's "keys:" command, sent when the project is ready.  Musical Typing: a C4 w Db4 s D4 e Eb4 f F4 g G4 y Ab4 u Bb4 k C5 o Db5 p Eb5"""
import sys
REL = len(sys.argv) > 1 and sys.argv[1] == '--rel'
if REL: del sys.argv[1]
T0 = 103.0 if REL else (float(sys.argv[1]) if len(sys.argv) > 1 else 103.0)
ZERO = (float(sys.argv[1]) if len(sys.argv) > 1 else 100.0) if REL else 0.0
BPM = 152.0
E8 = 60.0 / BPM / 2
KEY = {60:'a',61:'w',62:'s',63:'e',64:'d',65:'f',66:'t',67:'g',68:'y',69:'h',70:'u',71:'j',72:'k',73:'o',75:'p'}
def fold(m):
    pc = m % 12
    pc = {9: 8, 11: 10, 4: 3, 2: 3, 6: 5}.get(pc, pc)      # keep to F minor: A->Ab, B->Bb (pitch tracker noise)
    m = 60 + pc
    return m + 12 if pc in (10, 8, 7, 5) and False else m
# the hook as tracked, 4 bars of 8 eighths (midi, -1 = rest)
HOOK = [[-1,72,72,70,-1,60,58,58],
        [56,60,60,58,60,60,56,60],
        [-1,48,56,48,56,60,57,59],
        [55,60,60,58,-1,-1,58,58]]
def note(m):
    if m < 0: return None
    pc = {9: 8, 11: 10, 4: 3, 2: 3, 6: 5}.get(m % 12, m % 12)
    n = 60 + pc
    if m >= 70 and pc <= 3: n += 12       # high C, Db, Eb stay in the upper octave
    if m >= 70 and pc == 0: n = 72
    return KEY.get(n)
CHORDS = ['f','f','u','u','g','f','w','f']       # Fm Fm Bb Bb Gm Fm Db Fm
ev = []
bars = 16
for b in range(bars):
    base = b * 8
    for i, m in enumerate(HOOK[b % 4]):
        k = note(m)
        if k: ev.append((base + i, k, 1))
    ev.append((base, CHORDS[b % 8], 2))
    ev.append((base + 3, CHORDS[b % 8], 1))        # the syncopated stab
last = bars * 8
ev += [(last, 'f', 8), (last, 'y', 8), (last, 'k', 8)]
items = ["93:k", "95:cmd+k", "100:r"]       # k at 93: the metronome off (before Musical Typing takes the keys)
end = T0
for (e, k, ln) in sorted(ev):
    t = T0 + e * E8
    items.append("%.3f:%s/%d" % (t, k, max(90, int(ln * E8 * 1000 * 0.9))))
    end = max(end, t + ln * E8)
stop = end + 1.5
items += ["%.3f:Space" % stop, "%.3f:Return" % (stop + 2), "%.3f:Space" % (stop + 4)]
if REL:
    # from R on only (the metronome k and cmd+K are sent by the caller when it sees the project window)
    rel = []
    for it in items:
        t, k = it.split(':', 1)
        if float(t) >= 100.0:
            rel.append("%.3f:%s" % (float(t) - ZERO, k))
    items = rel
print(";".join(items))
print("%.0f" % (stop + 4 + (end - T0) + 10 - ZERO), file=sys.stderr)
