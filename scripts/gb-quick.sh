#!/bin/sh
# GarageBand quick demo: every step is fired as soon as the previous one is done (no fixed timers).
# The steps are sent through REEF_KEYS_FIFO (AppKit wrapper test aid, private prefix ~/.local/share/reef-gbq/prefix):
#   Download Later (REEF_PRESS), Resume Later once Download Later was pressed, Choose once Resume Later was pressed,
#   Create once Choose was pressed, then, when the project window has finished building (the log is quiet), K (metronome
#   off), cmd+K (Musical Typing), R (record, one bar count-in) and the SOS recreation (sos.py --rel) at fixed times from R,
#   Space (stop), Return (to the start), Space (play back), Space (stop) at the end.
#
# usage: gb-quick.sh [--display | --stage [--rec]] [--out DIR] [--play SECONDS]
#   default    headless: a private sway (own XDG_RUNTIME_DIR, never the user's display), sound to the null sink reefnull
#   --display  on this desktop (KWin/X11 session of the user), default speakers: the live demo
#   --stage    the 1920x1080 stage (scripts/stage.sh, STAGE_DIR, default /tmp/stage-gbq); --rec records it with sound
#              (wf-recorder video + parec of reefnull.monitor, muxed: OUT/gb-quick.mp4)
#   --play S   seconds of play back before the end (default: the whole recording, about 30 s)
# A crash before the first note starts it again (GBQ_RETRIES, default 3).
# Prints the time of every step from launch; exit status 0 = all steps done and no crash, 3 = crashed, 4 = a step timed out.
HERE=$(cd "$(dirname "$0")" && pwd)
APP=${GB_APP:-$HOME/Applications/GarageBand.app/Contents/MacOS/GarageBand}
PREFIX=${GBQ_PREFIX:-$HOME/.local/share/reef-gbq/prefix}
REEF=${REEF:-$PREFIX/bin/reef}
OUT=${TMPDIR:-/tmp}/gb-quick.$(date +%H%M%S)
MODE=headless REC=0 PLAY= EARLY=1
while [ $# -gt 0 ]; do
  case $1 in
    --display) MODE=display ;;
    --stage) MODE=stage ;;
    --rec) REC=1 ;;
    --out) OUT=$2; shift ;;
    --play) PLAY=$2; shift ;;
    --app) APP=$2; shift ;;
    *) sed -n '2,16p' "$0"; exit 2 ;;
  esac
  shift
done
mkdir -p "$OUT"
LOG=$OUT/garageband.log
T0=$(date +%s.%N)
el() { echo "$(date +%s.%N) $T0" | awk '{printf "%5.1f", $1 - $2}'; }
say() { echo "[$(date +%H:%M:%S) +$(el)s] $*" | tee -a "$OUT/steps.txt"; }
[ -x "$APP" ] || { echo "GarageBand not found: $APP (set GB_APP)"; exit 1; }
[ -x "$REEF" ] || { echo "reef not found: $REEF (set REEF)"; exit 1; }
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

