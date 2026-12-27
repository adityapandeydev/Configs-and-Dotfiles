#!/usr/bin/env bash
# Small previews and main colours for the wallpaper picker, made once per picture.
# Prints: picture <tab> preview <tab> amount:#colour amount:#colour ...
folder=${1:?folder}; cache=${XDG_CACHE_HOME:-$HOME/.cache}/desktop/wallpapers
mkdir -p "$cache"
one() {
    key=$(stat -Lc '%n %Y %s' "$1" | sha1sum | cut -c1-20); small=$cache/$key.jpg; info=$cache/$key.txt
    if [ ! -s "$small" ] || [ ! -s "$info" ]; then
        magick -define jpeg:size=1600x1000 "$1[0]" -resize 900x560^ -gravity center -extent 900x560 -background black -flatten -strip -quality 86 "$small.tmp.jpg" 2>/dev/null &&
        magick "$small.tmp.jpg" -resize '64x40!' +dither -colors 12 -depth 8 -format %c histogram:info:- | sed -nE 's/^ *([0-9]+):.*(#[0-9A-Fa-f]{6}).*/\1:\2/p' | paste -sd' ' > "$info" &&
        mv "$small.tmp.jpg" "$small" || { rm -f "$small.tmp.jpg" "$info"; exit 0; }
    fi
    printf '%s\t%s\t%s\n' "$1" "$small" "$(<"$info")"
}
export -f one; export cache
find -L "$folder" -maxdepth 2 -type f -iregex '.*\.\(jpg\|jpeg\|png\|webp\)' -print0 | nice -n 10 xargs -0 -r -P 4 -I{} bash -c 'one "$1"' _ {}
