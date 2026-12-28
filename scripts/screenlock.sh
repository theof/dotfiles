#!/bin/sh
# Without the image, a plain lock screen
img="$HOME/Pictures/Wallpapers/palenight.png"
if [ -f "$img" ]; then i3lock -i "$img" & else i3lock & fi
disown
sleep 1
exec xset dpms force off
