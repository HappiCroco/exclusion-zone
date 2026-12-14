# Exclusion Zone: design

A zone-survival conversion of Mud and Blood: a sealed, irradiated zone where many factions fight each other
over its riches. The genre is the inspiration; the setting is our own. Names, factions, characters and looks are
original. Nothing is copied from another game, and no other game's names are used.

It needs **3FE** (`../3fe`, mod id `3fe`), which lets any number of teams fight each other on top of the game's
two sides. Read `../3fe/DESIGN.md` first.

## Built (0.1.0)

- **script_factions.lua:** 8 factions as 3FE teams, with relations (data tables `EZ.FACTIONS`, `EZ.DEFAULTS`,
  `EZ.RELATIONS`).
- **script_spawn.lua:** `exclusionZone.spawnSquad(faction, x, y, n)` puts n men of a faction on the field.
  - They wear a placeholder look made from the game's own soldiers.
  - They are in the faction's team.
  - They are never the player's squad, and they never count as Classic deploys.
- **tests/factions:** headless test (`lovec tests/factions`, needs `../3fe`).

Nothing is visible in game yet: no mode starts and no button exists.

## Factions

| id | Name | Role | Placeholder look | Who they are |
|---|---|---|---|---|
| drifters | Drifters | allied | Frenchie | Lone scavengers; neutral to most |
| wardens | The Wardens | allied | grunt | Order that wants the Zone sealed |
| openSky | Open Sky | axis | GI | Want the Zone open; feud with the Wardens |
| cordon | Cordon Army | axis | German | State troops on the perimeter; hostile to all but Institute and Contractors |
| bandits | Bandits | axis | Volkssturm | Raiders; hostile to all |
| institute | Institute | allied | grunt | Scientists and guards; neutral, friends with Drifters and Wardens |
| contractors | Contractors | axis | Jäger | Mercenaries; neutral to the Cordon Army |
| choir | The Choir | axis | Volksgrenadier | Cult at the heart of the Zone; hostile to all |

Role is the game's behaviour set the team uses (see 3FE): `allied` = defender, `axis` = attacker with the German
AI. Re-calling `threeFE.addTeam` with the same id changes a team's role, e.g. per match.

## Plans (in order, each step ends with something to try in game)

1. **Zone Skirmish:** a main-menu button (like 3FE's "3-Way Test", `../3fe/script_testMatch.lua`).
   - It starts a Classic match where the player's squad is the Drifters and the German waves are the Cordon Army
     (`threeFE.setMatch("drifters", "cordon")`).
   - Camps of other factions hold spots across the map.
   - The soldier tooltip shows each man's faction.
2. **Faction-pick Classic:** choose the defending and attacking faction before the match; roles follow the pick.
3. **Own looks:** each faction its own kit, painted on a Modular Soldiers parts sheet (`../modular-soldiers`; a
   unit mod carries the engine, it never requires Modular Soldiers).
4. **The Zone itself:** anomalies (hazard spots on the map), artifacts (loot with effects), emissions (timed
   storms: get to cover).
5. **Zone maps and travel:** several maps and moving between them, with the mod's own AI (patrols, camps, traders).
6. **Mutants:** non-human teams (new sprites, melee).

## Open questions (for the owner)

- What the player's faction is by default, and whether it changes per run.
- Reputation: should killing neutrals turn them hostile (3FE `setRelation`), and for how long?
- How a run ends (survive N emissions? reach the centre?).
