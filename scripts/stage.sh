#!/bin/sh
# Headless 1920x1080 "stage": pear wallpaper, a terminal in the background running fastfetch, and every other
# window floating on top (the app, windowed). Own runtime folder, never touches the real display.
# usage: stage.sh start | stop | shot OUT.png | rec OUT.mp4 [seconds] | env   ("env" prints the variables for running an app on the stage)
R=${STAGE_DIR:-/tmp/stage}
WALL=${STAGE_WALLPAPER:-$HOME/Downloads/pear-wallpaper.png}
case "$1" in
start)
  mkdir -p "$R/xdg" && chmod 700 "$R/xdg"
  cat > "$R/sway.cfg" <<C
output HEADLESS-1 resolution 1920x1080
output * bg "$WALL" fill
default_border none
default_floating_border none
for_window [app_id="^(?!foot$).*"] floating enable
for_window [app_id="^(?!foot$).*"] move position center
for_window [title="Untitled.band - Tracks.*"] resize set 1500 880, move position center
exec foot -a foot -f "monospace:size=15" sh -c 'fastfetch; exec sh'
C
  ( unset DISPLAY WAYLAND_DISPLAY; XDG_RUNTIME_DIR=$R/xdg WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 \
    WLR_RENDERER=${WLR_RENDERER:-pixman} nohup sway -c "$R/sway.cfg" > "$R/sway.log" 2>&1 & )
  sleep 3; ls "$R/xdg" | grep -q wayland- && echo "stage up: XDG_RUNTIME_DIR=$R/xdg WAYLAND_DISPLAY=$(ls $R/xdg | grep -m1 '^wayland-[0-9]*$')" ;;
env) echo "XDG_RUNTIME_DIR=$R/xdg WAYLAND_DISPLAY=$(ls $R/xdg | grep -m1 '^wayland-[0-9]*$')" ;;
shot) XDG_RUNTIME_DIR=$R/xdg WAYLAND_DISPLAY=$(ls $R/xdg | grep -m1 '^wayland-[0-9]*$') grim -t png "$2" ;;
rec) # screen plus the null sink monitor (reefnull) as sound
  export XDG_RUNTIME_DIR=$R/xdg WAYLAND_DISPLAY=$(ls $R/xdg | grep -m1 '^wayland-[0-9]*$')
  timeout "${3:-60}" wf-recorder -y -f "$2" -c libx264 -p crf=18 -p preset=veryfast -r 30 ;;
stop) pkill -f "^sway -c $R/sway.cfg"; rm -rf "$R/xdg" ;;
*) echo "usage: stage.sh start|stop|env|shot OUT.png|rec OUT.mp4 [seconds]"; exit 2 ;;
esac
