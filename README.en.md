# Récolte for Taurens

A herb-location radar for **Tauren without Herbalism**, targeting WoW Forever 1.60.1 / Interface 16001. **0.2.0 alpha preview**, on the dedicated `feature/recolte-for-taurens` branch.

[Français](README.md)

GatherMate2 records produce a banner, sound and direction arrow when a known herb location is nearby. The nearest location comes first, without rarity or skill-gain ranking. Check actual presence in game.

## Downloads

- [Automatic French / English edition](downloads/Recolte_for_Taurens_0.2.0-taurens-alpha_preview.zip): French on frFR clients, English otherwise.
- [English edition](downloads/Recolte_for_Taurens_0.2.0-taurens-alpha_EN_preview.zip): always uses English.

Install **one edition only**. Both contain the same `RecolteTaurens` folder and use the same settings. Replace the old folder under `_forever_/Interface/AddOns/` and restart the game.

## Settings

The fixed **Guardians of the Plains** theme uses carved wooden totems, leather, feathers and turquoise. Text and buttons stay inside the central leather area, clear of the decorative frame.

| Tab | Controls |
| --- | --- |
| General | Enable tracker, sound 1/2/3, arrow, combat/instance/flight pauses, banner size 60–160%, move, lock, reset position and preview |
| Detection | Radius 20–200 m, polling interval 0.05–1 s, banner duration 2–60 s, same-location cooldown 30–600 s, arrival distance 3–20 m, retain nearby target and collection pause |
| Plant effects | Nine styles, animated preview, size, intensity, opacity, speed, vertical offset and reset |

Drag the settings background to move its window. Use **Move banner** to position the separate alert, then lock it. **Next** skips the current point; the cross dismisses it. The eye and minimap button toggle the tracker.

## Collection pause

Click **Collected** to pause all alerts and world effects for **15 minutes**. This option is enabled by default. General shows the countdown and **Resume now**. The timer survives `/reload` and reconnects, and tracking resumes automatically when it expires.

At arrival, the banner grants another configured banner duration to press Collected. The keep-visible option can retain it while the point remains nearby. Disabling collection pause restores immediate arrival dismissal. Clicking Collected in the fictional preview does not start a timer.

The timer starts from the player's confirmation. It does not read the racial spell's actual cooldown, cast spells or gather automatically.

## Effects on real herbs

Living halo, spiral sparks, runic seal, light beam, beacon, orbits, vortex, spark fountain and ripples are available.

In **Plant effects**, select a style and click **Repair world effect** outside combat. This explicitly configures native interaction and nameplate preferences, saving their original values. **Restore game settings** restores values that have not subsequently been changed by the player. Ordinary scanning never writes game preferences.

An effect follows **one real native herb interaction target**, independently of banner duration. Herbalism tracking is not required. Availability and precise positioning depend on the client's native APIs and anchor. Historical GatherMate coordinates never become world overlays. A missing anchor is explained in the panel; known-location banners remain available.

## Required data

Install both **[GatherMate2](https://www.curseforge.com/wow/addons/gathermate2)** and **[GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data)** for Forever, then **manually import herbs through `/gathermate`**. Dependencies are not bundled. Herb reads bypass GatherMate profession/display filters without modifying its settings or native tracking.

**A known location does not confirm a spawned or cultivatable herb.** The game validates racial use. The arrow shows horizontal map direction, not a path.

## Commands and scope

`/rct` or `/recoltetaurens` opens options. `/rct test`, `/rct move`, `/rct effects`, `/rct on`, `/rct off` and `/rct diag` are available. Minimap left click toggles tracking; right click opens settings.

Tracking pauses for other races, Tauren with Herbalism, unreadable profiles and death. No ore, session report, recipes or profession progression. Dedicated `RecolteTaurensDB` variables and commands are separate from the standard edition. Native interaction preferences remain shared game settings.

Packages contain only `RecolteTaurens`; original `Recolte` sources remain as a reference. Main and official releases are unchanged. Build with `python3 scripts/build_taurens.py`. [Validation and in-game checklist](VALIDATION.md).

Created and maintained by **Chamalla · Chamadon**.
