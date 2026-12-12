#!/bin/sh
# GarageBand 10.4.15 on Linux through reef, the whole demo in one command:
# start, skip the sound download, new empty project, Create (Classic Electric Piano track), Musical Typing (cmd+K),
# record (R) C D E F G A B C, stop (Space), back to the start (Return), play the recording (Space).
#
# usage: gb-demo.sh [--display] [--out DIR] [--app PATH]
#   default    headless: a private sway (own XDG_RUNTIME_DIR, never the user's display), sound to a null sink
#              ("reefnull", made if missing), screenshots and the null sink's level per second in DIR
#   --display  on the user's own desktop (Wayland/X11 of this session) and default speakers; watch and listen
set -e
APP=${GB_APP:-$HOME/Applications/GarageBand.app/Contents/MacOS/GarageBand}
REEF=${REEF:-/usr/bin/reef}
OUT=${TMPDIR:-/tmp}/gb-demo.$(date +%H%M%S)
SHOW=0
while [ $# -gt 0 ]; do
  case $1 in
    --display) SHOW=1 ;;
    --out) OUT=$2; shift ;;
    --app) APP=$2; shift ;;
    *) sed -n '2,11p' "$0"; exit 2 ;;
  esac
  shift
done
mkdir -p "$OUT"
say() { echo "[$(date +%H:%M:%S)] $*"; }
[ -x "$APP" ] || { echo "GarageBand not found: $APP (set GB_APP)"; exit 1; }
if pgrep -f "^$APP" >/dev/null; then echo "GarageBand is already running"; exit 1; fi

# reef uses the passwd home: GarageBand would reopen the last project or warn about the auto-saved one.
HOMEDIR=$(getent passwd "$(id -un)" | cut -d: -f6)
rm -rf "$HOMEDIR"/Music/GarageBand/Untitled*.band "$HOMEDIR/Library/Saved Application State/com.apple.garageband10.savedState"
python3 - "$HOMEDIR/Library/Preferences/com.apple.garageband10.plist" <<'EOF'
import plistlib, sys, os
p = sys.argv[1]
if os.path.exists(p):
    d = plistlib.load(open(p, 'rb'))
    for k in [k for k in d if 'Untitled' in repr(d[k]) or k == 'NSRecentDocumentURLs']:
        del d[k]
    plistlib.dump(d, open(p, 'wb'), fmt=plistlib.FMT_BINARY)
EOF
say "clean state: no Untitled project, saved state or recent documents"

SWAY=
if [ $SHOW = 0 ]; then
  pactl list short sinks | grep -q reefnull || pactl load-module module-null-sink sink_name=reefnull >/dev/null
  # the private runtime dir hides the session's sound server socket: name it
  export PULSE_SINK=reefnull PULSE_SERVER=${PULSE_SERVER:-unix:${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/pulse/native}
  RUN=$OUT/xdg; mkdir -p "$RUN"; chmod 700 "$RUN"
  printf 'output HEADLESS-1 resolution 1600x1000\ndefault_border none\n' > "$OUT/sway.cfg"
  (unset DISPLAY WAYLAND_DISPLAY; XDG_RUNTIME_DIR=$RUN WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman \
     exec sway -c "$OUT/sway.cfg" > "$OUT/sway.log" 2>&1) &
  SWAY=$!
  for i in $(seq 50); do [ -S "$RUN/wayland-1" ] && break; sleep 0.2; done
  unset DISPLAY
  export XDG_RUNTIME_DIR=$RUN WAYLAND_DISPLAY=wayland-1
  MONITOR=reefnull.monitor
  say "headless sway on $RUN, sound to the null sink reefnull"
else
  MONITOR=@DEFAULT_MONITOR@
  say "on this desktop, sound to the default output"
fi
shot() { [ $SHOW = 0 ] && grim -t png "$OUT/$1.png" && say "screenshot $OUT/$1.png" || true; }

KEYS=${GB_KEYS:-"95:cmd+k;100:r;105:a/400;106:s/400;107:d/400;108:f/400;109:g/400;110:h/400;111:j/400;112:k/700;115:Space;117:Return;119:Space;133:Space"}
REEF_IGNORE_UNRECOGNIZED=1 REEF_PRESS="10:Download Later;15:Resume Later;30:Choose;50:Create" REEF_KEYS="$KEYS" \
  timeout -s KILL ${GB_TIMEOUT:-150} "$REEF" --stub-missing "$APP" > "$OUT/garageband.log" 2>&1 &
GB=$!
say "GarageBand started (log $OUT/garageband.log); the steps come at fixed times:"
say "  10 s Download Later, 15 s Resume Later, 30 s Choose (empty project), 50 s Create (piano track)"
say "  95 s Musical Typing, 100 s R (record), 105-112 s keys a s d f g h j k (C D E F G A B C), 115 s Space (stop)"
say "  117 s Return (to the start), 119 s Space (play the recording), 133 s Space (stop)"
sleep 70; shot 1-track
sleep 40; shot 2-recording
sleep 6; shot 3-recorded-region
timeout 20 parec -d $MONITOR --format=s16le --rate=48000 --channels=2 --raw > "$OUT/playback.raw" &
sleep 10; shot 4-playing-back
wait $GB 2>/dev/null || true   # ends at 150 s (timeout)
[ -n "$SWAY" ] && kill $SWAY 2>/dev/null || true
grep "^press:\|^key:\|demoted\|crashed" "$OUT/garageband.log" | sed 's/^/    /' || true
say "playback, level per second (rms, peak, dominant Hz) from $MONITOR:"
python3 - "$OUT/playback.raw" <<'EOF'
import sys
try:
    import numpy as np
except ImportError:
    sys.exit('    (numpy missing: no level)')
a = np.frombuffer(open(sys.argv[1], 'rb').read(), dtype=np.int16).reshape(-1, 2)[:, 0].astype(float)
r = 48000
loud = 0
for s in range(len(a) // r):
    x = a[s * r:(s + 1) * r]
    f = np.abs(np.fft.rfft(x * np.hanning(r)))
    rms = np.sqrt((x * x).mean())
    loud += rms > 800
    print('    %3d s  rms %5d  peak %5d  %4d Hz' % (s + 116, rms, abs(x).max(), f[20:].argmax() + 20))
print('    RESULT: %s' % ('the recording played back (%d loud seconds)' % loud if loud >= 3 else 'no playback heard'))
EOF
say "done; files in $OUT"
