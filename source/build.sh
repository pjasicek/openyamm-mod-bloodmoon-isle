#!/usr/bin/env bash
# Rebuilds the example's own art from the game's shipped art and cooks it into the mod (README.md beside this file):
#   1. make_ghoul.py   the Blood Moon Ghoul model (the MM7 Ghoul with three crimson tiers)
#   2. make_blade.py   the Moonsilver Blade's icon (written straight into the mod) and ground model
#   3. make_altar.py   the Blood Moon altar decoration model
#   4. make_sound.sh   the Ghoul's howl (written straight into the mod)
# then tools/install_model.py --mod cooks the three models into mods/bloodmoon_isle/assets/models/ and
# tools/item_model_shapes.py --mod writes the blade's ground bounds into world_items/items.yml.
#
#   bash examples/mods/bloodmoon_isle/source/build.sh
#
# Needs the game's model texture cooker built (build/game/openyamm_model_texture_cook in the core), python3 with
# NumPy, SciPy and Pillow, and ffmpeg. Environment: OPENYAMM=<core> (found by itself inside the core or beside a mod
# repository), ART_OUT=<dir> for the uncooked models (default <core>/output/bloodmoon_isle/art).
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1

source_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mod="$(cd "$source_dir/../mods/bloodmoon_isle" && pwd)"
core="$(python3 -c "import sys; sys.path.insert(0, '$source_dir'); import glb; print(glb.core_root())")"
out="${ART_OUT:-$core/output/bloodmoon_isle/art}"
mkdir -p "$out"

python3 "$source_dir/make_ghoul.py" "$out/bloodmoon_ghoul.glb" --preview "$out/preview"
python3 "$source_dir/make_blade.py" "$out/bloodmoon_isle_moonsilver.glb" --preview "$out/preview/blade_icon.png"
python3 "$source_dir/make_altar.py" "$out/bloodmoon_isle_moon_altar.glb" --preview "$out/preview/altar_column.png"
OPENYAMM="$core" bash "$source_dir/make_sound.sh"

python3 "$core/tools/install_model.py" --mod "$mod" "$out/bloodmoon_ghoul.glb" --world mm7
python3 "$core/tools/install_model.py" --mod "$mod" "$out/bloodmoon_isle_moonsilver.glb" --world-items
python3 "$core/tools/install_model.py" --mod "$mod" "$out/bloodmoon_isle_moon_altar.glb" --decoration
python3 "$core/tools/item_model_shapes.py" --mod "$mod" --assets "$core/assets_dev"
echo "art cooked into $mod/assets"
