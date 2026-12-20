# Bloodmoon Isle: an OpenYAMM mod

A cursed island off Evenmorn, the dungeon under its shrine and Sister Vela's quest, for Might and Magic VII's world
in [OpenYAMM](https://github.com/pjasicek/openyamm).

![The isle from the pier](bloodmoon_isle/listing/preview.png)

- **Bloodmoon Isle**: a new outdoor map with a shrine, a cult camp, Vela's hut and three chests.
- **The House of the Blood Moon**: a 24-room dungeon with doors, switches, traps and five chests.
- **Sister Vela's quest**, with a journal entry and a reward: the Moonsilver Blade, gold and experience.
- **Two ways in**: Evenmorn's boat *Sacred Sails* sails to the isle on Mondays and Thursdays, and a signal brazier on
  Evenmorn's beach calls a rowboat any day.

It is OpenYAMM's example content mod (`format: 2`, content API 1.0): everything in it was made with Map Studio and
the content mod format. Its sources (the Map Studio projects and the packing script) are in the game's repository
under `examples/mods/bloodmoon_isle/`; this repository publishes the mod as a modder would.

Registry page: https://pjasicek.github.io/openyamm-mods/mods/bloodmoon_isle/

## Install

From the game: the Mods screen's Browse tab lists it (with the OpenYAMM release that ships the mod browser).

By hand:

1. Download `bloodmoon_isle-1.0.0.zip` from the [releases](https://github.com/pjasicek/openyamm-mod-bloodmoon-isle/releases).
2. Unpack it into the `mods` folder of your OpenYAMM user data folder, so that the folder
   `mods/bloodmoon_isle/` holds `mod.yml`.
3. Switch it on: add `bloodmoon_isle` to `mods/enabled.yml`, or use the Mods screen.
4. Start a new MM7 game. The isle's boat leaves from Evenmorn Island. A save made with the mod loads only with it.

## Make a release

```sh
python3 pack.py
```

writes `dist/bloodmoon_isle-<version>.zip` with one root folder, `bloodmoon_isle/`, and prints its SHA-256. Entries
are sorted and every timestamp is fixed, so the same files always give the same ZIP. Attach it to a GitHub release
(`gh release create v<version> dist/bloodmoon_isle-<version>.zip`) and submit it to the
[registry](https://github.com/pjasicek/openyamm-mods/issues/new?template=submit-mod.yml); see the registry's
[CONTRIBUTING.md](https://github.com/pjasicek/openyamm-mods/blob/main/CONTRIBUTING.md). Submissions open with the
OpenYAMM release that ships the in-game mod browser; the modding guide is
[devdocs/modding](https://github.com/pjasicek/openyamm/tree/main/devdocs/modding), published with the next release.

## Files

- `bloodmoon_isle/mod.yml`: the manifest (worlds, id ranges, tables, maps).
- `bloodmoon_isle/listing.yml` and `listing/`: how the mod presents itself in the game and the registry.
- `bloodmoon_isle/maps/`, `tables/`, `assets/`: the maps, records and terrain files.
- `pack.py`: the reproducible ZIP.
