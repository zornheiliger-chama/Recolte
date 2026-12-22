# Récolte · Gathering Alerts

**WoW Forever 1.60.1 · Interface 16001 · By Chamalla · Version 0.2.4 beta**

[Documentation française](README.md)

Récolte displays an upper-screen gathering banner with the resource name, icon, sound and a direction arrow when position data is available.

**Required: install BOTH [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2) AND [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data), using their Forever versions, then import herb and ore data through `/gathermate`. Installing the database module does not import it. Dependencies are not bundled.**

## Downloads

| Edition | Installable addon | Guide |
| --- | --- | --- |
| English | [English ZIP](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.2.4-beta/Recolte_v0.2.4_EN_beta.zip) | [English guide](docs/Recolte_Documentation_v0.2.4_EN_beta.md) |
| French | [French ZIP](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.2.4-beta/Recolte_v0.2.4_FR_beta.zip) | [Guide FR](docs/Recolte_Documentation_v0.2.4_FR_beta.md) |

[Release and files](https://github.com/zornheiliger-chama/Recolte/releases/tag/v0.2.4-beta). Install one edition: both use the same **Recolte** folder and saved settings. The edition fixes the interface language; resource names supplied by GatherMate2 follow its language. The source checkout follows the game client's language automatically.

## Changes

- **Quality before distance**: uncommon herbs and ores before common ones, then the nearest location at the same quality. Black Lotus therefore precedes Dreamfoil. Next respects this order.
- A higher-quality known location can replace a lower-quality maintained route. Confirmed live resources retain priority.
- **Approved graphic style**: gold-framed faction banner, quality-coloured name, filled needle and compass using high-resolution transparent, filtered textures.
- **Automatic flight pause**: no resource alerts or scans during taxi travel or detectable flying states; monitoring resumes on landing.

- **Next** on the banner immediately skips a point whose marker you cannot see on your minimap. Skipped targets stay handled for this approach; with no alternative, the banner closes and chat gives feedback.
- A **compass medallion centred below the banner**, with a clean rim and a filled needle, follows its scale and visibility.
- **Alliance / Horde / Sober** skins apply to the banner, buttons and compass, including faction background and emblem.
- **Larger short-range confirmations** gently pulse on a 1.8-second cycle without replaying the sound. Predictions stay steady.

- At approximately **10 metres**, the current location is considered reached. Its banner closes and another nearby target can take over on the next scan, even before the minimum display time.
- Each handoff selects from the current snapshot. Out-of-range or filtered locations cannot remain in a stale queue.
- Reached locations stay suppressed until you move beyond **18 metres** and the repeat cooldown has elapsed.
- Other known-location replacements of equal or lower quality respect the minimum display time. A newly detected real resource remains higher priority.
- Open the control panel with **right click on the minimap button** or `/recolte`.

## Control panel

| Setting | Range or choices |
| --- | --- |
| Banner skin | Sober, Alliance, Horde |
| Known location radius | Slider, 20–200 m, default 80 m |
| Minimum banner duration | Slider, 2–60 s, default 6 s, except arrival or higher-priority live detection |
| Maintain nearby target | On / off, initially on, until arrival or loss of proximity |
| Banner size | Slider, 60–160%, default 100% |
| Herbs and ore | Independent toggles |
| Alerts in combat, instances and flight | Independent toggles, initially paused |

Sound, icon, direction arrow, GatherMate2 filters, tracking linkage, cooldown and banner position are also configurable. Quality refers to the primary material, not auction value or possible rare bonus loot; unrecognised locations retain neutral priority.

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

**410 functional checks** pass in French and English using simulated widgets and game APIs, including a pass with GatherMate2 1.52.8's actual iterator code. Packaged editions are also checked with the opposite client language. See [VALIDATION.md](VALIDATION.md).

```sh
lua tests/run.lua
python3 scripts/build_release.py
```

See the [full guide](docs/Recolte_Documentation_v0.2.4_EN_beta.md) for limitations and in-game checks. Récolte is independent from Atelier. Third-party code and data are not redistributed. The addon does not gather, click, move your character or initiate interactions for you.
