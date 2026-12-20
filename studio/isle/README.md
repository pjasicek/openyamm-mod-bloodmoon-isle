# Bloodmoon Isle: the outdoor Studio project

This folder is the Map Studio source of `bloodmoonisle.odm` (map number 9674, MM7 world), the outdoor map of the
`bloodmoon_isle` example mod. It is written for an AI agent that makes another outdoor map: copy the folder, then
change the files named below. Studio's own reference is `openyamm-studio/README.md` ("Outdoor projects (S4)" and the
outdoor sections after it); `oymap schema sketch` and `oymap schema plan` print every field.

The island lies in the middle of a 128 by 128 cell terrain, surrounded by sea. A boat lands the party at a pier on
the north shore. A road runs south over the island to a stone shrine whose door leads into The House of the Blood
Moon (`bloodmoon.blv`, project `../house`). A cult camp is in the east and a rocky ridge in the west. Monsters are
Skeleton Warriors, Clerics of the Moon and the mod's own Blood Moon Ghouls.

## Files

| File | Written by | What it holds |
| --- | --- | --- |
| `project.yml` | hand | id (= file stem), name, world, kind outdoor, terrain size, `map_stats:` row, neighbours |
| `plan.yml` | hand | spaces (zones, the sea), links (roads), entrances (arrival, exits), height band |
| `sketch.yml` | hand, plus `make_heights.py` | the map in cells: water, heights, roads, ground, scatter, things |
| `make_heights.py` | hand | writes `heights.grid.rows` in `sketch.yml` from a coast polygon and three hills |
| `atmosphere.yml` | hand | sky theme, rain, daily fog chances, fog tint, ground mist |
| `playtest.yml` | hand | headless scenario: land, walk to the door, enter the dungeon, come back, sail away |
| `tour.yml` | hand | engine-native screenshot tour (12 shots, HUD off) |
| `ids.lock.yml` | `oymap build` | event, chest, sound and map variable numbers; keep it so numbers stay stable |
| `.oymap/` | oymap | lock log and last-seen state; git-ignored |

`bash examples/mods/bloodmoon_isle/pack.sh` runs steps 5 (all but `fmt`) and 6 for this project and the house and copies the results
into the mod. Builds go under `output/bloodmoon_isle/`, never into this folder (a `build/` folder here is ignored by
git and is not part of the example).

## Coordinates

- Sketch cells: x runs east, y runs south, 0 to 128. Fractions are allowed for things; area centres must be whole
  cells.
- Map units: `x = (cell_x - 64) * 512`, `y = (64 - cell_y) * 512` (y runs north). Heights are map units.
- Party facing in game units: 0 east, 512 north, 1024 west, 1536 south (2048 a full turn).
- Neighbour `direction` in `project.yml` is in degrees.

Places on this map:

| What | Cells | Map units (x, y, z) |
| --- | --- | --- |
| Party start = boat landing (`entrance:pier`) | 64, 47 | (0, 8704, 128), facing 1536 (south) |
| Pier deck | x 63.6-64.4, y 39.5-46.5 | deck top at z 96 |
| Moored boat (click: sail to Evenmorn) | 65.4, 41.5 | event 5 |
| Signpost fork | 64, 57 | about (0, 3584, 256) |
| Shrine door (click: enter the dungeon) | 64, 67.4 | (0, -1728, 480), the door faces north, event 1 |
| Dungeon exit lands here (`entrance:house_door`) | 64, 66 | (0, -1024, 416), facing 512 (north) |
| Highest ground (west ridge) | 51, 56-67 | 928 |

## Step by step

Run everything from the repository root. `oymap` is `openyamm-studio/build/oymap`. Outputs go under `output/`, never
into `assets_dev` or this folder. `tools/heavy.sh <cap GB> <command>` is our machine's optional memory guard (Linux
with systemd; caps in AGENTS.md: 8 for an oymap build, install or audit, 6 for a game run); the commands below run
without it.

### 1. project.yml

