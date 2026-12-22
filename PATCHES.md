# Changes from upstream

This is the Asciiverse packaging of Dalton Luce's astroterm
(github.com/da-luce/astroterm, the `upstream` remote), a planetarium for
the terminal: the stars, planets, constellations and the Moon over any
city, as they stand right now or wound forward a thousand times faster.
Its history is kept whole, up to upstream's v1.2.0 (`5c57195`,
2026-03-31); everything after it is ours, on branch `asciiverse`. MIT
License (`LICENSE`), like the original. Credits for the sky's data and
the libraries built in are in `NOTICE`.

## In the program

- **Ctrl+C, SIGTERM and SIGHUP quit the way q and Esc do**: the render
  loop ends, curses puts the terminal back and the tables are freed.
  Before, Ctrl+C and SIGTERM were left to curses' own handlers (terminal
  restored, exit status 1) and SIGHUP killed it with the terminal left
  without echo. A Ctrl+C that reaches the program as a key (code 3)
  quits too. On Windows a console control handler does the same for
  Ctrl+C, Ctrl+Break and closing the window (compiled in the release
  build, not run here).
- **The azimuthal grid no longer leaks**: `render_azimuthal_grid()`
  allocated its angle list every frame and never freed it (`-g`, a few
  bytes a frame, for as long as it ran). The magnitude index is freed at
  exit too, so a sanitizer run ends clean.

## The build

- `asciiverse/build.sh` compiles astroterm with one compiler call for
  every target, the MinGW cross build for Windows included, in place of
  Meson (whose Windows path runs `cmd` and Python on the build machine).
  It embeds the data files as C arrays the way upstream's
  `scripts/embed.sh` does, with `od` instead of `xxd`.
- **The star catalog is in the tree**: `data/bsc5`, the binary Yale
  Bright Star Catalog upstream downloads in CI, from
  http://tdc-www.harvard.edu/catalogs/BSC5 (291,548 bytes, sha256
  `e471d02eaf4eecb61c12f879a1cb6432ba9d7b68a9a8c5654a1eb42a0c8cc340`, the
  hash upstream's `data/meson.build` pins; the Internet Archive copy
  upstream fetches is the same file). `build.sh` refuses to build if the
  hash differs. `.gitignore` still lists it, so it was added with
  `git add -f`.
- **argtable3 3.3.1 is in the tree** (`asciiverse/third_party/argtable3`,
  the release's amalgamation, `argtable-v3.3.1-amalgamation.tar.gz`,
  sha256 `00eb041bedd84a7e1912e5f8a95d8408350874dca7b46d6ed110bfac44342663`,
  BSD licences in its `LICENSE` and in `NOTICE`), so no system argtable
  is needed anywhere. Upstream's code takes argtable2 or 3.
- Windows builds compile upstream's NetBSD `src/strptime.c`, as its Meson
  file does when the C library has no `strptime()`.
- `.github/workflows/ci.yml` (upstream's tests, coverage and draft
  releases) is removed; `.github/workflows/release.yml` builds static
  musl Linux (x86-64, ARM64), macOS (Apple silicon on macos-15, Intel on
  macos-15-intel) and Windows (x86-64, MinGW and wide PDCurses 3.9) on
  `*-av.*` tags and publishes the release.
- `NOTICE`, `PATCHES.md`, `CLAUDE.md` and `asciiverse/` (build, package
  and preview scripts, the cast encoder and the preview) are ours.

## Checked

- Upstream's 54 unit tests (`test/*_test.c` with Unity) pass against the
  arrays `build.sh` embeds.
- The static musl build (Alpine 3.22) in tmux at 100x30 with
  `-cCub -i Singapore -s 1000`: the sky draws in colour and turns; q, Esc,
  Ctrl+C, SIGTERM and SIGHUP all exit with status 0 and the terminal back
  in canonical mode with echo; resizes to 160x50, 40x12, 1x1, 2x1, 1x5,
  10x3, 200x60 and back are followed without a crash.
- An ASan and UBSan build run with the grid, metadata, braille, three
  locations and speeds up to 100,000, resized down to 3x2 and back, ends
  with no reports.
- The Windows build cross-compiles with MinGW against PDCurses 3.9.

## Windows ARM64

- v1.2.0-av.2 adds a native Windows ARM64 build (aarch64-pc-windows-gnu),
  cross-built like the x64 one, with llvm-mingw 20261202 (pinned by
  sha256) in place of apt's MinGW-w64; no source change.
- macOS archives in v1.2.0-av.2 are carried over unchanged from v1.2.0-av.1 (Mac
  runners oversubscribed; no Mac-side change).
