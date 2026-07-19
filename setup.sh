#!/bin/bash
#
# setup.sh — Build "Command & Conquer: Tiberian Dawn" natively for Apple Silicon.
#
# This reproduces the playable Tiberian Dawn.app:
#   1. clones Vanilla Conquer (GPL, EA's released C&C source) at a pinned commit
#   2. applies the macOS fixes from patches/vanilla-conquer-macos-fixes.patch
#   3. builds a native arm64 release binary
#   4. assembles the game data into the app bundle (you must supply the assets —
#      they are EA freeware but NOT redistributable, so they are not in this repo)
#
# Usage:
#   ./setup.sh            # clone + patch + build + create bundle skeleton
#   ./setup.sh assets     # print exactly which asset files go where
#
set -euo pipefail
cd "$(dirname "$0")"

VC_DIR=vanilla-conquer
VC_REPO=https://github.com/TheAssemblyArmada/Vanilla-Conquer.git
VC_COMMIT=ce83b59edd99cccac6cebaae054ca04962c744b7

if [ "${1:-}" = "assets" ]; then
    cat <<'EOF'
Asset layout inside "Tiberian Dawn.app/Contents/MacOS/" (case-insensitive FS required):

  Flat (searched first):
    CCLOCAL.MIX    english UI strings/fonts  (C&C Gold CD INSTALL/, or 1.06c patch)
    CONQUER.MIX    unit art/icons            (C&C Gold CD root, or 1.06c patch)
    SOUNDS.MIX     sound effects + voices    (merge: 1.06c sounds.mix + english demo voices)
    SPEECH.MIX     EVA announcer             (1.06c patch speech.mix = English)
    TRANSIT.MIX    score/side-select anims   (Covert Ops CD INSTALL/)
    UPDATEC.MIX    hi-res sidebar art        (C&C Gold data)
    UPDATE.MIX     EA 1.04 update data       (C&C Gold data)
    DESEICNH.MIX / TEMPICNH.MIX / WINTICNH.MIX   hi-res build icons per theater
    SC-000.MIX / SC-001.MIX                  Covert Ops missions (CO CD INSTALL/)
  Per-CD directories (engine switches per campaign):
    gdi/           full GDI CD: GENERAL.MIX MOVIES.MIX SCORES.MIX SOUNDS.MIX CONQUER.MIX
                   DESERT.MIX TEMPERAT.MIX WINTER.MIX AUD.MIX
    nod/           full Nod CD (same file set)
    covertops/     Covert Ops CD (same file set)

Sources (all legal/freeware):
  * C&C Gold freeware ISOs (EA, 2007) — mirrors: archive.org "GDI95.iso"/"NOD95.iso",
    files.cncnz.com/cc1_tiberian_dawn/full_game/ (note: that mirror is the German release)
  * Nyerguds' C&C95 v1.06c patch (English data) — files.cncnz.com, extract with: innoextract
  * English DOS demo (English unit voices) — files.cncnz.com/cc1_tiberian_dawn/demo_dos/
EOF
    exit 0
fi

# 1. clone
if [ ! -d "$VC_DIR" ]; then
    git clone "$VC_REPO" "$VC_DIR"
fi
git -C "$VC_DIR" fetch --quiet
git -C "$VC_DIR" checkout --quiet "$VC_COMMIT"

# 2. patch
git -C "$VC_DIR" checkout -- .
git -C "$VC_DIR" apply ../patches/vanilla-conquer-macos-fixes.patch 2>/dev/null \
    || git -C "$VC_DIR" apply patches/vanilla-conquer-macos-fixes.patch

# 3. build (native arm64, SDL2 + OpenAL)
cmake -S "$VC_DIR" -B "$VC_DIR/build" \
      -DCMAKE_BUILD_TYPE=Release -DBUILD_VANILLARA=OFF
cmake --build "$VC_DIR/build" -j"$(sysctl -n hw.ncpu)" --target VanillaTD

# 4. bundle skeleton
APP="Tiberian Dawn.app"
rm -rf "$APP"
mkdir -p "$APP/Contents"
cp -R "$VC_DIR/build/vanillatd.app/"* "$APP/Contents/"
mkdir -p "$APP/Contents/MacOS/gdi" "$APP/Contents/MacOS/nod" "$APP/Contents/MacOS/covertops"

# user settings: smooth windowed 2x integer scaling, instant startup
CFG_DIR="$HOME/Library/Application Support/Vanilla-Conquer/vanillatd"
mkdir -p "$CFG_DIR"
cat > "$CFG_DIR/conquer.ini" <<'EOF'
[Intro]
PlayIntro=yes

[Video]
Windowed=yes
WindowWidth=1280
WindowHeight=800
FrameLimit=120
Scaler=nearest
Boxing=yes
InterpolationMode=2
EOF

echo
echo "Build complete: $APP"
echo "Now add the game data — run:  ./setup.sh assets"