- `id` is the map's file stem: `bloodmoonisle` makes `bloodmoonisle.odm`, `.scene.yml`, `.lua`.
- Do not use `<other map stem>_<anything>` as a stem. The game treats every `<stem>_<name>.scene.yml` in the maps
  folder as a scene overlay of `<stem>`. This map was first called `bloodmoon_isle`: its `bloodmoon_isle.scene.yml`
  was loaded as an overlay of `bloodmoon.blv`, and entering the dungeon failed with "Failed to parse indoor scene yml
  overlay for bloodmoon.blv: ... kind must be indoor_scene_overlay". `oymap validate` does not catch this.
- `map_stats:` becomes the map's row in `engine/data_tables/map_stats.txt` at install. This project's block:
  - `id: 9674` (must not belong to another map; a stale mount with another file under that id is an error),
    `reference: out09.odm` (columns left out are taken from Evenmorn's row; also picks Evenmorn's ground shades in
    step 6), `continent: 2`.
  - `encounter_chance: 10`, `treasure_level: 3`, `trap_dice: 2`, `perception_difficulty: 3`,
    `lock_difficulty: 3`, `refill_days: 336`, `music: 21`, `environment: PLAINS`.
  - Three encounter slots: Skeleton Warrior (weight 45, 1-3 per marker), Cleric Moon (35, 1-2), both tier 1, and
    the mod's Bloodmoon Ghoul (20, 1-2, tier 2). Slot numbers 1, 2, 3 are what `sketch.yml` areas and `plan.yml`
    populations name. A slot names a monster family by its picture name without the tier letter, the mod's own
    as the game's (Studio does not check slot names; the game finds the mod's family once the mod is on).
- `neighbours:` are the map's ways out. `exit:evenmorn` goes to `out09.odm` at (15616, 6390, 193), the pier the
  shipped boat routes use. `exit:house` goes to `bloodmoon.blv` at (-2816, 0, 0), the dungeon's porch.

### 2. plan.yml

- `spaces`: the sea (`kind: water`) and seven zones. Each zone with monsters lists a `population` entry whose `id`
  is the `pop:` area in `sketch.yml` and whose `slot` is a `map_stats` slot.
- `links`: roads between zones (`kind: road` or `path`). `entrances`: `entrance:pier` (`kind: arrival`: the first
  arrival entrance with a sketch point becomes the party start), `entrance:house_door` (`kind: both`: the dungeon's
  door and its return point), `entrance:boat` (`kind: exit`). Each entrance needs a point in `sketch.yml`.

### 3. sketch.yml

- `rim` and `water`: sea level 0 round the map edge. The sea is two water bodies with the same id and `index` 1 and
  2 (north and south halves split along row 62), because one body may not have a hole. Their inner edges follow the
  coast polygon.
- `heights.grid`: 32 by 32 rows, `step: 4` cells, `unit: 32`. Do not edit the rows by hand. Change `COAST` and
  `HILLS` in `make_heights.py` and run `python3 examples/mods/bloodmoon_isle/studio/isle/make_heights.py
  examples/mods/bloodmoon_isle/studio/isle/sketch.yml`. Keep `COAST` equal to the water polygons' inner edges.
- `roads`: `pier_road` (pebbles), `shrine_road` (cobbles), `camp_path` (dirt lane); each a line of cell points.
- `ground`: grass on the whole island, wasteland round the shrine and the camp.
- `scatter`: dead trees `tree41`/`tree42`, `bush03`, `flower16`, rocks `7rock01`-`05` (`steep: true` puts them on
  slopes), bones `dec19`.
