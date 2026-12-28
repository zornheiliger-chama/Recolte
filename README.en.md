# Récolte · Gathering Alerts

**WoW Forever 1.60.1 · Interface 16001 · By Chamalla · Version 0.6.2 beta**

[Documentation française](README.md)

Récolte displays an upper-screen gathering banner with the resource name, icon, sound and a direction arrow when position data is available.

**Required: install BOTH [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2) AND [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data), using their Forever versions, then import herb and ore data through `/gathermate`. Installing the database module does not import it. Dependencies are not bundled.**

## Downloads

| Edition | Installable addon | Guide |
| --- | --- | --- |
| English | [English ZIP](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.6.2-beta/Recolte_v0.6.2_EN_beta.zip) | [English guide](docs/Recolte_Documentation_v0.6.2_EN_beta.md) |
| French | [French ZIP](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.6.2-beta/Recolte_v0.6.2_FR_beta.zip) | [Guide FR](docs/Recolte_Documentation_v0.6.2_FR_beta.md) |

[Release and files](https://github.com/zornheiliger-chama/Recolte/releases/tag/v0.6.2-beta). Install one edition: both use the same **Recolte** folder and saved settings. The edition fixes the interface language; resource names supplied by GatherMate2 follow its language. The source checkout follows the game client's language automatically.

## Changes

Sound choices use the short labels **Sound 1**, **Sound 2** and **Sound 3** to fit their buttons. The associated sounds and existing saved choice are preserved.

The report and craft suggestions now work independently. Harvested resources link to your other profession's learned recipes, remembered when its native window opens. Auction pricing and the Atelier integration have been removed. The three remaining columns retain sorting.

| Promotional posters | Français | English |
| --- | --- | --- |
| General | [PNG FR](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.6.2-beta/Recolte_Plaquette_FR.png) | [PNG EN](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.6.2-beta/Recolte_Plaquette_EN.png) |
| Horde | [PNG FR](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.6.2-beta/Recolte_Plaquette_Horde_FR.png) | [PNG EN](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.6.2-beta/Recolte_Plaquette_Horde_EN.png) |

## Session report

The **General** and **Session report** tabs remain. Open the report with `/recolte session`. Each actually looted item is aggregated with icon, **Mining / Herbalism** category, quantity and linked learned recipes. Bonus harvest items are included.

Recording correlates a successful gathering spell, loot object sources and actual self-loot messages. Detecting a location or merely opening loot does not count. Existing bags, purchases, trades, crafted outputs and creature loot are excluded. This correlation still needs live Forever validation, especially auto-loot and full bags.

A session starts on login. `/reload` preserves quantities; a fresh login starts a new report for that character. Recording remains independent of alerts and the progression filter. **Pause recording** suspends counting and its timer; **Resume** continues. **New session**, confirmed within five seconds, clears only the report.

### Sorting

The three clickable columns are **Resource / category**, **Qty** and **Linked recipes**. First clicks sort names ascending and numbers descending; another click reverses direction. Sorting is global before pagination, with an active arrow and deterministic ties. Unknown recipe counts stay last in either direction. Category remains under the name; the first header sorts by name.

Refreshes and tab changes retain the chosen sort until logout. Changing sort returns to page one while preserving the selected resource and recipe details.

### Crafts in your other profession

**Récolte remembers this character's own learned recipes.** Open each native crafting profession, plus **Smelting** for ore transformations, then return to the report. Reading starts automatically; **Read open profession** requests another read. No other crafting addon is required.

Select a harvested resource to see learned recipes using it directly or through a known intermediate, for example **ore → bar → engineering item**. Both primary professions and learned secondary crafting professions, such as Cooking, are considered. Only professions currently learned by this character are used; unlearning one removes its recipes from suggestions.

Recipes are stored per character in Récolte's own saved data and survive relogging. Open a profession again after learning new recipes. Native recipe lists can be filtered: filtered captures remain explicitly partial, preserve earlier remembered recipes and never change game filters. If no match is found without complete coverage, the count remains **Unknown**, not zero. An empty loading list cannot erase a valid snapshot.

Supported recipes produce an item and use fixed mandatory components. Variable reagent choices, currency inputs, multiple qualities and recipes without an output item are excluded. An empty result therefore does not prove that no possible recipe exists. Intermediate searches have bounded depth and work.

Each recipe displays its profession and how many crafts its **direct components in bags** cover. This uses all of the character's bags, not only this session's harvest; bank contents are excluded and counts are independent rather than cumulative. **Via intermediate** identifies a transformation still required; **Components missing** identifies missing direct inputs. Hover for ingredients and minimum output. Tools, stations, cooldowns and special requirements still need checking. Récolte never initiates crafting.

Price and financial estimate columns have been removed. Visible data refresh every second; recipe lists invalidate after profession reads and skill changes. Native reads use batches of 25 recipes to keep gathering alerts responsive.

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

## Nine visual effects on the resource

The new **Visual effects** tab adds nine animations on the herb or ore actually selected by native interaction: **Living halo**, **Spiral sparks**, **Runic seal**, **Light beam**, **Beacon**, **Orbits**, **Vortex**, **Spark fountain** and **Ripples**.

Herbs glow green and ore glows amber, with pale cores and coloured bloom. A grid of nine static thumbnails is paired with one large animated preview. Herbs/Ore buttons switch preview category; detection filters remain in General.

| Visual setting | Range | Default |
| --- | --- | --- |
| Effect size | 50–200% | 100% |
| Light intensity | 50–300% | 180% |
| Opacity | 10–100% | 65% |
| Speed | 0.5–2 | 1 |
| Vertical offset | -100 to +100 px | -30 px |

Open `/recolte effects`, select a style, then use **Repair world effect** outside combat to prepare native proximity and anchoring if needed. A working setup remains valid. Scanning never changes game preferences automatically. Separate restore buttons retain the original preferences and preserve later player changes.

One actual interaction target carries the effect at short range. It stays attached after the banner closes and disappears when the target or its visible native anchor is lost. Historical GatherMate2 points never draw these world effects. Existing category, progression, combat, instance, flight and death filters remain respected.

Recognized resources use the same canonical name at all distances. Existing style, size, opacity, speed and offset preferences remain intact.

![Nine visual effects in Récolte](assets/previews/Recolte_Effets_Visuels.png)

*Outside-game rendering made from actual addon textures and poses, using illustrative resource silhouettes. World anchoring was confirmed in game; appearance remains adjustable for your graphics settings and preferences.*

## What the banner means

**Known location nearby** is a recorded or imported GatherMate2 position. It does not confirm that a resource is currently present.

**Resource detected nearby** is a native interaction target currently identifiable as a herb or ore object. Range depends on terrain and the information exposed by the client. This mode is experimental.

Récolte does not read native yellow minimap dots. The arrow and 10 m arrival check require usable position data. If a live resource's position is unavailable, no distance is invented: its banner stops being maintained when that native target is lost or when manually dismissed. Distances are horizontal and do not account for paths or floors.

Scanning is requested every **0.10 s**, with at least **0.35 s** between known-location alerts. This does not guarantee resource-spawn detection within those intervals. An explicit Next click requests an immediate scan and bypasses only notification timing, while respecting filters and pauses.

## Development and validation

**697 functional checks** pass in French and English using simulated widgets and game APIs, including a pass with GatherMate2 1.52.8's actual iterator code. Packaged editions are also checked with the opposite client language. See [VALIDATION.md](VALIDATION.md).

```sh
lua tests/run.lua
python3 scripts/build_release.py
```

See the [full guide](docs/Recolte_Documentation_v0.6.2_EN_beta.md) for limitations and in-game checks. Third-party code and data are not redistributed. The addon does not gather, click, move your character or initiate interactions for you.
