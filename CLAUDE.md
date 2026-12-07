# astroterm (Asciiverse packaging)

Dalton Luce's terminal planetarium (C, ncurses, MIT, 2023 on), packaged
for the Asciiverse catalog as a demo (kind `art`, id `astroterm`). Not our
code: keep changes small, list every one in PATCHES.md, and offer fixes
upstream.

- Remotes: `upstream` is github.com/da-luce/astroterm (branch `main`,
  releases `v1.x`); `origin` is github.com/theasciiverse/astroterm.
- Branch `asciiverse` = upstream v1.2.0 plus our commits.
- Release: tag `v<upstream version>-av.<n>` (first `v1.2.0-av.1`), push
  only that tag; the workflow runs on `*-av.*` tags.
- av starts it as `astroterm -cCub -i Singapore -s 1000`.
- Build: `asciiverse/build.sh` (no Meson, no network; `data/bsc5` is
  committed and sha256 checked). Static, in a copy of the tree:
  `docker run --rm --memory 4g -v "$PWD":/src -w /src alpine:3.22 sh -c
  'apk add build-base ncurses-dev ncurses-static && LIBS=-lncursesw
  LDFLAGS="-static -s" asciiverse/build.sh'`.
- Preview: `asciiverse/record-preview.sh out/astroterm
  asciiverse/astroterm.cast` (asciinema 3, uv for pyte; 25 s at 20 fps).
- Run tests and recordings under `systemd-run --user --scope -p
  MemoryMax=4G`.