- `structures`:
  - `thing:pier` (`kind: deck`), `thing:boat` (`kind: model`, Evenmorn's ship copied by model name from
    `out09.odm`, with `title` and `into`: a click moves the party).
  - `thing:shrine` (`kind: building` with `parts`: a gabled hall with a portico, a tower with a hip roof; textures
    from the Temple of the Moon, `7hhr1*`; `into` makes its door the dungeon entrance).
  - `thing:hut` (Vela's Hut: `house: 2001` enters the mod's house 2001, where Sister Vela gives the quest),
    `thing:signpost` (three arms),
    `thing:stone_ring` (altar with a text).
  - Three chests (`kind: chest`, `chest: {level, random_items, trapped}`).
  - Decorations: torches `dec06` (they light the road and the door at night), skull piles `sklplrev`,
    skull `7dec20`, statue `7dec54`, campfire `dec24`, cauldron `7dec03`, wood `7dec12`, barrel `7dec32`,
    bodies `corpse04`, `dec05`.
- `areas`: six `encounter` areas (`slot`, `count`, `circle`; the two `pop:shrine_ghouls` circles are one
  population of two groups, south-west of the shrine), one `items` area, one `keep_clear` round the pier.
- `actors`: two hostile Clerics of the Moon at the shrine door. `relations`: the party's foes (214-216) are hostile
  to the party; the skeleton and wight families are friendly to them both ways. Outdoor actors and relations can
  name only the game's monsters (Studio reads the outdoor tables from `assets_dev`), so the ghouls come from
  slot 3 here; a mod's monsters are friendly to every other monster unless a relation says otherwise.
- `sounds`: surf loops north and south. `events`: a once-only arrival text on a timer.

Outdoors a decoration is drawn only if `assets_dev/engine/models/decorations.yml` binds a 3D model to its name
(`indoor_decorations.yml` covers indoor maps only). Check before you place one:
`grep -n "name: dec06$" assets_dev/engine/models/decorations.yml`. `sklspear`, `dec56` and `7dec24` have no outdoor
binding and are invisible on this map, so they are not used.

### 4. atmosphere.yml

`sky_theme: ashen` (a theme from `assets_dev/engine/rendering/sky/sky.yml`), `weather: {rain: true}` (rain by the
world's chances), `daily_fog` (15 % of days light fog from 6144 to 14336), `fog_tint`, and a low red `mist` layer.
Install writes the sky theme into `engine/rendering/sky/sky.yml` and the rain switch into
`engine/data_tables/bolster_maps.txt` of the mount; the fog and mist go into the scene file. No table outside the
mount needs a change.

### 5. Format, validate, build, install

```bash
oy=openyamm-studio/build/oymap
i=examples/mods/bloodmoon_isle/studio/isle
h=examples/mods/bloodmoon_isle/studio/house
o=output/bloodmoon_isle
"$oy" fmt "$i"
"$oy" validate "$i" --assets assets_dev
"$oy" build "$i" --assets assets_dev --out "$o/build"
"$oy" install "$i" --build "$o/build" --mount "$o/mount" --assets assets_dev
```

- Always pass `--out`: without it `oymap build` writes into `$i/build/`.
- `fmt` rewrites the YAML files in Studio's order (it sorts lists by id); run it before validating.
- `validate` prints `oymap validate: no issues` when the project is sound.
- `build` writes `$o/build/`: `bloodmoonisle.odm` (terrain, the 9 models, 142 entities, 10 spawn points),
  `bloodmoonisle.scene.yml` (environment, fog, mist, chests, actors, sounds), `bloodmoonisle.lua` (events),
  `bloodmoonisle.walk.terrain` and `.walk.yml` (walk data), `build.json` (summary: party start, buildings with door
  position and event, named arrivals, counts). It also updates `ids.lock.yml`.
- Expected build warnings: the boat model's coplanar and back-to-back faces (they come with Evenmorn's own boat)
  and "not built yet: the map's terrain material file" (step 6).
- `install` copies the map into the mount: `worlds/mm7/maps/bloodmoonisle.odm`, `.scene.yml`, `.studio.yml` (the
  named arrivals other projects can use), `worlds/mm7/events/maps/bloodmoonisle.lua`, and the rows in
  `engine/data_tables/map_stats.txt`, `engine/data_tables/bolster_maps.txt` and `engine/rendering/sky/sky.yml`.
- Install the isle before the house: the house names `entrance:house_door`, which it reads from the mount's
  `bloodmoonisle.studio.yml`. Then build and install the house as `../house/README.md` says. Both maps share one
  mount and keep each other's table rows.
