#!/bin/sh
# GarageBand demo on the "stage" (1920x1080, terminal with fastfetch behind, GarageBand windowed), recorded with sound.
# usage: gb-stage.sh OUTDIR        -> OUTDIR/gb-stage.mp4 (about 150 s), OUTDIR/shot-NN.png (full screen), garageband.log
# Do not run while another GarageBand run is active: both clean and use the same GarageBand state in the home folder.
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=${1:?usage: gb-stage.sh OUTDIR}; mkdir -p "$OUT"
APP=${GB_APP:-$HOME/Applications/GarageBand.app/Contents/MacOS/GarageBand}
REEF=${REEF:-/usr/bin/reef}
pgrep -f "^$APP" >/dev/null && { echo "GarageBand is already running"; exit 1; }
HOMEDIR=$(getent passwd "$(id -un)" | cut -d: -f6)
rm -rf "$HOMEDIR"/Music/GarageBand/Untitled*.band "$HOMEDIR/Library/Saved Application State/com.apple.garageband10.savedState"
python3 "$HERE/clean-gb-prefs.py" >/dev/null 2>&1 || true
pactl list short sinks | grep -q reefnull || pactl load-module module-null-sink sink_name=reefnull >/dev/null
export PULSE_SINK=reefnull PULSE_SERVER=${PULSE_SERVER:-unix:${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/pulse/native}
STAGE_DIR=${STAGE_DIR:-/tmp/stage-gb}; export STAGE_DIR
sh "$HERE/stage.sh" start
eval "export $(sh "$HERE/stage.sh" env)"; unset DISPLAY
# video from wf-recorder; the sound is taken from the null sink with parec (wf-recorder -a gave noise) and muxed after
parec -d reefnull.monitor --format=s16le --rate=48000 --channels=2 --raw > "$OUT/audio.raw" 2>/dev/null &
PAR=$!
wf-recorder -y -f "$OUT/video.mp4" -c libx264 -p crf=18 -p preset=veryfast -r 30 > "$OUT/rec.log" 2>&1 &
REC=$!
KEYS=${GB_KEYS:-"95:cmd+k;100:r;105:a/400;106:s/400;107:d/400;108:f/400;109:g/400;110:h/400;111:j/400;112:k/700;115:Space;117:Return;119:Space;133:Space"}
REEF_IGNORE_UNRECOGNIZED=1 REEF_PRESS="10:Download Later;15:Resume Later;30:Choose;50:Create" REEF_KEYS="$KEYS" \
  timeout -s KILL ${GB_TIMEOUT:-150} "$REEF" --stub-missing "$APP" > "$OUT/garageband.log" 2>&1 &
GB=$!
n=0; for t in ${SHOTS:-15 30 55 80 100 108 116 124}; do
  sleep $((t-n)); n=$t; sh "$HERE/stage.sh" shot "$OUT/shot-$(printf %02d $t).png"
done
wait $GB 2>/dev/null || true
kill -INT $REC 2>/dev/null; wait $REC 2>/dev/null || true
kill $PAR 2>/dev/null
ffmpeg -loglevel error -y -i "$OUT/video.mp4" -f s16le -ar 48000 -ac 2 -i "$OUT/audio.raw" -c:v copy -c:a aac -shortest "$OUT/gb-stage.mp4"
sh "$HERE/stage.sh" stop
echo "done: $OUT/gb-stage.mp4 and shot-*.png"
