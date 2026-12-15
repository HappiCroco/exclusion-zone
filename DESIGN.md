# Exclusion Zone: design

A zone-survival conversion of Mud and Blood using S.T.A.L.K.E.R. faction and suit names. The art is drawn
in Lua from original parts on the Modular Soldiers rig. The original team ids remain stable for saves and 3FE.

It needs **3FE** (`../3fe`, mod id `3fe`), which lets any number of teams fight each other on top of the game's
two sides. Read `../3fe/DESIGN.md` first.

## Built (0.2.0)

**Zone Skirmish** starts a single-player Classic match on the current profile. It counts on the Classic save.
An existing battle resumes through either Classic or Zone Skirmish. Only a fresh skirmish adds camps and a briefing.
The launcher option hides the button without changing a saved match.

- `script_factions.lua` registers nine teams and symmetric relations. Six take part in this scenario.
- `script_skirmish.lua` sets the Loners and Military as 3FE defaults. The saved `player.ezSkirmish` marker
  restores the matchup and surviving teams on resume. The post-mission hook clears it before the Classic save.
  Leaving for Options also restores the normal matchup after the game switches profiles.
- `script_spawn.lua` supplies independent squads. Three Bandits start near x 850, spotted for ten seconds.
  Four Duty at x 6000 face four Freedom at x 6510. Three Ecologists hold x 9100. The field ends at x 12600.
  Each unit's turn refreshes the patrol timer. The camps keep their combat AI and cost no player deployments.
- In the world view, Classic uses the foremost spotted player soldier, then the foremost living player soldier
  for wave placement. This keeps the Ecologists from drawing the first wave across the map.
- The faction line sits above the soldier card. Spotted enemies have a stand-alone label and no new click target.

## Factions

| id | Name | Role | Spawn base | Skirmish appearance |
|---|---|---|---|---|
| drifters | Loners | allied | Classic riflemen, Frenchie for NPCs | Olive Sunrise, graphite SEVA and weathered brown Exoskeleton |
| wardens | Duty | allied | grunt | Black Sunrise, vented silver mask, red filters and four red chest panels |
| openSky | Freedom | axis | GI | Woodland Sunrise with olive webbing |
| cordon | Military | axis | German | Soldier Uniform, Berill-5M or SKAT-9 Bulat |
| bandits | Bandits | axis | Volkssturm | Brown leather jacket and jeans or hooded black trench coat |
| institute | Ecologists | allied | grunt | Orange SEVA |
| contractors | Mercenaries | axis | Jäger | Dark blue Sunrise, Berill-5M and Exoskeleton |
| choir | Monolith | axis | Volksgrenadier | Pale camouflage, brown hood and olive vest |
| clearSky | Clear Sky | allied | GI | CS-2, CS-3a, CS-1 and blue SEVA |

Role is the game's behaviour set the team uses (see 3FE): `allied` = defender, `axis` = attacker with the German
AI. Freedom holds the existing rivalry with Duty. Clear Sky is a separate team, friendly with the Ecologists
and neutral to Loners, Duty and Freedom. Clear Sky, Mercenaries and Monolith have kits but no starting camp.

## Armor

The four Loners start in Sunrise, SEVA, Exoskeleton and Sunrise, in deployment order. Reinforcements default
to Sunrise. This is a visual trial. The suits leave health, stats, names and game tags alone.

`script_look.lua` registers 22 kits. Each uses the pose family of its underlying soldier. The rig places
the sleeves, armband, hands, legs and boots at the pose joints. The game draws held equipment separately.

- Sunrise has a fitted olive hood, pale respirator, dark eyepieces and two cheek filters. They turn with
  the head. Broad straps and overlapping vest panels turn with the torso. More panels show in low poses.
  The fallen pose uses the same hood, mask and vest over the rig's front-view body.
  The five palettes in `sunriseSkins` share this cut. Freedom and Monolith use separate camouflage
  patterns. The Monolith suit adds goggles and vest pouches. Its kit is available for spawning,
  with no change to the four starting camps.
- Scientific Monolith is a separate sealed suit with a smoked visor, side hose, ribbed brown shoulders
  and olive pouches. Only the visor edge shows under the brow from above. The fallen pose shows the full
  faceplate. Set `unit.ezKit = "ezMonolithScientific"` on a Monolith soldier to wear it.
  Unassigned Monolith soldiers retain the standard suit.
