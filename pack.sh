#!/usr/bin/env bash
# Builds the mod's Map Studio projects (studio/<project>/) and packs them into mods/bloodmoon_isle/ with
# `oymap mod pack --format 2`: each map with its scene, script and companions (maps/), the maps' map_stats and
# bolster_maps rows (tables/maps.yml, tables/bolster_maps.yml), an outdoor map's terrain materials and sky theme.
# mod.yml and the tables written by hand are kept; the pack names what mod.yml fails to declare. Builds go to output/
# (git-ignored). Written by `oymap mod new`; devdocs/modding/README.md in the OpenYAMM repository explains it.
#
#   bash pack.sh
#
# OPENYAMM=<core checkout> says where the core is (default: ../openyamm, from this folder when relative). Needs Map Studio
# built there (openyamm-studio/build.sh), python3 with PyYAML, NumPy and Pillow (and SciPy for an outdoor project) and,
# once the mod has models or portraits to cook, the core's texture cooker (cmake --build build --target
# openyamm_model_texture_cook).
set -euo pipefail

# The projects under studio/, in build order: a project whose arrivals name another project's entrance comes after it.
projects=(isle house)

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
core="${OPENYAMM:-../openyamm}"
[[ "$core" == /* ]] || core="$here/$core"
core="$(cd "$core" && pwd)"
id=bloodmoon_isle
oy="$core/openyamm-studio/build/oymap"
assets="$core/assets_dev"
mod="$here/mods/$id"
out="$here/output"
builds="$out/builds"
mount="$out/mount"

if [[ ! -x "$oy" ]]; then
    echo "pack.sh: $oy is missing: build Map Studio first ($core/openyamm-studio/build.sh)" >&2
    exit 1
fi

# The mod's art cooked for desktop and Android (tools/cook_mod.py, TEXTURES_AND_PROPS.md "Cooking"): the textures of
# the models tools/install_model.py --mod installed and its portrait face sets. What is cooked already is skipped.
python3 "$core/tools/cook_mod.py" "$mod"

if (( ${#projects[@]} == 0 )); then
    echo "pack.sh: no projects listed (projects=(...) at the top of pack.sh): nothing to pack"
    exit 0
fi

mkdir -p "$builds" "$mount"

# The mod's own records (its monsters, NPCs, items, placed monster names) composed into the mount's tables, where the
# builds look names up.
"$oy" mod stage "$mod" --assets "$assets" --mount "$mount" > /dev/null

# Each project is validated, built into output/builds/<project id>/ and installed into the mount, where the next
# project finds its entrances; an outdoor project's terrain materials are made from its build.
dirs=()
for project in "${projects[@]}"; do
    dir="$here/studio/$project"
    pid="$(sed -n 's/^id:[[:space:]]*//p' "$dir/project.yml" | head -n 1 | tr -d "\"' ")"
    "$oy" validate "$dir" --assets "$assets" --mount "$mount"
    "$oy" build "$dir" --assets "$assets" --mount "$mount" --out "$builds/$pid"
    "$oy" install "$dir" --build "$builds/$pid" --mount "$mount" --assets "$assets"
    if grep -q '^kind:[[:space:]]*outdoor' "$dir/project.yml"; then
        python3 "$core/openyamm-studio/calibration/outdoor_materials.py" "$dir" --mount "$mount" \
            --build "$builds/$pid" --preview "$out/${pid}_materials.png"
    fi
    dirs+=("$dir")
done

"$oy" mod pack "${dirs[@]}" --format 2 --id "$id" --assets "$assets" --builds "$builds" --mount "$mount" \
    --out "$here/mods"

# A map's bake is made with Blender, never here: bake.sh makes it (MAPS.md "Lighting") and keeps it as a source in
# studio/<project>/bake/ (<map>.lighting, .bake.json and an outdoor map's .lamps and .landshade).
# tools/lighting/mod_bakes.py checks each against the hashes of everything it was baked from (the packed map and scene,
# the recipe, the lamps, the game's textures, sprites and models): a fresh bake goes into maps/, a stale one comes out
# (its map plays unbaked). A map is checked whenever its bake source or the mod's copy exists, so that deleting the
# source also takes the copy out of the mod rather than shipping lighting of an older map.
stale=()
for project in "${projects[@]}"; do
    stem="$(sed -n 's/^id:[[:space:]]*//p' "$here/studio/$project/project.yml" | head -n 1 | tr -d "\"' " \
        | tr '[:upper:]' '[:lower:]')"
    lighting="$here/studio/$project/bake/$stem.lighting"
    if [[ -e "$lighting" || -e "$mod/maps/$stem.lighting" ]]; then
        if ! python3 "$core/tools/lighting/mod_bakes.py" --mod "$mod" --assets "$assets" "$lighting"; then
            stale+=("$project")
        fi
    fi
done

echo "packed into $mod; check it: $oy mod check $mod --assets $assets --mods $here/mods"
if (( ${#stale[@]} > 0 )); then
    echo "pack.sh: a lighting bake is stale or missing; its map plays unbaked until it is baked again. Bake it" \
        "(Blender with Cycles and the game built: MAPS.md \"Lighting\"), then run pack.sh again:" >&2
    printf '  bash bake.sh %s\n' "${stale[@]}" >&2
    exit 1
fi
