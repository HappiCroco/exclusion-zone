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
| openSky | Freedom | axis | GI | Wind, Guardian, Liberated SKAT-9, yellow Exoskeleton and Sunrise |
| cordon | Military | axis | German | Soldier Uniform, Berill-5M or SKAT-9 Bulat |
| bandits | Bandits | axis | Volkssturm | Brown leather jacket and jeans or hooded black trench coat |
| institute | Ecologists | allied | grunt | Orange SEVA, Combat SEVA, SSP-99M and two exoskeletons |
| contractors | Mercenaries | axis | Jäger | Dark blue Sunrise, Berill-5M and Exoskeleton |
| choir | Monolith | axis | Volksgrenadier | Pale camouflage, brown hood and olive vest |
| clearSky | Clear Sky | allied | GI | CS-2, CS-3a, CS-3b, CS-1, blue SEVA and CS-12p |

Role is the game's behaviour set the team uses (see 3FE): `allied` = defender, `axis` = attacker with the German
AI. Freedom holds the existing rivalry with Duty. Clear Sky is a separate team, friendly with the Ecologists
and neutral to Loners, Duty and Freedom. Clear Sky, Mercenaries and Monolith have kits but no starting camp.

## Armor

The four Loners start in Sunrise, SEVA, Exoskeleton and Sunrise, in deployment order. Reinforcements default
to Sunrise. The look of a suit is `script_look.lua`'s; what a suit does is "Armor gameplay" below.

`script_look.lua` registers 40 kits. Each uses the pose family of its underlying soldier. The rig places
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
Freedom's four camp guards wear Wind (hood, half mask and hose), Guardian (helmet lamp and goggles),
Liberated SKAT-9 and the yellow Exoskeleton. Sunrise is fifth in the rotation and remains the default
for unassigned Freedom soldiers. The yellow shell and battery use a separate palette from Monolith.

Mercenary squads cycle through `ezMercSunrise`, `ezMercBerill`, `ezMercenaries` (exoskeleton),
`ezMercSkat` and `ezNighthunter`. The navy and olive Berill-5M kits use the same poses, mask, helmet lamp and webbing.
The olive kit stays with the Military. Mercenaries have no starting camp.

