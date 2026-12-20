# Bloodmoon Isle: an OpenYAMM content mod

The OpenYAMM core checkout is `../openyamm` (relative paths from this folder; set `OPENYAMM` if it is elsewhere, or
clone https://github.com/pjasicek/openyamm there). Before any work read `../openyamm/devdocs/modding/README.md`, the modding
root, and follow it.

- `mods/bloodmoon_isle/`: the mod players install (`mod.yml`, `listing.yml`, `maps/`, `tables/`, `assets/`).
- `studio/<project>/`: Map Studio projects, built into the mod by `bash pack.sh`; `bash bake.sh <project>` bakes a
  map's lighting into `studio/<project>/bake/`, from where `pack.sh` takes it; `source/`: art sources.
- `tests/bloodmoon_isle.yml`: the mod's scenario. `output/` and `dist/` are build output: never commit them.
