#!/usr/bin/env bash
# Picture and colours for the lock and the login screen.  look.sh <state folder> <wallpaper> <colour lines>
# The login screen cannot read the home folder, so it gets a copy in /var/lib/desktop-login (see login-screen.sh).
dir="$1/login"; mkdir -p "$dir" && cd "$dir" || exit 1
nice -n 10 magick -define jpeg:size=3840x2160 "$2[0]" -auto-orient -resize 1920x1080^ -gravity center -extent 1920x1080 -background black -flatten -strip -quality 90 new.jpg || exit 1
printf '[General]\n%s\n' "$3" > new.conf
mv new.jpg background.jpg; mv new.conf theme.conf
shared=/var/lib/desktop-login
[ -z "${DESKTOP_TEST:-}" ] && [ -w "$shared" ] || exit 0
for f in background.jpg theme.conf; do cp "$f" "$shared/$f.new" && chmod 644 "$shared/$f.new" && mv "$shared/$f.new" "$shared/$f"; done