- To start over, delete `$o/mount` (with its literal absolute path) and install both again.

### 6. Terrain material file (only needed in a window)

```bash
python3 openyamm-studio/calibration/outdoor_materials.py "$i" --mount "$o/mount" --build "$o/build" \
    --preview "$o/materials_preview.png"
```

Studio's script lays out a small asset root of copies in `$o/build/materials_root` (the built map and scene, the tile
tables, the material library, the liquids, the world's rules and liquid edge masks), runs
`tools/terrain_materials.py weights` there and writes `worlds/mm7/terrain_materials/bloodmoonisle.yml`,
`bloodmoonisle_shore.png`, `bloodmoonisle_weights0.png` and `bloodmoonisle_weights1.png` into the mount. The map's
`reference: out09.odm` gives it Evenmorn's ground shades and shore. `--preview` writes a picture of the weights.
Run it again after every build. It needs python3 with PyYAML, NumPy, SciPy and Pillow.

### 7. Audit

```bash
"$oy" audit bloodmoonisle.odm --world mm7 --assets assets_dev --mount "$o/mount" \
    --strict --reach --dressing --textures --doors
```

Expected: five errors, all on `thing:boat` (three `geometry.coplanar`, two `faces.back_to_back`, from Evenmorn's
own boat model), so the exit status is 1; nothing else but `info dressing.outdoor`. A `dressing.wall` warning means
a barrel or chest stands too far from a house wall (within 240 is right).

### 8. Headless playtest

```bash
SDL_AUDIODRIVER=dummy build/game/openyamm --user-data "$o/run_isle" --asset-root assets_dev \
    --world mm7 --extra-mount "$o/mount" --headless-run-scenario "$i/playtest.yml" --scenario-no-color
```

The 27 steps start a new game on the isle and check the start, walk the road to the shrine door, take the shrine
chest (event 8), click the door (event 1), confirm the map change, check the party at the dungeon's porch, use the
dungeon's exit (its event 5), check the party at `entrance:house_door`, take the camp chest (event 7), walk back to
the pier and click the boat (event 5), and check the party on Evenmorn at (15616, 6390). It ends with
`Scenario passed: example.bloodmoon_isle.round_trip` and exit status 0. The scenario uses immortality and clears
hostiles near the route. Helpers: `click(<event>)`, `loot_chest(<event>)` in `play_lua` steps.

### 9. Screenshot tour

```bash
mkdir -p "$PWD/$o/shots"
sed "s|@OUTPUT@|$PWD/$o/shots|" "$i/tour.yml" > "$PWD/$o/shots/tour.yml"
SDL_AUDIODRIVER=dummy tools/run_game.sh --isolated isle_tour --world mm7 --map bloodmoonisle.odm \
    --assets assets_dev --extra-mount "$o/mount" --warmup 3 --seconds 150 \
    --set video.vsync=true --set "debug.screenshot_tour_path=$PWD/$o/shots/tour.yml"
```

The tour turns the HUD off (`render hud off`), sets 13:00 and takes twelve shots: pier, two overviews, the shrine
door from the road and close up, the camp twice, an aerial view from the north, the ridge, the shrine at 23:30
and the two ghoul packs at 13:00.
Shot positions are map units; `yaw` is radians (0 east, -1.5708 south). Look at every shot: nothing floating or
sunk, the door and roads visible. Views from far away or high up show a strong haze; ground-level views are clear.

## Checks run on 2026-12-20

- `oymap validate`: no issues. `oymap build`: built with the 4 expected warnings. `oymap install`: done.
- Audit: the five boat errors described in step 7, nothing else.
- Headless playtest: 27 of 27 steps passed.
- Tour: twelve shots looked at; decorations stand on the ground, the shrine door and the roads are visible, the
  ghouls stand at their markers.
- Not done: an outdoor lighting bake (`tools/lighting/bake_outdoor.py`); the map uses the game's runtime lighting.
