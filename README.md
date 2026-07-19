# Command & Conquer: Tiberian Dawn — native Apple Silicon build

A faithful clone of the original **Command & Conquer (1995)** running natively on
Apple Silicon Macs: original engine, original assets, original sound, original gameplay.

It is built from [**Vanilla Conquer**](https://github.com/TheAssemblyArmada/Vanilla-Conquer),
the cross-platform port of the official C&C source code that Electronic Arts released
under the GPL for the C&C Remastered Collection. The game data (videos, music, speech,
missions, art) comes from the original **C&C Gold CDs**, which EA released as **freeware**
in 2007 — so this is a 100% legitimate package.

Because it is the actual Westwood engine (not a reimagining), gameplay, balance, pathing,
UI, FMV briefings, Frank Klepacki's soundtrack and unit voices are exactly the original.

**No emulator, no Rosetta:** the executable is a Mach-O `arm64` binary compiled from the
original C source — it runs directly on the Apple Silicon CPU.

### Asset provenance (English)

The text/speech/mission data is **English**, assembled from:

- **Nyerguds' C&C95 v1.06c patch** (`patch106c/`, InnoSetup, extracted with `innoextract`):
  English `cclocal.mix` (UI strings/fonts), `conquer.mix`, `speech.mix` (English EVA),
  and the merged English `general.mix` containing both campaigns' missions.
- **English DOS demo** `SOUNDS.MIX` for English unit voices, merged with the 1.06c
  sound effects into `patch106c/SOUNDS_EN.MIX` via `vanillamix`.
- **C&C Gold freeware CDs** (CNCNZ mirror) for the big data: `MOVIES.MIX` (FMV
  cutscenes), `SCORES.MIX` (music), theaters, Covert Ops discs. These ISOs happen to
  be the *German* release — only the FMV audio is German-dubbed until English ISOs
  turn up (archive.org was down at build time); everything else is English.

Two small engine patches are applied on top of Vanilla Conquer
(`patches/vanilla-conquer-macos-fixes.patch`):

1. `tiberiandawn/conquer.cpp` (`Change_Local_Dir`): the boot-time CD selection now
   prefers the **GDI disc** instead of the Covert Ops disc, so the side-selection
   screen and menus always have their animations available. Per-mission CD
   switching (Nod/Covert Ops) is untouched.
2. `common/vqapalette.cpp` (`VQA_SetPalette`): when no precomputed `.VQP`
   interpolation palettes exist (they only ship with the Remastered data), build
   the palette-blend table from the current VQA palette at runtime — exactly what
   the original game did. Without this, all 320×200 videos/menus render black
   (modes 1/2) or striped (mode 0) with original-CD data.

## Play

Double-click **`Tiberian Dawn.app`** in this folder, or run:

```bash
open "Tiberian Dawn.app"
```

Included content:

- **GDI campaign** (15 missions) and **Nod campaign** (15 missions) — pick your side after the intro.
- **The Covert Operations** expansion missions (main menu → *New Missions*).
- All original FMV cutscenes, the full soundtrack incl. the Covert Ops tracks,
  all unit speech, and multiplayer/network support (LAN, UDP).

## Performance on Apple Silicon

- Native `arm64` binary — no Rosetta, no emulation.
- SDL2 → **Metal** renderer, vsync-paced, frame-limited (120 fps cap), so it runs
  cool and smooth instead of burning a core like the 1995 original did.
- Starts **windowed at 1280×800** (perfect 2× integer scaling of the original 640×400,
  nearest-neighbour = crisp original pixels).
- Press **⌥ Option + Return** to toggle fullscreen.
  Note: on current macOS the fullscreen switch can take a long moment
  (slow Space/display transition in SDL) — windowed mode starts instantly and is recommended.

## Configuration & savegames

Settings, savegames and `rules.ini` live in:

```
~/Library/Application Support/Vanilla-Conquer/vanillatd/
```

`conquer.ini` there controls video/audio, e.g.:

```ini
[Video]
Windowed=yes
WindowWidth=1280
WindowHeight=800
FrameLimit=120
Scaler=nearest
```

Set `Windowed=no` for fullscreen-by-default, `WindowWidth/Height` for other window
sizes, or `Scaler=linear` for smoothed scaling.

## Rebuilding from source

Everything is reproducible:

```bash
brew install cmake sdl2
./setup.sh          # clones Vanilla Conquer (pinned commit), applies patches/, builds
./setup.sh assets   # prints the exact asset layout + where each file comes from
```

Game data goes into `Tiberian Dawn.app/Contents/MacOS/` (`gdi/`, `nod/`,
`covertops/` per-CD folders plus shared `.MIX` files — the layout Vanilla Conquer
expects). **Assets are not in this repo**: they are EA-copyrighted freeware and
must not be redistributed via git; `./setup.sh assets` tells you how to assemble
them from the freeware CDs / patch packages yourself.

## Repository contents

```
setup.sh                                  one-shot build + asset-layout instructions
patches/vanilla-conquer-macos-fixes.patch the two engine fixes (see above)
README.md
```

Not committed (see `.gitignore`): `vanilla-conquer/` clone, `Tiberian Dawn.app`,
all `*.MIX` game data, patch/demo packages.

## Legal

- Engine: GPLv3 — © Electronic Arts / Petroglyph, port by The Assembly Armada.
- Game data: Command & Conquer Gold was released as freeware by Electronic Arts in 2007.
  Assets remain © Electronic Arts — free to download and play, **not** cleared for
  redistribution, which is why this repo contains only the build recipe.
