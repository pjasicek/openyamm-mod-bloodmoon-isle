#!/usr/bin/env bash
# Bakes the lighting of one of the mod's maps with Blender and keeps the bake as a source beside its project, in
# studio/<project>/bake/ (<map>.lighting, its recipe <map>.bake.json, an outdoor map's .lamps and .landshade), where
# pack.sh checks it against the packed map and copies it into mods/bloodmoon_isle/maps/. Written by `oymap mod new`;
# docs/modding/MAPS.md "Lighting" in the OpenYAMM repository explains the bake and its profile.
#
#   bash bake.sh <project> [baker arguments]      # --samples 16 for a draft
#
# <project> is a folder under studio/ with its bake profile, lighting.json. Run pack.sh first: the bake is made of the
# build it leaves in output/builds/<project id>/, installed into a private asset root (a hard-link copy of the core's
# assets_dev named `assets`, with the core's assets_source linked beside it for the original textures), so this folder
# must be on the core's file system. Then run pack.sh again: it copies the bake into the mod.
#
# OPENYAMM=<core checkout> says where the core is (default: ../openyamm, from this folder when relative). Needs Blender with
# Cycles (`blender` on PATH, or BLENDER=<path>) and, in the core, Map Studio and the game built (build/game/openyamm:
# the baker asks it for the decoration placements and lights). HEAVY=<cap GB> runs Blender through the core's
# tools/heavy.sh (a memory guard, Linux with systemd only; 16 is our cap for a bake). Each run leaves its stage in
# output/bake-<project>.XXXXXX/ (the bake's reports and passes are in its bake/ folder): delete it when done.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
core="${OPENYAMM:-../openyamm}"
[[ "$core" == /* ]] || core="$here/$core"
core="$(cd "$core" && pwd)"
oy="$core/openyamm-studio/build/oymap"
out="$here/output"
blender="${BLENDER:-blender}"

project="${1:-}"
if [[ -z "$project" ]]; then
    echo "usage: bash bake.sh <project> [baker arguments]   (<project>: a folder under studio/)" >&2
    exit 2
fi
shift
studio="$here/studio/$project"
if [[ ! -f "$studio/project.yml" ]]; then
    echo "bake.sh: studio/$project/project.yml is missing: name a Map Studio project under studio/" >&2
    exit 2
fi

# The project's card: its id is the map's stem, its kind the map's type and baker.
card() {
    sed -n "s/^$1:[[:space:]]*//p" "$studio/project.yml" | head -n 1 | tr -d "\"' "
}
stem="$(card id)"
world="$(card world)"
if [[ "$(card kind)" == outdoor ]]; then
    ext=odm
    baker=bake_outdoor.py
else
    ext=blv
    baker=bake_indoor.py
fi
build="$out/builds/$stem"

if [[ ! -f "$studio/lighting.json" ]]; then
    echo "bake.sh: studio/$project/lighting.json is missing: write the map's bake profile (MAPS.md \"Lighting\")" >&2
    exit 1
fi
if [[ ! -f "$build/$stem.$ext" ]]; then
    echo "bake.sh: $build/$stem.$ext is missing: run pack.sh first" >&2
    exit 1
fi
if [[ ! -x "$oy" ]]; then
    echo "bake.sh: $oy is missing: build Map Studio first ($core/openyamm-studio/build.sh)" >&2
    exit 1
fi
if [[ ! -x "$core/build/game/openyamm" ]]; then
    echo "bake.sh: $core/build/game/openyamm is missing: build the game first" >&2
    exit 1
fi

heavy=()
if [[ -n "${HEAVY:-}" ]]; then
    heavy=("$core/tools/heavy.sh" "$HEAVY")
fi

# The private asset root. `cp -al` shares every file with the core's assets_dev by hard link: the install below writes
# new files and replaces table files by rename, never in place.
stage="$(mktemp -d "$out/bake-$project.XXXXXX")"
ln -s "$core/assets_source" "$stage/assets_source"
cp -al "$core/assets_dev" "$stage/assets"
# The game reads the desktop cook for scene export. Blender reads the x4 PNG for lighting.
faces="$here/mods/bloodmoon_isle/assets/textures_x4"
if [[ -d "$faces" ]]; then
    cp -al "$faces" "$stage/assets/engine/"
fi
"$oy" install "$studio" --build "$build" --root "$stage/assets"

${heavy[@]+"${heavy[@]}"} "$blender" --background --factory-startup --python-exit-code 1 \
    --python "$core/tools/lighting/$baker" -- --assets "$stage/assets" --profile "$studio/lighting.json" \
    --output "$stage/bake" "$@"

files=("$stem.lighting" "$stem.bake.json")
if [[ $ext == odm ]]; then
    # The decoration lights summed into pages over the bake (bake_lamps.py), read from the bake as installed.
    cp "$stage/bake/$stem.lighting" "$stage/bake/$stem.bake.json" "$stage/assets/worlds/$world/maps/"
    python3 "$core/tools/lighting/bake_lamps.py" --installed "$stage/assets/worlds/$world/maps/$stem.lighting" \
        --assets "$stage/assets" --output "$stage/bake"
    for companion in lamps landshade; do
        if [[ -f "$stage/bake/$stem.$companion" ]]; then
            files+=("$stem.$companion")
        fi
    done
fi

# Keep the bake: each file as a new file, then a rename; a companion the new bake did not make goes.
mkdir -p "$studio/bake"
for file in "${files[@]}"; do
    cp "$stage/bake/$file" "$studio/bake/.$file.new"
    mv "$studio/bake/.$file.new" "$studio/bake/$file"
done
for companion in lamps landshade; do
    if [[ -f "$studio/bake/$stem.$companion" && ! -f "$stage/bake/$stem.$companion" ]]; then
        rm "$studio/bake/$stem.$companion"
    fi
done

echo "baked: ${files[*]} in $studio/bake/"
echo "stage (reports in its bake/ folder; delete it when done): $stage"
echo "now run pack.sh: it copies the bake into the mod's maps/"
