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
# built there (openyamm-studio/build.sh) and, for an outdoor project, python3 with PyYAML, NumPy, SciPy and Pillow.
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

if (( ${#projects[@]} == 0 )); then
    echo "pack.sh: no projects listed (projects=(...) at the top of pack.sh): nothing to pack"
    exit 0
fi

mkdir -p "$builds" "$mount"

# The mod's own records (its monsters, the placed monster's name) into the mount's tables, where the builds look
# names up: the dungeon places the Blood Moon Ghouls.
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

# A map's bake (maps/<stem>.lighting) is made with Blender, never here (MAPS.md "Lighting"): it is kept while its map
# is byte for byte the one it was baked for, and removed once the map changes.
stale=()
for lighting in "$mod"/maps/*.lighting; do
    [[ -e "$lighting" ]] || continue
    stem="$(basename "$lighting" .lighting)"
    for built in "$builds"/*/"$stem".blv "$builds"/*/"$stem".odm; do
        if [[ -e "$built" ]] && ! cmp -s "$built" "$mod/maps/$(basename "$built")"; then
            stale+=("$lighting")
        fi
    done
done

"$oy" mod pack "${dirs[@]}" --format 2 --id "$id" --assets "$assets" --builds "$builds" --mount "$mount" \
    --out "$here/mods"

for lighting in ${stale[@]+"${stale[@]}"}; do
    rm -f "$lighting"
    echo "$(basename "$lighting"): its map changed; the stale bake is removed (bake again: MAPS.md \"Lighting\")"
done

echo "packed into $mod; check it: $oy mod check $mod --assets $assets --mods $here/mods"
