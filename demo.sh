#!/bin/sh
# One-key demo menu for HACKSTAGE. Run:  sh demo.sh      (or  sh demo.sh a  to start item a at once; a, b, c, s are instant clips)
# Everything runs on THIS desktop; each item opens the Mac app in a window over a terminal that shows fastfetch.
H=$(cd "$(dirname "$0")" && pwd)
APPS=$HOME/Applications
GB=$APPS/GarageBand.app/Contents/MacOS/GarageBand
QT=$APPS/"QuickTime Player.app"/Contents/MacOS/"QuickTime Player"
PB="$HOME/Desktop/cutefish-reef/apps-apple/Photo Booth.app"
SRC=$H/reef-src
# the fixed builds (Photo Booth effects, GarageBand audio start) are used when they are installed
[ -x "$HOME/.local/share/reef-pb2/prefix/bin/reef" ] && PB_REEF=$HOME/.local/share/reef-pb2/prefix/bin/reef || PB_REEF=$HOME/.local/share/reef-pb/prefix/bin/reef
[ -x "$HOME/.local/share/reef-gbr/prefix/bin/reef" ] && export GBQ_PREFIX=${GBQ_PREFIX:-$HOME/.local/share/reef-gbr/prefix}

# PipeWire remembers the sink per application name; the headless tests left GarageBand on the null sink "reefnull".
# An explicit PULSE_SINK beats that memory: send every demo to the real speakers.
SPEAKERS=$(pactl get-default-sink 2>/dev/null)
[ -n "$SPEAKERS" ] && [ "$SPEAKERS" != reefnull ] && export PULSE_SINK=$SPEAKERS
[ -n "$DEMO_SINK" ] && export PULSE_SINK=$DEMO_SINK     # e.g. DEMO_SINK=reefnull for a silent test
backdrop() {   # terminal with fastfetch behind the app (stays open)
  pgrep -f 'konsole.*STAGE-BACKDROP' >/dev/null && return
  konsole --fullscreen -p 'tabtitle=STAGE-BACKDROP' -e sh -c 'clear; fastfetch; exec bash' >/dev/null 2>&1 &
  sleep 2
}
clean_gb() {
  rm -rf "$HOME"/Music/GarageBand/Untitled*.band "$HOME/Library/Saved Application State/com.apple.garageband10.savedState"
  python3 "$H/scripts/clean-gb-prefs.py" >/dev/null 2>&1 || true
}
stop_all() {
  pkill -f 'Contents/MacOS/(GarageBand|Hype4|QuickTime Player|Photo Booth)' 2>/dev/null
  pkill -f 'tools/hype-demo.py' 2>/dev/null
  pkill -f 'ffmpeg.*video10' 2>/dev/null
  pkill -f 'konsole.*STAGE-BACKDROP' 2>/dev/null
  echo "stopped"
}

# Instant mode: pre-recorded clips of the real demos on this laptop (they start in about a second, with sound).
clip() {   # clip FILE [TITLE]
  [ -f "$1" ] || { echo "missing clip: $1"; return 1; }
  backdrop
  ffplay -autoexit -loglevel quiet -window_title "${2:-demo}" -x 1500 -y 844 -volume 80 "$1"
}
show() {   # all clips, one after the other
  for f in finale-song-recreation-stage.mp4 hype-animation.mp4 photobooth-demo.mp4; do
    [ -f "$H/media/$f" ] && clip "$H/media/$f" "$f"
  done
}

run() {
case "$1" in
1) echo "Hype 4: builds an animation by itself, about 3.5 minutes, then the page opens in Firefox"
   backdrop; cd "$SRC" && python3 tools/hype-demo.py --out "$H/hype-demo" --open --keep ;;
2) echo "Hype 4: the ready animation in the browser (instant fallback)"
   URL=$(python3 -c 'import sys,urllib.parse as u;print("file://"+u.quote(sys.argv[1]))' "$H/hype-demo/hype-demo.html")
   firefox --new-window "$URL" >/dev/null 2>&1 & ;;
3) echo "GarageBand: new project, piano, records C D E F G A B, plays it back (about 2.5 minutes, sound on the speakers)"
   backdrop; sh "$H/scripts/gb-demo.sh" --display ;;
4) echo "QuickTime Player: plays a video with sound"
   rm -rf "$HOME"/Library/"Saved Application State"/com.apple.QuickTimePlayerX.savedState
   backdrop; REEF=${REEF_QT:-$HOME/.local/share/reef-apps/prefix/bin/reef}; [ -x "$REEF" ] || REEF=reef
   env REEF_IGNORE_UNRECOGNIZED=1 "REEF_PRESS=3:Don’t Reopen" "REEF_KEYS=15: /200" "$REEF" --stub-missing "$QT" "${QT_CLIP:-$H/demo-media/sos-recreation-stage.mp4}" ;;
5) echo "Photo Booth: the camera shows a photo; Comic Book, Thermal Camera, X-Ray one after the other, then a photo (PB_EFFECTS=\"comic thermal xray\", other names: bw sepia pencil plastic)"
   backdrop; PB_PREFIX=$(dirname "$(dirname "$PB_REEF")") PB_EFFECTS=${PB_EFFECTS:-"comic thermal xray"} sh "$SRC/tools/photobooth-demo.sh" "$PB" ;;
6) echo "Launcher: drag a .app onto the window"
   backdrop; python3 "$SRC/tools/launcher/reef-launcher.py" ;;
7) backdrop ;;
8) echo "GarageBand: the hook of a 5GANG song recreated (about 150 BPM, F minor), recorded and played back (about 3 minutes)"
   backdrop; clean_gb
   GB_KEYS="$(python3 "$H/scripts/sos.py" 2>/dev/null)" GB_TIMEOUT=175 sh "$H/scripts/gb-demo.sh" --display ;;
g) echo "GarageBand quick: each step as soon as the app is ready, the 5GANG hook from about 20 s, recorded and played back (about 90 s)"
   backdrop; clean_gb; sh "$H/scripts/gb-quick.sh" --display ;;
a) clip "$H/media/gb-short.mp4" "GarageBand on Linux" ;;
l) clip "$H/media/finale-song-recreation-stage.mp4" "GarageBand on Linux (long)" ;;
b) clip "$H/media/hype-animation.mp4" "Hype 4 on Linux" ;;
c) clip "$H/media/photobooth-demo.mp4" "Photo Booth on Linux" ;;
s) show ;;
0) stop_all ;;
*) return 1 ;;
esac
}

if [ -n "$1" ]; then run "$1"; exit; fi
while :; do
  cat <<M

  HACKSTAGE demo
  1  Hype 4: builds an animation live (3.5 min)
  2  Hype 4: ready animation in the browser (instant)
  3  GarageBand: piano, record, playback (2.5 min)
  4  QuickTime Player: video with sound
  5  Photo Booth: camera (photo), Effects, Comic Book, takes a photo
  6  Launcher: drag a .app
  7  Terminal backdrop only (fastfetch)
  8  GarageBand: a 5GANG hook recreated (3 min)
  g  GarageBand quick (live, about 90 s)
  --- instant (recorded clips, start in a second) ---
  a  GarageBand: the song, recorded live (clip)
  b  Hype 4: the animation (clip)
  c  Photo Booth: effects on a photo (clip)
  s  show: all the clips, one after another
  0  Stop everything
  q  Quit
M
  printf "  > "; read -r c
  [ "$c" = q ] && exit 0
  [ "$c" = 3 ] && clean_gb
  run "$c" || echo "pick a number"
done
