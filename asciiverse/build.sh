#!/bin/sh
# Builds astroterm into out/ without Meson, so one plain script serves
# every target, the Windows cross build included (see
# .github/workflows/release.yml). The compiler and curses library come from
# the environment:
#
#   asciiverse/build.sh                                          # Linux, macOS
#   LIBS=-lncursesw LDFLAGS="-static -s" asciiverse/build.sh     # Alpine, static
#   CC=x86_64-w64-mingw32-gcc CFLAGS="-O2 -I$PDC -DPDC_WIDE -DPDC_FORCE_UTF8" \
#     LIBS="$PDC/wincon/pdcurses.a" LDFLAGS="-static -s" EXE=.exe asciiverse/build.sh
#
# Everything the binary carries is in the tree, so the build needs no
# network: the Yale Bright Star Catalog (data/bsc5, checked against the
# sha256 upstream's meson.build pins), the star names, constellation
# figures and cities in data/, and argtable3 (asciiverse/third_party). The
# data files become C arrays in out/gen/, as upstream's scripts/embed.sh
# does with xxd, here with od so no xxd is needed.
set -eu
cd "$(dirname "$0")/.."
CC="${CC:-cc}"
CFLAGS="${CFLAGS:--O2}"
LDFLAGS="${LDFLAGS:-}"
LIBS="${LIBS:--lncurses}"
EXE="${EXE:-}"
VERSION=$(sed -n "s/^ *version: *'\([^']*\)'.*/\1/p" meson.build | head -n 1)

bsc5_sha256=e471d02eaf4eecb61c12f879a1cb6432ba9d7b68a9a8c5654a1eb42a0c8cc340
if command -v sha256sum >/dev/null 2>&1; then
  got=$(sha256sum data/bsc5 | cut -d' ' -f1)
else
  got=$(shasum -a 256 data/bsc5 | cut -d' ' -f1)
fi
if [ "$got" != "$bsc5_sha256" ]; then
  echo "data/bsc5: sha256 $got, expected $bsc5_sha256" >&2
  exit 1
fi

gen=out/gen
mkdir -p "$gen"
embed() {  # embed <file> <array name>
  {
    echo "unsigned char $2[] = {"
    od -An -v -tx1 "$1" | sed -e 's/ *\([0-9a-f][0-9a-f]\)/0x\1,/g'
    echo "};"
    echo "unsigned int $2_len = $(wc -c < "$1" | tr -d ' ');"
  } > "$gen/$2.h"
}
embed data/bsc5 bsc5
embed data/bsc5_constellations.txt bsc5_constellations
embed data/bsc5_names.txt bsc5_names
embed data/cities.csv cities

# Windows has no strptime(); upstream compiles its NetBSD copy there.
extra=
case "$CC" in *mingw*) extra=src/strptime.c ;; esac

$CC -std=gnu11 $CFLAGS -D_XOPEN_SOURCE -D_USE_XOPEN -D_GNU_SOURCE \
  -DHAVE_ARGTABLE3 -DPROJ_NAME='"astroterm"' -DPROJ_VERSION="\"$VERSION\"" \
  -Iinclude -Idata -I. -I"$gen" -Iasciiverse/third_party/argtable3 \
  src/main.c src/astro.c src/bit.c src/coord.c src/core.c src/core_position.c \
  src/core_render.c src/drawing.c src/parse_BSC5.c src/stopwatch.c src/term.c \
  src/city.c src/split_lines.c data/keplerian_elements.c $extra \
  asciiverse/third_party/argtable3/argtable3.c \
  $LDFLAGS $LIBS -lm -o "out/astroterm$EXE"
echo "built astroterm$EXE $VERSION"
