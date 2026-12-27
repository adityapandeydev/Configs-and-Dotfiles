#!/bin/bash

WALL_DIR="$HOME/Pictures/Wallpapers"
CACHE_FILE="$HOME/.cache/wallpaper-index"

mapfile -t WALLPAPERS < <(ls -1 "$WALL_DIR" | sort)

COUNT=${#WALLPAPERS[@]}

sleep 2

STEP=0

while true; do
    # Read the index each time so next/prev shortcuts are not undone
    INDEX=$(cat "$CACHE_FILE" 2>/dev/null)
    INDEX=$(( (${INDEX:-0} + STEP) % COUNT ))
    STEP=1

    awww img "$WALL_DIR/${WALLPAPERS[$INDEX]}"

    echo "$INDEX" > "$CACHE_FILE"

    sleep 300
done