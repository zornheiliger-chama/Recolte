# Récolte for Taurens

Experimental development branch `feature/recolte-for-taurens`, based on Récolte 0.6.2 beta. **0.1.0 development preview on a dedicated branch, with no official release or CurseForge publication.** Target: WoW Forever 1.60.1 / Interface 16001. By Chamalla.

[Français](README.md)

A recorded-herb-location radar for **Tauren characters without Herbalism**. GatherMate2 positions produce a banner, sound and direction arrow. The nearest eligible record comes first; there is no rarity or profession-progression ranking.

One settings panel controls activation, sound, radius (20–200 m), banner duration (2–60 s), size (60–160%) and flight pause, with preview and banner-position controls. A fixed Tauren theme replaces the faction selector. Next, dismiss, minimap and eye controls remain. Alerts pause in combat, instances and death. Other races and characters with Herbalism are excluded; unreadable profile information suspends tracking.

Session recording, recipes, ore, skill-gain indicators, native interaction detection and resource-world effects are not part of this edition. The addon has its own `RecolteTaurens` folder, `RecolteTaurensDB` settings and `/recoltetaurens` / `/rct` commands, allowing the original addon to remain installed.

## Required data and installation

Install both [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2) and [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data), using Forever versions. **Manually import herbs through `/gathermate`.** Database installation alone does not import it. Dependencies are not bundled.

Build using `python3 scripts/build_taurens.py`, or copy only `RecolteTaurens` into `_forever_/Interface/AddOns/`. Restart the game. Open `/rct` and select Test alert. The preview uses a fictional Black Lotus; test actual tracking on a Tauren without Herbalism. The client language selects French or English automatically.

GatherMate2's profession and display filters are bypassed for herb reads without changing its settings. Native herb tracking is not needed. No tracking preferences or interaction CVars are written.

**A known location is not confirmation of a spawned or cultivatable herb.** Check actual presence in game; the game validates racial use and gathering. Récolte for Taurens never reads native yellow dots, casts spells, moves or gathers for the player. Directions use horizontal map coordinates, not pathfinding. Racial cooldown does not gate these alerts.

## Visual concepts

Three generated design proposals are available in [assets/taurens/concepts](assets/taurens/concepts): Mulgore, Earth Mother and Guardians of the Plains. These are illustrated UI concepts, not game screenshots. **Guardians of the Plains (03) is the selected design.** The settings window, banner and compass use original painted textures derived from it, with a separate ivory direction arrow. Text and controls are drawn by the game. Native appearance still requires an in-game check.

[Validation](VALIDATION.md) · [Graphic brief](docs/DIRECTION_GRAPHIQUE.md)

[Installable preview ZIP](downloads/Recolte_for_Taurens_0.1.0-taurens-alpha_preview.zip). Only the RecolteTaurens folder is packaged. Original Recolte sources remain in the repository as a reference. Main and official releases are unchanged.
