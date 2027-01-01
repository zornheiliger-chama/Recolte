# Validation · Récolte for Taurens 0.2.0 alpha

1 January 2027. Dedicated branch: `feature/recolte-for-taurens`. Target: WoW Forever 1.60.1 / Interface 16001.

## Automated checks

- Lua 5.1 syntax validation of all shipped modules.
- 746 assertions with simulated game APIs in French.
- 746 assertions with simulated game APIs in English.
- The same suite runs against each extracted installable package, including the forced-English edition on a French client fixture.
- Archive integrity, exact file bytes, 36 shipped files, TOC load order and all 20 required textures checked during the build.

These are configurations of one suite, not additive totals. The 0.2.0 checks use the standalone GatherMate iterator fixture. Earlier 0.1.0 checks against GatherMate2 1.52.8 do not establish native in-game validation for 0.2.0.

Coverage includes Tauren eligibility, Herbalism exclusion, incomplete profiles, isolated settings and commands, nearest-first selection, GatherMate profession-filter bypass, missing/imported data, arrival/next/dismiss behaviour, stationary anti-spam, direction geometry, three settings tabs, slider persistence, actual scanner interval, banner movement/size/reset, central text bounds, closure from the effects tab, nine distinct animated effects and their intensity, native herb/ore/NPC/chest classification, forbidden and hidden anchors, race/combat pauses, independent effect visibility, explicit transactional CVar setup and rollback, preservation of later player changes, and isolated CVar backups.

The menu layout was also inspected using an outside-game rendering of the actual simulated widget coordinates over the production frame artwork. This checks decorative margins, not native WoW font metrics or world-effect alignment.

The 15-minute collection pause is checked for its initial duration, countdown, saved-state reinitialization, automatic expiration, new alert after expiration, manual resume, optional disabling, effect suspension and harmless preview button. Arrival grants a fresh banner duration for confirming Collected.

```sh
lua tests/taurens_run.lua
RECOLTE_TEST_LOCALE=enUS lua tests/taurens_run.lua
python3 scripts/build_taurens.py
RECOLTE_TEST_ADDON=dist/validation_auto/RecolteTaurens lua tests/taurens_run.lua
RECOLTE_TEST_ADDON=dist/validation_en/RecolteTaurens lua tests/taurens_run.lua
```

## In-game verification still required

1. Install one preview edition, GatherMate2 and GatherMate2_Data for Forever; import herbs.
2. On a Tauren without Herbalism, inspect all tabs at the normal UI scale and on a smaller display. Check title, subtitle, dependency footer, close and Next controls.
3. Preview, move, resize and lock the banner. Reconnect and verify its saved position.
4. Approach a real herb. In Plant effects, use Repair world effect outside combat; check alignment, all styles, intensity and offset. A menu preview alone does not establish a world anchor.
5. Click Collected after actual racial use. Verify that banners, sounds and effects pause, that the countdown survives `/reload`, and that automatic and manual resume work.
6. Restore game settings and confirm native interaction preferences. Test configured combat, instance and flight pauses.

No live game session was available for these checks. Exact ground-effect position remains dependent on the native interaction target and nameplate. No effect is fabricated from a GatherMate map coordinate. This branch does not update the standard edition or publish an official release.
