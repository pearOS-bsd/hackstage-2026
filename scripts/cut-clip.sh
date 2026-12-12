#!/bin/sh
# Makes a short clip from a long stage recording: the slow start sped up, then the interesting part at normal speed.
# usage: cut-clip.sh IN.mp4 OUT.mp4 FAST_UNTIL_SECONDS [SPEED=8] [END_SECONDS]
IN=$1 OUT=$2 T=$3 SPEED=${4:-8} END=${5:-}
DELAY=$(( T * 1000 / SPEED ))
D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$IN" | cut -d. -f1)
[ -n "$END" ] && D=$END
ffmpeg -loglevel error -y -i "$IN" -filter_complex \
 "[0:v]trim=0:$T,setpts=(PTS-STARTPTS)/$SPEED[v0];[0:v]trim=$T:$D,setpts=PTS-STARTPTS[v1];[0:a]atrim=$T:$D,asetpts=PTS-STARTPTS,adelay=${DELAY}|${DELAY}[a1];[v0][v1]concat=n=2:v=1:a=0[v]" \
 -map "[v]" -map "[a1]" -c:v libx264 -crf 22 -preset veryfast -c:a aac "$OUT"