SWAY= PAR= WFR=
if [ $MODE != display ]; then
  pactl list short sinks | grep -q reefnull || pactl load-module module-null-sink sink_name=reefnull >/dev/null
  # a private runtime dir hides the session's sound server socket: name it
  export PULSE_SINK=reefnull PULSE_SERVER=${PULSE_SERVER:-unix:${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/pulse/native}
fi
if [ $MODE = headless ]; then
  RUN=$OUT/xdg; mkdir -p "$RUN"; chmod 700 "$RUN"
  printf 'output HEADLESS-1 resolution 1600x1000\ndefault_border none\n' > "$OUT/sway.cfg"
  (unset DISPLAY WAYLAND_DISPLAY; XDG_RUNTIME_DIR=$RUN WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman \
     exec sway -c "$OUT/sway.cfg" > "$OUT/sway.log" 2>&1) &
  SWAY=$!
  for i in $(seq 50); do [ -S "$RUN/wayland-1" ] && break; sleep 0.2; done
  unset DISPLAY
  export XDG_RUNTIME_DIR=$RUN WAYLAND_DISPLAY=wayland-1
elif [ $MODE = stage ]; then
  export STAGE_DIR=${STAGE_DIR:-/tmp/stage-gbq}
  sh "$HERE/stage.sh" start >/dev/null
  eval "export $(sh "$HERE/stage.sh" env)"; unset DISPLAY
  if [ $REC = 1 ]; then
    # video from wf-recorder; the sound from the null sink with parec (wf-recorder -a gave noise), muxed at the end
    wf-recorder -y -f "$OUT/video.mp4" -c libx264 -p crf=18 -p preset=veryfast -r 30 > "$OUT/rec.log" 2>&1 &
    WFR=$!
  fi
fi
if [ $MODE != display ]; then   # the null sink's sound, for the level check (and the clip)
  parec -d reefnull.monitor --format=s16le --rate=48000 --channels=2 --raw > "$OUT/audio.raw" 2>/dev/null &
  PAR=$!
fi
T0=$(date +%s.%N)

FIFO=$OUT/keys.fifo
rm -f "$FIFO"; mkfifo "$FIFO"
# setsid: GarageBand and its helpers get a process group of their own, killed as a whole at the end
REEF_IGNORE_UNRECOGNIZED=1 REEF_KEYS_FIFO="$FIFO" REEF_PRESS="0:Download Later" \
  setsid timeout -s KILL ${GB_TIMEOUT:-170} "$REEF" --stub-missing "$APP" > "$LOG" 2>&1 &
GB=$!
exec 3<>"$FIFO"   # read-write: does not wait for the reader (GarageBand may crash before it opens the pipe)
say "GarageBand started ($REEF, log $LOG)"
send() { echo "$1" >&3; }
crashed() {
  grep -q "^reef: crashed" "$LOG" && return 0
  kill -0 $GB 2>/dev/null && return 1
  wait $GB; say "GarageBand ended by itself, exit status $? (137 = SIGKILL)"; return 0
}
finish() {
  kill -9 -$GB 2>/dev/null; wait $GB 2>/dev/null
  [ -n "$WFR" ] && { kill -INT $WFR 2>/dev/null; wait $WFR 2>/dev/null; }
  [ -n "$PAR" ] && kill $PAR 2>/dev/null
  [ -n "$PAR" ] && python3 - "$OUT/audio.raw" <<'PY' | tee -a "$OUT/steps.txt"
import sys
try:
    import numpy as np
except ImportError:
    sys.exit()
a = np.frombuffer(open(sys.argv[1], 'rb').read(), dtype=np.int16).reshape(-1, 2)[:, 0].astype(float)
loud = [s for s in range(len(a) // 48000) if np.sqrt((a[s * 48000:(s + 1) * 48000] ** 2).mean()) > 800]
print('sound: %d loud seconds on reefnull%s' % (len(loud), (' (first at %d s)' % loud[0]) if loud else ''))
PY
  [ -n "$SWAY" ] && kill $SWAY 2>/dev/null
  if [ $REC = 1 ] && [ -s "$OUT/video.mp4" ]; then
    ffmpeg -loglevel error -y -i "$OUT/video.mp4" -f s16le -ar 48000 -ac 2 -i "$OUT/audio.raw" -c:v copy -c:a aac -shortest "$OUT/gb-quick.mp4" \
      && say "clip $OUT/gb-quick.mp4"
  fi
  [ $MODE = stage ] && sh "$HERE/stage.sh" stop >/dev/null 2>&1
  # the early crash (an over-release on a dispatch worker in the first seconds, more frequent when the machine is busy):
  # start again, up to GBQ_RETRIES times, as long as no note was played yet
  if [ $1 = 3 ] && [ $EARLY = 1 ] && [ ${GBQ_TRY:-0} -lt ${GBQ_RETRIES:-3} ]; then
    say "crashed before the music: starting GarageBand again"
    A=; [ $MODE = display ] && A=--display; [ $MODE = stage ] && A=--stage; [ $REC = 1 ] && A="$A --rec"
    [ -n "$PLAY" ] && A="$A --play $PLAY"
    GBQ_TRY=$((${GBQ_TRY:-0} + 1)) exec sh "$0" $A --app "$APP" --out "$OUT-again$((${GBQ_TRY:-0} + 1))"
  fi
  exit $1
}
# waitlog PATTERN SECONDS: until the log has a line matching PATTERN
waitlog() {
  n=0
  while ! grep -q "$1" "$LOG"; do
    crashed && { say "CRASHED (waiting for $1)"; grep -A3 "^reef: crashed" "$LOG" | head -4; finish 3; }
    n=$((n + 1)); [ $n -gt $(($2 * 5)) ] && { say "TIMEOUT waiting for $1"; finish 4; }
    sleep 0.2
  done
}
# quiet SECONDS: until the log has not grown for that long (the window has finished loading)
quiet() {
  last=-1 still=0 n=0
  while [ $still -lt $(($1 * 5)) ] && [ $n -lt 150 ]; do
    crashed && { say "CRASHED (project loading)"; grep -A3 "^reef: crashed" "$LOG" | head -4; finish 3; }
    s=$(stat -c %s "$LOG"); [ "$s" = "$last" ] && still=$((still + 1)) || still=0; last=$s
    n=$((n + 1)); sleep 0.2
  done
}

# Resume Later through the pipe once Download Later was pressed: a REEF_PRESS block queued with Download Later's would
# wait behind Download Later's modal alert (the run loop runs the blocks of one batch in turn)
waitlog "^press: 'Download Later'" 60;        say "Download Later pressed"
send "press:Resume Later"
waitlog "^press: 'Resume Later'" 60;          say "Resume Later pressed"
sleep ${GBQ_CHOOSE_DELAY:-0}; send "press:Choose"
waitlog "^press: 'Choose'" 60;                say "Choose pressed (empty project)"
send "press:Create"
waitlog "^press: 'Create'" 60;                say "Create pressed (Classic Electric Piano track)"
quiet ${GBQ_QUIET:-2};                        say "project window ready"
send "k"; sleep 0.5; send "cmd+k"; sleep ${GBQ_MT_DELAY:-1.5}
KEYS=$(python3 "$HERE/sos.py" --rel 2>/dev/null)
if [ -n "$PLAY" ]; then   # shorter play back: the last Space (stop) PLAY seconds after the play Space
  last=$(echo "$KEYS" | tr ';' '\n' | grep ':Space$' | tail -1 | cut -d: -f1)
  KEYS="$KEYS;$(echo "$last $PLAY" | awk '{printf "%.3f", $1 + $2}'):Space"
fi
send "keys:$KEYS"
say "K (metronome off), cmd+K (Musical Typing), R (record): the music starts in 3 s (one bar count-in)"
waitlog "^key: f" 20;                         say "FIRST NOTE"; EARLY=0
END=$(echo "$KEYS" | tr ';' '\n' | tail -1 | cut -d: -f1)
PB=$(echo "$KEYS" | tr ';' '\n' | grep ':Space$' | sed -n 2p | cut -d: -f1)
[ -n "$PLAY" ] || END=$(echo "$END $PB" | awk '{print $2 + 31}')
say "recording; stop, back to the start and play back follow (end in $(echo "$END" | cut -d. -f1) s)"
n=0; while [ $n -lt $(echo "$END" | awk '{printf "%d", ($1 + 1) * 5}') ]; do
  crashed && { say "CRASHED (music)"; grep -A3 "^reef: crashed" "$LOG" | head -4; finish 3; }
  n=$((n + 1)); sleep 0.2
done
[ -n "$PLAY" ] || { send "Space"; sleep 0.5; }
say "done: $(grep -c '^key:' "$LOG") keys typed, no crash"
finish 0