The first three Bandits wear jacket, trench coat and Looted SKAT-9. The [Bandit jacket](https://stalker.fandom.com/wiki/Bandit_jacket)
uses brown leather and jeans. The [leather trench coat](https://stalker.fandom.com/wiki/Leather_trench_coat)
uses the owner's black hooded coat reference and the engine's cloak folds.

The three Ecologists at the post wear the original orange SEVA, slate Combat SEVA and lime SSP-99M.
The fourth and fifth positions in larger squads wear the silver and amber exoskeletons. Silver and
Amber are local color labels. Both use the powered family. The three sealed outfits share SEVA stats.

Clear Sky squads cycle through the following six options, without adding another camp to the scenario.

| Kit | Design |
|---|---|
| `ezCS2` | Hood, goggles and radio. [CS-2](https://stalker.fandom.com/wiki/CS-2_body_armor) is the wiki's conjectural name for the middle suit. |
| `ezCS3a` | Knit cap, scarf, diagonal strap and dark trousers, adapted from the [Call of Pripyat CS-3a](https://stalker.fandom.com/wiki/CS-3a_body_armor_%28Call_of_Pripyat%29). |
| `ezCS3b` | Black hood, smoked goggles, three-port mask, olive webbing and steel shin guards. Shares CS-3a stats. |
| `ezCS1` | Heavy shoulders and the [CS-1](https://stalker.fandom.com/wiki/CS-1_body_armor) aviator helmet with a smoked visor, ear cups and twin cheek filters. |
| `ezClearSky` | The existing blue SEVA. |
| `ezCS12p` | CS-12p SKAT-9 with blue and white camouflage. |

### Heavy suits

The [Anomaly heavy-suit catalog](https://w.atwiki.jp/stalker_anomaly/pages/67.html) and the owner's
screenshots informed the SKAT-9 variants. They share a square helmet brow, side filter, layered
shoulders and vest pouches. Duty's PSZ-9d uses the square helmet and offset filter. The Military Bulat
keeps its green helmet and central valve.

- The third Bandit gets `ezLootedSkat` and the third Freedom soldier gets `ezFreedomSkat`.
- Monolith rotates through standard, scientific, `ezMonolithSkat` and exoskeleton.
- Duty's fifth slot is `ezIBAz`, with a high collar, broad vest, bright buckles and red chest badge.
  The four-person camp keeps its lineup.
- The Mercenary STS-N Nighthunter uses the Monolith hood and vest with soft ribbed shoulders,
  twin chest panels, amber goggles and a curved hose. Use `lovec tests/armor night` for six poses.

Run `lovec tests/armor heavy` for the seven additions or `lovec tests/armor showcase` for the full poster.

`script_skirmish.lua` passes a kit to the renderer only in skirmishes. A unit's existing Modular Soldiers
variant wins. Assigning the variant directly to every soldier would disable some Classic promotions.
For bodies, the engine's patch runs before the Zone kit is applied to the decoration.

The bundled Modular Soldiers engine 0.7.2 lives in `qm/` with its license. The loader picks the newest
available copy and favors the standalone mod on a tie. Check the bundle with
`python ../modular-soldiers/tools/bundle.py --check --into .`.

## Armor gameplay (0.6.0)

`script_armor.lua`, Zone Skirmish only, option "Armor stats" (on by default). Every one of the 40 kits belongs
to an armor **family**; the family's numbers are the table `EZ.ARMOR_FAMILIES`, the only place to tune.

### The numbers

| Family | Kits | Protection | Durability | Speed | Bulk |
|---|---|---|---|---|---|
| Bandit Jacket | Bandits | 6% | 10 | 100% | 0% |
| Leather Trench Coat | Bandits | 10% | 18 | 100% | 0% |
| Wind of Freedom | Freedom | 30% | 70 | 98% | 2% |
| Soldier Uniform | Military | 34% | 82 | 97% | 2% |
| Sunrise | Loners, Duty, Freedom, Mercenaries, Monolith | 52% | 175 | 95% | 5% |
| CS-3a and CS-3b | Clear Sky | 52% | 180 | 95% | 5% |
| CS-2 | Clear Sky | 58% | 220 | 90% | 7% |
| SEVA | Loners, Ecologists, Clear Sky, Monolith (scientific) | 45% | 130 | 90% | 7% |
| STS-N Nighthunter | Mercenaries | 58% | 225 | 92% | 7% |
| Guardian of Freedom | Freedom | 62% | 260 | 88% | 10% |
| Berill-5M | Military, Duty, Mercenaries | 70% | 375 | 85% | 12% |
| CS-1 | Clear Sky | 70% | 385 | 83% | 12% |
| IBAz | Duty | 74% | 455 | 78% | 16% |
| SKAT-9 | Military/Duty Bulat, Monolith, Mercenaries, Bandits (looted), Freedom, Clear Sky | 78% | 565 | 75% | 20% |
| Exoskeleton (powered) | Loners, Duty, Freedom, Military, Mercenaries, Monolith | 85% | 900 | 60% | 0% |

Speed is the owner's provisional table. Protection was reset on 2026-12-15 from the owner's targets for **rifle hits to
kill a 100 HP soldier** (average rifle hit 42, so `hits = 100 / (42 x (1 - protection))`): unarmored about 2,
Sunrise 5, Berill 8, SKAT-9 10-12, Exoskeleton 16. The other suits sit between, in the old table's order.
Durability (about 1.6 x what a suit soaks per life) and bulk (a share of skill, was points) were retuned at the
same time.

- `EZ.KIT_ARMOR` maps each kit to its family; variants share the family's numbers, there are no faction bonuses.
  `EZ.ARMOR_OVERRIDES` gives the new Ecologist suits individual display names without changing balance.
- Each family also carries `radiation` and `anomaly` (0) and `powered`. Radiation and anomaly are stored and shown
  nowhere: they wait for those systems. A powered family's bulk is forced to 0 whatever the table says.

### Protection: percentage cut with its own durability

Chosen over extra saves. Vanilla damage is `randNbr(weapon.damage)` then a chain of percentage steps
(`damage * (100 - damageResist)/100`, then the shooter's bonus, headshot, violence...). Its saves (cover, hog, airborne,
luft, Iron Cross) are all-or-nothing events; armor as one more save would stack with them and make a hit either
nothing or full. A percentage cut sits in the existing chain and leaves the veteran saves alone. `damageResist` itself
can't hold it: the buff system rewrites it from buffs every frame.

- **Formula:** for a hit of `d` on armor with protection `p` and `dur` left: `soaked = min(d x p, dur)`,
  the soldier takes `d - soaked`, and `dur -= soaked`. At `dur = 0` the armor is **broken**: it takes nothing.
  The last points are soaked in part, never lost.
- **Durability counts damage soaked.** A wearer dies when about 100 gets through, by which time the armor has
  soaked `100 x p / (1 - p)`; durability is set to about 1.6 times that. So a suit outlasts its wearer's first life
  and wears out only for a veteran who is healed between fights. One hit is soaked once: the game's damage lines
  call `armorHit` exactly once per hit.
- **Where it applies** (qm.toml, one-line patches, each a no-op outside a skirmish):
  - `soldierHit`, `soldierHit2` (bullets, vehicle guns): after the damage-resist line;
  - blast fragments (`exploDamageCheck`, near and far ring);
  - melee (`cqc`): before the blow is taken off health.
  Fire damage and instant kills (the near blast, AT rifles) are not cut. Corpses don't wear their armor.
- **Broken armor** stays on: the look is unchanged, and it still weighs (bulk and speed stay). It reads
  `BROKEN 0/565` on the tooltip.
- **Condition is stored on the soldier** as `unit.ezArmor = { kit, family, dur, max }`, so it is in the Classic save.
- **Outfit changes:** `EZ.kitFor` stays the source of truth. If it names another kit (a Military promotion),
  the condition's **fraction** carries over, so a new suit never comes back at full durability, a broken one stays
  broken, and bulk and speed are always the current kit's alone. If the family's durability in the table changes
  between versions, the same fraction is kept.

### Bulk: combat skill, never stored

Bulk is a **share** of combat skill (0.20 = 20% less), not points, so a skill-6 German and a skill-45 rifleman lose
the same fraction. `EZ.getEffectiveCombat(unit) = max(1, round(unit.skill x (1 - bulk)))`, computed when used
(rounded to a whole point, which the game's hit math expects). `unit.skill` is never written, so nothing accumulates
and skill earned later is kept. Three patches feed it to the game's own skill reads:

- the rifle hit chance (`baseBonus`), the anti-armor shot's (`+ 25`), and the melee attack and parry skill.

Vanilla doubles `baseBonus` inside the weapon's range, so the same fraction comes off the hit chance there and at
long range. Powered frames always have 0 bulk. Bulk is separate from the speed multiplier (and from the weapon's own
`bulk`, which the game already takes off walking speed).

### Speed

`getArmorSpeed(unit)`, applied in the game's walking code after the weapon's bulk is taken off and before the
halving on rough ground. The exoskeleton (60%) is the slowest armor in the game. Enemies use the same code, so they
are slowed too. Other movement (retreating, vehicles, vanilla special cases) is not touched.

### API (`exclusionZone`)

| Function | Returns |
|---|---|
| `getArmor(unit)` | table: `kit, family, name, protection, effectiveProtection, durability, condition, broken, speed, bulk, radiation, anomaly, powered`; nil if no armor counts |
| `getArmorCondition(unit)` | `condition, durability` |
| `getArmorProtection(unit)` | the share taken now (0 when broken or none) |
| `getArmorBulk(unit)`, `getArmorSpeed(unit)` | bulk share (0.20 = 20%), speed multiplier |
| `getEffectiveCombat(unit)` | skill less the bulk share, rounded, at least 1 |
| `damageArmor(unit, amount)` | wears the armor, returns what it took |
| `armorHit(unit, damage)` | the damage that gets through (what the patches call) |
| `armorStats(kit)`, `validateArmor()`, `armorChanged()` | the resolved numbers of a kit; a list of table errors; clear the cache after editing the tables |
| `armorLines(unit)` | the tooltip lines |

Nothing counts for a soldier whose `kitFor` is not one of ours (another mod's uniform) or outside a skirmish.
3FE: the kit is resolved through `threeFE.teamOf`, so the answer is the same in every team's view.

### Tooltip

`EZ.drawCard` (script_skirmish.lua) draws `Faction`, `Armor`, `Condition`, `Protection`, `Movement`, `Bulk`:
grey labels, white values; the condition turns amber under a third and red when broken. `lovec tools/armorPreview`
draws it (git-ignored `out/tooltips.png`).

### Balance check against the game

Damage per hit is `randNbr(weapon.damage)`, average half the number (AK-74: 85, so about 42). Soldiers have 100 HP
(Germans about 50). Walking speed is 85 minus the weapon's bulk (about 9 for a rifle).

| Family | Rifle hits to kill 100 HP (unarmored: 2.4) | Rifle hits to wear out | Walking speed (76 unarmored) | Hit chance lost (skill 45) |
|---|---|---|---|---|
| Bandit Jacket | 2.5 | 3.8 | 76 | 0% |
| Sunrise | 5.0 | 8.0 | 72 | 5% |
| CS-2 | 5.7 | 9.1 | 68 | 7% |
| Berill-5M | 7.9 | 12.6 | 65 | 12% |
| SKAT-9 | 10.8 | 17.2 | 57 | 20% |
| Exoskeleton | 15.9 | 25 | 46 | 0% |

`tests/armorstats` plays these out (Exo 15-17, SKAT-9 10-12, Berill 8, Sunrise 5 rifle hits to kill, armor still on).
Headshots (x3), violence and shotgun multipliers come after the armor line, so a headshot on an exoskeleton still
does about 19 (42 x 0.15 x 3): six headshots, and aimed fire is how you beat one.

Concerns to settle in play:
1. **Protection is high across the board** (Sunrise 52%) because the hit-count targets ask for it. Enemy
   Germans (about 50 HP) die in about half these hits. The exoskeleton (16 hits, 60% speed, no bulk) is the tank:
   if it dominates the SKAT-9 (11 hits, 75% speed, 20% bulk) in play, trim one of them or give it a cost later.
2. **Durability only shows with healing.** It outlasts a first life by design; a soldier who is medic-healed
   between fights will see it break.
3. **Bulk rounding:** a skill-6 German in a SKAT-9 goes to 5 (a skill 1-2 soldier is not hurt by small bulk).
4. **Slow means harder to retreat and flank,** for allies and enemies alike; the AI doesn't know.
5. Headshot, violence and shotgun multipliers come after the armor line: the armor wears by its share of the
   damage before them, not of the final damage.
6. Radiation and anomaly numbers are all 0 until those systems exist (the scientific suits should get real ones then).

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

## The Zone arsenal (0.4.0)

`script_guns.lua`: the Anomaly weapon list, 88 guns (the AA-12, OTs-12 Tiss and AK-9 are left out for now: no reference picture; the owner will look for them), one line each in `ARSENAL`. The Gauss rifle is not in it: it
comes separately.

| Kind | Guns |
|---|---|
| Pistols (16) | PM, PB, Fort-12, APS, GSh-18, Hi-Power, Beretta 92, M1911, P99, P220, USP, Glock 17, Desert Eagle, Gyurza, Five-seveN, MP-412 |
| SMGs (11) | Bizon, Kiparis, MP5, MP5SD, MP7, UMP-45, P90, Vityaz, PP-2000, Mini Uzi, Vector |
| Shotguns (13) | TOZ-34 and sawn-off, TOZ-66, Remington 870, Winchester 1300, Mossberg 590, SPAS-12, Saiga-12, Protecta, USAS-12, Benelli M4, KS-23, TOZ-106 |
| Rifles (32) | the AK family (AK-74/AKS-74/AK-74M/AKS-74U/AK-101/AK-105/AK-12/AKM/AKMS), AN-94, Groza, Val, 9A-91, Vikhr, SG 550, L85, LR-300, M4, M16, HK416, G36, F2000, FAMAS, Tavor, AUG, Galil, SCAR-L/H, FAL, SKS, Mosin, Lee-Enfield |
| Marksman / sniper (10) | SVD, SVDS, SVU, VSK-94, VSS, Mk 14 EBR, SV-98, Remington 700, L96A1, M98B |
| Machine guns (6) | PKM, PKP, RPK, RPK-74, M249, M60 |

- **Kinds:** `EZ.KINDS` gives each kind its numbers, its base game gun and its card word. A gun lists only what
  differs.
- **Base guns:** Russian rifles sit on the StG 44, Western rifles on the FG 42, older rifles on the SVT-40, Kar98
  and M1917, silenced guns on the silenced Sten, machine guns on the MG 34, BAR, MG 15 and M1919. Each gun plays its
  base gun's sound until it has its own.
- **Pictures (0.5.0):** every gun has its own side and top view, drawn in code by `script_gunPictures.lua` in the
  game's style: black outline, shaded metal and wood, 100x100, placed like the game's pictures.
  - `EZ.GUN_LOOKS` describes each gun by its parts: stock kind, receiver, magazine (curved, straight, drum, belt,
    helix, top, in the grip), handguard, gas tube, barrel, muzzle brake or silencer, scope, red dot or carry handle,
    bipod, pump and tube, double barrel, bullpup layout, and colours.
  - Family helpers (`ak`, `ar`, `bullpup`, `smg`, `pistol`, `pump`, `classic`, `sniper`, `mg`) fill in the usual
    parts.
  - Pictures are drawn on first use and cached.
  - **Measured outlines (since the owner's go, 2026-12-14):** a gun in `CUSTOM` is drawn from its own outline,
    measured on a reference picture and placed in units along the gun. The `measured()` helpers place parts:
    polygons, holes, magazines, raked grips and trigger guards. `measuredAK()` builds any Kalashnikov from a
    table of measurements. Real lengths are scaled at 0.7 units per cm (M16A2 = 70).
    - Done, batch 1: M16A2, M4, AK-74, AK-74M, AKM, AKS-74U, SVD, Remington 870, TOZ-34, P90, PP-2000, Vector.
    - Done, batch 2: AKS-74, AK-101, AK-105, AK-12, AKMS, AN-94, RPK, RPK-74, Saiga-12, Vityaz, Bizon, 9A-91,
      SR-3M, AS Val, VSS, VSK-94.
    - Done, batch 3: HK416, LR-300, SG 550, G36, SCAR-L, SCAR-H, FAL, Galil, Mk 14, AUG, FAMAS, F2000, Tavor,
      L85A2, Groza, SVU. SCAR-H, Galil and Tavor have no reference picture: they are built from the closest
      measured relative and the real gun's layout.
    - Done, batch 4 (2026-12-15): all 16 pistols and revolver, then Kiparis, MP5, MP5SD, MP7, UMP-45, Mini Uzi.
      Pistols come from one parametric builder, `pistolM()`, with a table of measurements per gun (slide, frame,
      trigger guard, grip, light, suppressor), drawn at 1.6x and ending at x 77 so they match the size of the
      game's own `side_pistol` (27 wide, 18 tall). `measured()` takes a scale for that.
    - Done, batch 5 (2026-12-15): the shotguns (TOZ-34 and TOZ-66 sawn-offs, Winchester 1300, Mossberg 590, TOZ-106,
      KS-23, SPAS-12, Benelli M1014, Protecta, USAS-12), SKS, Mosin, Lee-Enfield, SVDS, SV-98, Remington 700,
      L96, M98B, PKM, PKP, M249, M60. The Lee-Enfield has no reference picture: it follows the real gun and
      the closest measured relative. **Every one of the 88 guns now has its
      own outline.**
    - Pistols, second pass (owner, 2026-12-15): each has its own slide, frame and grip outline read off a unit grid
      (slide length and height, short or full dust cover, hammer and spur shapes, squared or round guard, finger
      grooves), an open trigger-guard loop, and what sets it apart: the PB's plum suppressor, the USP's and
      Five-seveN's lights, the wood grips of the PM, APS, PB and Colt, the Walther's olive frame, the Deagle's chrome
      wedge and rail, the revolver's cylinder and rubber grip. Drawn 2.6x (the game's own pistol is 27 x 18 px and
      looked small next to the rest), every corner rounded and the back strap given its swell.
    - P90 redrawn (owner, 2026-12-15) from column measurements: one body outline with the finger hole, thumbhole,
      belly notch and front hook, the rail bridge over the amber magazine strip, the flat rear slab and butt plate.
    - Reworked with their working parts (owner, 2026-12-15): PKM, PKP, M60, M249 and the M98B. Measured on a
      gridded 6x enlargement of the reference (units every 5): feed cover and hinge, ejection port, belt slot, ammo
      box and latch, gas block and tube, vented shrouds, bipod and its collar, sights (the caged PKM post, the PKP
      carry handle, the M60 A-frame and leaf, the M249 ring post and rear-sight hole), trigger group, thumbhole
      stocks, the Barrett's rails, magazine well, skeleton stock, monopod and scope mounts.
    - Reworked the same way: SCAR-L and SCAR-H (full top rail, black quad rail with vent dots, tan strip and V
      grip, folding front sight, hinge block, stock slot and ribs), LR-300 (quad rail with teeth, A-frame, carry
      handle with its window, solid telescoping stock; the old skeleton hole was wrong) and 9A-91 (ribbed housing,
      ejection port and charging slot, ribbed magazine, open guard, tapering folding stock).
    - Shotguns rebuilt (owner, 2026-12-15): every part now runs into its neighbour (stocks start inside the
      receiver, grips under it, a dark backing fills the gap between barrel and magazine tube), the round drums of
      the Protecta and USAS-12 (blocks, not circles), rail teeth and vents. The dark palettes have a brighter lit edge so adjacent
      dark parts read apart; `gunmetal` and `mahogany` are new, and the greys stay neutral (a blue cast looked toy-like).
    - Comparison sheets (reference left, ours right, git-ignored): `lovec tools/gunPreview --sheet <folder of
      mirrored references> <name> <tag>...` writes `out/<name>.png` (`batch4_a/b`, `batch5_a/b/c`, `rework1`).
    - Rule: draw what the reference shows, no extra scopes or parts (owner, 2026-12-14). The sniper rifles keep the
      scopes their references show.
    - Kept the real gun where the reference differs: the AKS-74 keeps its folding stock (the reference shows a
      fixed wood stock). The VSS and VSK-94 have no scope, like their references (owner, 2026-12-14).
    - New palettes for what the references show: `walnut` (TOZ shotguns, KS-23, Remington 700), `teal` (SV-98),
      `sand` (M249).
    - The top views still come from `EZ.GUN_LOOKS` (the family templates).
  - Shading follows each part's outline: lit top edges, shadowed undersides, wood grain and worn-metal speckle.
  - Preview: `lovec tools/gunPreview` writes `tools/gunPreview/out/guns.png`. It is git-ignored, because its first
    rows are the game's own guns for comparison.
- **Card text:** "AK-74M, 5.45x39 mm assault rifle."
- **Shotguns:** they set `weapon.ezShotgun`, and qm.toml's `ez-shotguns` patch gives that flag the game's shotgun
  rules: +50/+25 to hit under 200/300 px, double damage under 200 px. The game's own shotgun is traded too now.
- **Not in the list:** launchers (RPG-7, RG-6, M79, GP-25). The game's AT men use their own weapons, so launchers
  aren't guns here.
- **Who carries what:** `EZ.ARMS` gives each faction a list per kind (rifle, smg, lmg, sniper, shotgun):
  - Loners: Kalashnikovs, hunting guns, Mosins;
  - Duty: modern Russian rifles and the PKP;
  - Freedom: Western rifles;
  - Military: service AKs;
  - Bandits: old AKs, sawn-offs and pistols;
  - Ecologists: light guns;
  - Mercenaries: NATO kit;
  - Monolith: a mix, heavy on snipers.

  Pistols turn up in the SMG lists. Every gun is carried by someone, and the test checks it.
- **The trade:** in Zone Skirmish every soldier who isn't the player's trades his gun once, at his first turn, for
  one of the same kind.
- **Never traded:** guns whose behaviour the game ties to their tag: slam-fire shotgun, silenced Sten, IR StG 44, AT
  rifles.
- **The player's men** keep the game's guns and gun menu.

## Duty suit slots (0.3.0)

`ezDutyBerill`, `ezDutyBulat` and `ezDutyExo` are registered and worn by Duty camps (rotation in
`script_spawn.lua`). Duty's Bulat uses the PSZ-9d reference with ribbed shoulder plates, four pouches,
red tabs and knee bands. IBAz has its own hood, front respirator, raised collar and long vest.
Use `lovec tests/armor dutyvests` for both or `lovec tests/armor dutysuits` for the full Duty lineup.

- `berillSkins.ezDutyBerill`;
- `bulatSkins.ezDutyBulat` and `ibazSkins.ezIBAz` for the separate heavy suit designs
- `exoSkins.ezDutyExo`;
- plus each one's `register(...)` line, which sets the cloth, highlight, fold and armband tape.

The Berill's trousers, pouches and camo are also in its palette.

## Checks

- `lovec tests/emission`: schedule, sirens, pause, blast (who dies, who is spared), next schedule, option, reset.
- `lovec tests/guns`: the game's own `weaponCreator` (read from vanilla-src) with the Zone guns: numbers, base,
  pictures, kinds and the trade.
- `lovec tests/armorstats`: the balance table (every kit has a valid family, powered frames have no bulk and are the
  slowest), damage reduction, durability and breaking, bulk, speed, the save round trip, outfit changes, no effect
  outside a skirmish, and the tooltip text. It also parses the armor patches from the real qm.toml, applies them to the
  vanilla source (checks the match counts and that the files still compile) and runs each payload as the game would.
- `lovec tests/factions` exercises the menu, camp hooks, relations, tooltip, resume and reset with 3FE.
- `lovec tests/armor` renders all supported poses with the bundled engine. Add `home` to load the sibling
  Modular Soldiers repo too. The optional `preview` argument prints a base64 PNG contact sheet to stdout.
  Use `sunrise`, `duty`, `scientific`, `exo` or `cs1` for six close-ups or `skins` for the four Sunrise variants at two scales.
  Use `wardrobe` to compare both Bandits, three Clear Sky suits and the Monolith battery update.
  Use `military` to compare all four Military kits, or `berill` and `skat9` for individual close-ups.
  Use `freedom`, `eco` or `clearsky` for faction lineups, `cs3b` for six CS-3b poses and `showcase` for all 40 kits.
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