- The Monolith exoskeleton (`unit.ezKit = "ezMonolithExo"`) pairs grey-white camouflage with an olive vest
  and ribbed shoulder hoses. A vented battery pack rides on the back. Both hoses start at its side
  sockets and follow the shoulders as the torso turns. The rig moves separate braced upper arms,
  forearms, thighs and shins. The fallen pose uses a separate set of joint guards and ankle straps.
- All SEVA suits use Scientific Monolith's sealed hood, breathing hose, shoulder ribs and pouches.
  `sealedSkins` sets the graphite Loner, orange Ecologist, blue Clear Sky and original Monolith colors.
- All exoskeletons use the Monolith frame, joint guards, articulated braces and hose layout.
  `exoSkins` sets the cloth, armor and matching helmet and battery colors for each faction.

### Outfit rotation

Military uniforms follow the current Classic tag. Promotions change the look without changing stats.

| Classic tags | Military kit |
|---|---|
| Default | `ezSoldier` [Soldier Uniform](https://stalker.fandom.com/wiki/Soldier_uniform) with field cap and canvas pack |
| `fj`, `jager`, `luft`, `feld` | `ezBerill` [Berill-5M](https://stalker.fandom.com/wiki/Berill-5M_armoured_suit) with olive woodland camouflage, split goggles, helmet lamp and offset mask filter |
| `ss`, `officer` | `ezBulat` [SKAT-9 Bulat](https://stalker.fandom.com/wiki/Military_stalkers) with an olive helmet, central mask valve, layered charcoal shoulders and grey segmented plates |
| Explicit assignment only | `unit.ezKit = "ezMilitary"` retains the olive exoskeleton |

`script_spawn.lua` assigns outfits by squad position and saves the choice on each soldier.
Mercenary squads cycle through `ezMercSunrise`, `ezMercBerill` and `ezMercenaries` (the existing
exoskeleton id). The navy and olive Berill-5M kits use the same poses, mask, helmet lamp and webbing.
The olive kit stays with the Military. Mercenaries have no starting camp.

The first three Bandits wear jacket, trench coat, jacket. The [Bandit jacket](https://stalker.fandom.com/wiki/Bandit_jacket)
uses brown leather and jeans. The [leather trench coat](https://stalker.fandom.com/wiki/Leather_trench_coat)
uses the owner's black hooded coat reference and the engine's cloak folds.

Clear Sky squads cycle through the following four options, without adding another camp to the scenario.

| Kit | Design |
|---|---|
| `ezCS2` | Hood, goggles and radio. [CS-2](https://stalker.fandom.com/wiki/CS-2_body_armor) is the wiki's conjectural name for the middle suit. |
| `ezCS3a` | Knit cap, scarf, diagonal strap and dark trousers, adapted from the [Call of Pripyat CS-3a](https://stalker.fandom.com/wiki/CS-3a_body_armor_%28Call_of_Pripyat%29). |
| `ezCS1` | Heavy shoulders and the [CS-1](https://stalker.fandom.com/wiki/CS-1_body_armor) aviator helmet with a smoked visor, ear cups and twin cheek filters. |
| `ezClearSky` | The existing blue SEVA. |

`script_skirmish.lua` passes a kit to the renderer only in skirmishes. A unit's existing Modular Soldiers
variant wins. Assigning the variant directly to every soldier would disable some Classic promotions.
For bodies, the engine's patch runs before the Zone kit is applied to the decoration.

The bundled Modular Soldiers engine 0.7.2 lives in `qm/` with its license. The loader picks the newest
available copy and favors the standalone mod on a tie. Check the bundle with
`python ../modular-soldiers/tools/bundle.py --check --into .`.

## Emissions (0.3.0)

`script_emission.lua`, Zone Skirmish only, option "Emissions" (on by default).

- **When:** the first emission comes after a wave in 6–10, then every 8–15 waves (`EZ.EMISSION`).
- **Warning:** a siren (the game's `genericAlarm`) at 60, 30 and 10 seconds, plus a briefing line. A pulsing
  countdown shows at the top of the screen, and the screen reddens as the blast nears. The screen shakes for
  the last 12 seconds. The clock stops while the game is paused.
- **The blast:** everyone alive and **not** inside a building or bunker dies, of every faction, the player's men
  included. Shelter is the game's own `insideBuilding` / `insideBunker`, the same check that protects from air
  bursts. The game's infantry update then runs each death. Then a white flash, the V1 blast sound pitched down,
  and a line with the toll.
- **No cover-seeking yet:** camps and waves don't look for cover, so a wave caught in the open is wiped.
- **State:** the clock and the next wave live in the Classic save (`player.ezNextEmission`, `ezEmissionClock`,
  ...), so a resumed skirmish keeps them. A new or finished skirmish clears them.

## Zone guns (0.3.0)

`script_guns.lua`: eight real-world guns.

| Gun | Tag | Kind |
|---|---|---|
| AK-74 | `ak74` | rifle |
| AKM | `akm` | rifle |
| G36 | `g36` | rifle |
| M4 | `m4` | rifle |
| AKS-74U | `aks74u` | SMG |
| MP5 | `mp5` | SMG |
| PKM | `pkm` | machine gun |
| SVD | `svd` | marksman |

- **How a gun is made:** each one starts from a game gun of the same kind (its sound, magazine and pictures) and
  takes its own numbers (`EZ.GUNS`). The SVD shows the scoped Kar98k's pictures, since the game has none for the
  scoped G43.
- **Who carries what:** `EZ.ARMS` is each faction's list per kind. In Zone Skirmish every soldier who isn't the
  player's trades his gun once, at his first turn, for one of the same kind: rifle, SMG, machine gun or scoped.
- **Never traded:** the guns whose behaviour the game ties to their tag (shotgun, slam-fire shotgun, silenced Sten,
  IR StG 44, AT rifles).
- **The player's men** keep the game's guns and gun menu.

## Duty suit slots (0.3.0)

`ezDutyBerill`, `ezDutyBulat` and `ezDutyExo` are registered and worn by Duty camps (rotation in
`script_spawn.lua`). They are in Duty's black with red accents: a red helmet band and filter on the Berill, red chest
plates and a dark helmet on the Bulat, red trim and filters on the Exoskeleton. Masks, filters and gloves that used
to be fixed colours are palette fields now; their defaults keep every other suit unchanged. Preview:
`lovec tests/armor dutysuits`. The colours are in:

- `berillSkins.ezDutyBerill`;
- `bulatSkins.ezDutyBulat`. Every Bulat colour is now in this palette; it used to be fixed in the drawing code;
- `exoSkins.ezDutyExo`;
- plus each one's `register(...)` line, which sets the cloth, highlight, fold and armband tape.

The Berill's trousers, pouches and camo moved into its palette too. Before and after renders of the Berill,
Bulat and both lineups are pixel-identical.

## Checks

- `lovec tests/emission`: schedule, sirens, pause, blast (who dies, who is spared), next schedule, option, reset.
- `lovec tests/guns`: the game's own `weaponCreator` (read from vanilla-src) with the Zone guns: numbers, base,
  pictures, kinds and the trade.
- `lovec tests/factions` exercises the menu, camp hooks, relations, tooltip, resume and reset with 3FE.
- `lovec tests/armor` renders all supported poses with the bundled engine. Add `home` to load the sibling
  Modular Soldiers repo too. The optional `preview` argument prints a base64 PNG contact sheet to stdout.
  Use `sunrise`, `duty`, `scientific`, `exo` or `cs1` for six close-ups or `skins` for the four Sunrise variants at two scales.
  Use `wardrobe` to compare both Bandits, three Clear Sky suits and the Monolith battery update.
  Use `military` to compare all four Military kits, or `berill` and `skat9` for individual close-ups.
  Use `showcase` to render the full 22-kit poster with one full-body and one overhead view per outfit.
- Run `python tools/qm.py check exclusion-zone` from `../mnb-qm-mods`. Then play through a skirmish, resume
  a save, and start normal Classic to check the transition. Check the silhouettes at game scale against terrain.

## Plans (in order, each step ends with something to try in game)

1. **Zone Skirmish** is built. The kit designs await owner review.
2. **Faction-pick Classic:** choose the defending and attacking faction before the match; roles follow the pick.
3. **More looks** can expand each faction's wardrobe after the first three suits have been reviewed.
4. **The Zone itself:** emissions are built (0.3.0). Still to do: anomalies (hazard spots on the map),
   artifacts (loot with effects, maybe left by emissions), AI that runs for cover when the siren sounds.
5. **Zone maps and travel:** several maps and moving between them, with the mod's own AI (patrols, camps, traders).
6. **Mutants:** non-human teams (new sprites, melee).

## Open questions (for the owner)

- What the player's faction is by default, and whether it changes per run.
- Reputation: should killing neutrals turn them hostile (3FE `setRelation`), and for how long?
- How a run ends (survive N emissions? reach the centre?).
