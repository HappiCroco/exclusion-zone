# Brief for an AI coding agent: Exclusion Zone, milestone 1 (Zone Skirmish)

You are working on **Exclusion Zone**, a mod for the game Mud and Blood (M&B), in the repository
`D:/URB Game Systems/GitHub/exclusion-zone`. The owner is HappiCroco. They write in English or Portuguese; answer in the
language of their message, short and plain.

## The setup
- M&B is a LÖVE 11 / LuaJIT game. Mods are loaded by **QuarterMaster (QM)**, which patches the game's Lua in memory
  from each mod's `qm.toml`.
- The game's unpacked source is in `D:/URB Game Systems/vanilla-src`. It is **read-only reference**: never edit it,
  copy it into a repo or commit it.
- **3FE** (`D:/URB Game Systems/GitHub/3fe`, mod id `3fe`, Lua global `threeFE`) is our engine that lets any number of
  teams fight each other. The game only knows `faction = "allied"` / `"axis"` and checks those words ~600 times.
  3FE rewrites the word on every unit from the acting unit's point of view.
  - It works: its "3-Way Test" button was tested in game.
  - Don't change 3FE without asking the owner first. If you need something from it, say what and why.

## Read first
1. `GitHub/3fe/DESIGN.md` and `GitHub/3fe/script_threeFE.lua`: teams, relations, roles, views, `setMatch`, `setTeam`,
   `onTurn`.
2. `GitHub/3fe/script_testMatch.lua` + `GitHub/3fe/qm.toml`: a working example of a main-menu button that starts a
   Classic match and puts extra factions on the field. Copy its approach, not its text.
3. `GitHub/exclusion-zone/DESIGN.md`, `script_factions.lua`, `script_spawn.lua`, `tests/factions/main.lua`: what this
   mod has so far (8 factions, relations, `exclusionZone.spawnSquad`).
4. `GitHub/mnb-qm-mods/CLAUDE.md`, section "qm.toml essentials" and "Rules", and
   `GitHub/mnb-qm-mods/.claude/rules/game-mechanics.md`: how QM patches work and how the game works inside.
5. `GitHub/nono-lens/script_nonoLens.lua`: an example of adding lines to the soldier tooltip.

## The task: milestone 1, "Zone Skirmish"
Add a main-menu button **Zone Skirmish** that starts a Classic match set in the Zone:
- The player's squad belongs to the **Drifters**, and the German waves belong to the **Cordon Army**. Use
  `threeFE.setMatch("drifters", "cordon")` when the match starts.
- When the match is over, restore `threeFE.setMatch("allied", "axis")` so normal Classic matches are untouched.
- Camps of other factions hold spots across the map, made with `exclusionZone.spawnSquad`:
  - Bandits near the player's side;
  - Wardens and Open Sky facing each other in the middle;
  - an Institute post further on.
  - Camps hold their spot and shoot. See the camp hook in 3FE's test match: a German-brain soldier only advances
    while his `patrolTimer` is 0.
- The soldier tooltip shows each man's faction name (one short line, like the game's own tooltip lines).
- A short briefing line at the start (the game's `anounceStuff`).
- The match counts on the profile's Classic save, like 3FE's test. Say so in the button's tooltip.

## How to work here
- Wrap a game function only like this, so QM's conflict check stays quiet:
  `local vanillaX = X` then `function X(...) ... return vanillaX(...) end`. Never `X = X or ...`.
- Prefer one-line `[patches.pattern]` patches that call into the mod (`if exclusionZone then ... end`) over copying
  game functions. Pattern lines are matched trimmed, with `*` and `?` wildcards.
- Read options at runtime from `QM.settings["exclusion-zone"]` (see `threeFE.on` in 3FE), never once at load. Option
  descriptions and tooltips: one short line.
- Versions: `major.minor.patch`, kept equal in `mod.json` and `qm.toml [manifest]`. This milestone is 0.2.0.
- Edit files with your file-editing tools, not with shell scripts (the owner follows the edits in the editor).
- Don't add a CLAUDE.md or AGENTS.md to the repository. Notes go in DESIGN.md or `plans/`.
- Never change anything in the game folder, `mnb.exe` or the QuarterMaster install.
- Git: commit only when the owner asks. The repository's identity is already set.

## Check your work
- Headless tests: `D:/Programming/LOVE/lovec.exe tests/factions` (from the repo folder). Extend it or add a test for the
  skirmish setup with stand-ins for game functions, like `tests/factions` and `GitHub/3fe/tests/teams` do.
- Patch dry-run: `python tools/qm.py check exclusion-zone`, run from `GitHub/mnb-qm-mods`. Every patch must report `ok`.
- Neither replaces playing. The owner tests in game from the QuarterMaster launcher (profile with `3fe` and
  `exclusion-zone` ticked). If it crashes: `python tools/qm.py log -e` in `GitHub/mnb-qm-mods`.

## When you are done
Stop after milestone 1. Then:
- update DESIGN.md ("Built");
- tell the owner in a few lines what was built and what to try in game: what they should see, what would mean it's
  broken;
- list anything you weren't sure about.

Setting rule: the Zone is our own setting, inspired by the genre. Use only our faction names and our own words. Don't
use names, characters, places or looks from any existing game.
