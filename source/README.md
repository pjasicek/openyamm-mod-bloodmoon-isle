# The example's own art

Each piece is a script that reads the game's shipped art and writes the mod's version of it, so the art rebuilds from
here. Every route below is a recolour of existing art; nothing is modelled. The one generated piece, Ysolde's
portrait frames, has its own route in `examples/mods/bloodmoon_isle/source/portraits/` of the OpenYAMM repository
(README.md there: Codex image generation over the game's `7pc07` frames; it runs inside that repository and is not
copied to the demo repository). Copy a script to reuse or tweak
shipped art the same way ([MONSTERS.md](../../../../devdocs/modding/MONSTERS.md) and
[TEXTURES_AND_PROPS.md](../../../../devdocs/modding/TEXTURES_AND_PROPS.md) describe the routes).

```
bash examples/mods/bloodmoon_isle/source/build.sh
```

`build.sh` runs the four makers, cooks the three models into `mods/bloodmoon_isle/assets/models/` with
`tools/install_model.py --mod` and writes the blade's ground bounds with `tools/item_model_shapes.py --mod`. It needs
python3 with NumPy, SciPy and Pillow, ffmpeg, and the core's model texture cooker built. With the sources unchanged
it writes the same files again.

| Script | Starts from | Makes | Used by |
|---|---|---|---|
| `make_ghoul.py` | `assets_source/worlds/mm7/models/mm7_m470.glb`, the MM7 Ghoul | `bloodmoon_ghoul.glb`, the same model and clips with three crimson tiers (`bloodmoon_a`, `bloodmoon_b`, `bloodmoon_c`) | `models/actors.yml`, monsters 20401-20403 |
| `make_blade.py` | `engine/icons_x2/item001.png` and `engine/world_items/models/item_item001.glb`, the Iron Longsword | `assets/icons_x2/bloodmoon_isle_moonsilver.png` and `bloodmoon_isle_moonsilver.glb`: pale silver-blue blade and fittings, crimson grip, a crimson gem in the pommel | item 14001 (`picture`), `world_items/items.yml` |
| `make_altar.py` | `assets_source/engine/models/mm7_deco_dec64.glb`, an MM7 magic pedestal (a pearl orb on a golden column) | `bloodmoon_isle_moon_altar.glb`: blackened iron column, blood-red glowing orb | decoration 5001, `models/decorations.yml`, `models/indoor_decorations.yml` |
| `make_sound.sh` | `assets_dev/engine/audio/goulaware.wav`, the ghoul's cry | `assets/audio/bloodmoon_isle_ghoul_howl.wav`: a fifth lower, with an echo tail | sound 38001, the Ghouls' `aware_sound` (played while they idle) |

`glb.py` holds the shared helpers: reading and writing a GLB's images, the colour conversions and `tone_colors`.

## The Ghoul's tiers

The game colours a model's tiers in its shader: one shared base texture, a region mask (up to three regions in the
R, G and B channels) and, per tier and region, a ramp of 16 colours indexed by the texel's brightness. `make_ghoul.py`
keeps the shipped Ghoul's base textures, builds the mask from them (R: hair and eyes, G: skin, B: the leather
overalls), measures each region's brightness range on the LOD0 atlas and writes a ramp per tier and region into each
material's `extras` (`openyamm_region_mask`, `openyamm_region_ramps`), then renames the variants. Change a tier's
look by editing `TIERS` at the top of the script: a dark and a light colour and a brightness gain per region.

- A, the Blood Moon Ghast: red hair, pale skin, crimson leather.
- B, the Blood Moon Ghoul: near-black hair, grey-violet skin, dark wine leather.
- C, the Blood Moon Revenant: bright red hair, flushed skin, bright crimson leather.

## The blade's icon

The icon is the Iron Longsword's, recoloured by parts found from its outline: the blade (smoothed along its length to
read as polished), the guard and pommel, and the grip between them; a small gem is painted into the pommel's hollow.
It keeps the longsword's size, so `equip_x` and `equip_y` in `tables/items.yml` stay the same.
