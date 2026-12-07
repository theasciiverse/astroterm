#!/bin/sh
# Records the catalog preview at 100x30 (hub/RECORDING.md) the way av
# starts astroterm: the sky over Singapore in colour, with constellation
# figures in braille and the brightest stars named, a thousand times faster
# than life, so the whole sky wheels round from east to west. Ended by
# SIGTERM, which astroterm answers by putting the terminal back, then
# re-encoded at a capped frame rate. Needs asciinema 3 and uv (for pyte).
#
#   asciiverse/record-preview.sh out/astroterm asciiverse/astroterm.cast [seconds] [fps]
set -eu
binary=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
out=$(pwd)/$2
seconds=${3:-25}
fps=${4:-20}
here=$(cd "$(dirname "$0")" && pwd)
home=$(mktemp -d)
trap 'rm -rf "$home"' EXIT
mkdir "$home/bin" && cp "$binary" "$home/bin/astroterm"
cd "$home"  # nothing in the recording names a local path
HOME="$home" PATH="$home/bin:$PATH" TERM=xterm-256color COLORTERM=truecolor LANG=C.UTF-8 \
asciinema rec --headless --overwrite -q \
  --window-size 100x30 --idle-time-limit 2 \
  --capture-env "TERM,COLORTERM,LANG" --title "astroterm" \
  --command "timeout --foreground -s TERM $seconds astroterm -cCub -i Singapore -s 1000" \
  "$home/raw.cast"
ls -l "$home/raw.cast" >&2
uv run -q --with pyte python -I "$here/cast-cap-fps.py" "$home/raw.cast" "$out" "$fps"
