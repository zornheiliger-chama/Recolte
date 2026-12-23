# Récolte · Gathering Alerts

**WoW Forever 1.60.1 · Interface 16001 · By Chamalla · Version 0.4.1 beta**

[Documentation française](README.md)

Récolte displays an upper-screen gathering banner with the resource name, icon, sound and a direction arrow when position data is available.

**Required: install BOTH [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2) AND [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data), using their Forever versions, then import herb and ore data through `/gathermate`. Installing the database module does not import it. Dependencies are not bundled.**

## Downloads

| Edition | Installable addon | Guide |
| --- | --- | --- |
| English | [English ZIP](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.4.1-beta/Recolte_v0.4.1_EN_beta.zip) | [English guide](docs/Recolte_Documentation_v0.4.1_EN_beta.md) |
| French | [French ZIP](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.4.1-beta/Recolte_v0.4.1_FR_beta.zip) | [Guide FR](docs/Recolte_Documentation_v0.4.1_FR_beta.md) |

[Release and files](https://github.com/zornheiliger-chama/Recolte/releases/tag/v0.4.1-beta). Install one edition: both use the same **Recolte** folder and saved settings. The edition fixes the interface language; resource names supplied by GatherMate2 follow its language. The source checkout follows the game client's language automatically.

## Changes

- **Options close fix**: the X closes the entire window from General and Session report. Small-screen scaling applies to the whole window.

- **General** and **Session report** tabs; `/recolte session` opens the report directly.
- Actually harvested items aggregated by resource and category: quantities, recorded unit prices, gross estimates and linked recipes.
- Select a resource to view this character's learned recipes, direct or through learned intermediates, and crafts covered by bag contents.
- Optional **read-only Atelier integration**: synchronize professions and scan the AH in Atelier. Recording works independently; missing prices remain unknown.
- `/reload` retains the report; a fresh login starts a new session. Pause/resume and confirmed reset controls are available independently of alerts.

- **Skill-gain tooltip to the right of its badge**, with a gap, leaving the close and pause controls unobscured.
- **Wider Gain and Next controls**, with more text padding. Banner height is adjusted to preserve the gap between them; the resource name and distance reserve their required space automatically.

- Optional **“Only show skill-up resources”**, off by default: only orange, yellow or green resources appear in alerts and Next. Gray, capped, inaccessible and unknown-gain resources are hidden. GatherMate2 markers are unchanged.
- A target that becomes gray or reaches its trained cap disappears before the minimum duration. Turning the filter off permits no-gain resources again. Fictional previews still show all four colours.
- **Next tooltip below its button**, a slightly taller banner, more button spacing and a raised distance line.

- **Progression first: orange → yellow → green → gray**, based on the character's current Mining or Herbalism rank. Next uses the same order.
- A coloured **“+1 possible”** badge shows estimated difficulty and current rank, for example **“Yellow · 150/225”**. Gray shows **“No skill gain”**; caps and inaccessible resources have explicit messages.
- The resource name keeps its item-quality colour. Badge colour conveys skill progression, a separate property.
- Progression also precedes short-range confirmation: an orange known location can replace a green live resource. At equal progression, live confirmation, material quality and distance break ties.
- Skill gains, learning and cap changes refresh the display without reloading. Gathering bonuses affect access; progression is estimated from base rank.
- Too-difficult resources, unlearned professions and unknown thresholds never receive an invented gain estimate. A reached profession cap ranks with no-gain resources.

The HD banner, skins, arrow, Next, close, eye, larger live confirmations and gentle pulse remain. Arrival handoff at 10 m and combat, instance and flight pauses are preserved.

**These are estimates from known thresholds, with no guaranteed point or percentage.** `/recolte test`, then Next, cycles through four fictional colour examples.

## Session report

The menu now has **General**, retaining all existing settings, and **Session report**. Open the report directly with `/recolte session` or `/recolte rapport`.

Each actually looted item has one aggregated row: icon, **Mining / Herbalism** category, cumulative quantity, recorded AH unit price, estimated gross value and linked recipe count. Bonus stones and gems are included under their harvest category. Resources are paginated; click a row to inspect recipes below.

Recording correlates a successful gathering spell, loot source objects and the player's actual receipt messages. Detection or opening loot alone does not count. Existing bags, purchases, trades, crafted outputs and creature loot are excluded. Unavailable source or receipt data is not guessed. This correlation needs live Forever validation, especially auto-loot and full bags.

A session starts automatically on login. `/reload` preserves quantities; a fresh login starts a new report for the character. Recording is independent of alerts and the skill-up filter, so an actually harvested gray resource still counts. **Pause recording** suspends counting and the timer; **Resume** continues it. **New session**, confirmed within five seconds, clears only this report. Inventory is never modified. Characters have separate reports; there is no multi-session history.

### Atelier prices and learned recipes

**Atelier is optional for recording** and required for this report's price/recipe enrichment. Enable it, open each profession to synchronize learned recipes, and scan the AH in Atelier. Récolte reads schema-1 `AtelierDB` without writing it, starting AH requests or crafting. Atelier's private demo data is not used.

Prices use the current region/realm/faction market: an Atelier manual sell override when present, otherwise the lowest usable recorded unit listing. Hover a row for source, age and partial-snapshot status. A missing quote stays **Unknown** and is excluded from the valued subtotal. Coverage is explicit, for example 4/6 types priced. Values are gross estimates, excluding fees, deposits, market changes and actual sales; they are not profit promises.

Only this character's synchronized recipes for currently learned professions are considered, excluding recipes Atelier marks unsupported. Links can be direct or follow learned intermediates, such as ore → bar → engineering item. Graph depth and work are bounded to preserve responsiveness; an empty list does not prove that no unsynchronized recipe exists.

Each recipe shows name, profession and how many crafts its direct components in the character's bags cover. Bank contents are excluded and counts are independent, not cumulative alternatives. **Via intermediate** identifies a transformation still required; **Components missing** identifies missing direct inputs. Hover for ingredients, minimum output and recorded output unit price when known. Tools, stations, cooldowns and special requirements still need checking. This report does not calculate craft costs or profits.

Visible figures refresh every second; recipe links are reread at most every five seconds. Item names resolve when the client loads them.

## Control panel

| Setting | Range or choices |
| --- | --- |
| Banner skin | Sober, Alliance, Horde |
| Known location radius | Slider, 20–200 m, default 80 m |
| Minimum banner duration | Slider, 2–60 s, default 6 s, except arrival or a higher-priority target |
| Maintain nearby target | On / off, initially on, until arrival or loss of proximity |
| Banner size | Slider, 60–160%, default 100% |
| Herbs and ore | Independent toggles |
| Only show skill-up resources | Off by default; when enabled, orange, yellow and green only |
| Alerts in combat, instances and flight | Independent toggles, initially paused |

Sound, icon, direction arrow, GatherMate2 filters, tracking linkage, cooldown and banner position are also configurable. Primary material quality is secondary to skill progression and source confidence. It does not use auction value or possible rare bonus loot.

## Installation

1. Install and enable **both dependencies**, then import Forever gathering data in GatherMate2.
2. Download the named **English or French ZIP**. GitHub's automatic “Source code” archives contain the development project.
3. Close WoW and copy only the **Recolte** folder into `World of Warcraft/_forever_/Interface/AddOns/`, replacing the previous folder.
4. Restart WoW, open `/recolte` and select **Test alert**.
5. For experimental native interaction detection, select **Enable proximity** outside combat. **Restore interaction** restores previous preferences that have not subsequently changed.

Saved settings survive updates and switching editions.

## Controls

| Action | Result |
| --- | --- |
| Minimap or eye: left click | Enable / pause Récolte |
| Minimap or eye: right click | Open settings |
| Minimap: drag | Move the button |
| Next | Immediately select another eligible nearby location |
| Close button | Dismiss only the current notification |
| `/recolte` or `/rcl` | Control panel |
| `/recolte test` | Fictional preview |
| `/recolte move` | Move / lock banner |
| `/recolte on` / `/recolte off` | Enable / pause |
| `/recolte diag` | Diagnostics |

## What the banner means

**Known location nearby** is a recorded or imported GatherMate2 position. It does not confirm that a resource is currently present.

**Resource detected nearby** is a native interaction target currently identifiable as a herb or ore object. Range depends on terrain and the information exposed by the client. This mode is experimental.

Récolte does not read native yellow minimap dots. The arrow and 10 m arrival check require usable position data. If a live resource's position is unavailable, no distance is invented: its banner stops being maintained when that native target is lost or when manually dismissed. Distances are horizontal and do not account for paths or floors.

Scanning is requested every **0.10 s**, with at least **0.35 s** between known-location alerts. This does not guarantee resource-spawn detection within those intervals. An explicit Next click requests an immediate scan and bypasses only notification timing, while respecting filters and pauses.

## Development and validation

**610 functional checks** pass in French and English using simulated widgets and game APIs, including a pass with GatherMate2 1.52.8's actual iterator code. Packaged editions are also checked with the opposite client language. See [VALIDATION.md](VALIDATION.md).

```sh
lua tests/run.lua
python3 scripts/build_release.py
```

See the [full guide](docs/Recolte_Documentation_v0.4.1_EN_beta.md) for limitations and in-game checks. Récolte is independent from Atelier. Third-party code and data are not redistributed. The addon does not gather, click, move your character or initiate interactions for you.
