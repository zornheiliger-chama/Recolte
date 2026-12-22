# Validation · Récolte 0.2.2 beta

Date: **22 December 2026**. Target: WoW Forever **1.60.1**, interface **16001**.

## Results / Résultats

- Lua 5.1.5 syntax validation for all addon modules and test files.
- **285 checks** with a French interface and the installed GatherMate2 1.52.8 iterator code.
- **285 checks** with an English interface and the same iterator code.
- **285 checks** using standalone GatherMate2 contract fixtures.
- **286 checks per packaged edition** with the opposite client language; the additional assertion verifies that the release's language override is respected.
- ZIP manifests, source equality except intentional edition metadata, dependency exclusion and SHA-256 checksums verified.

These are the same functional checks in multiple configurations, not additive totals. Widgets and native game APIs are simulated. Loading installed iterator code is not an in-game session.

## New coverage / Nouveaux contrôles

`tests/arrival.lua` verifies the 10 m boundary, immediate handoff before a sixty-second minimum, clearing a reached target, suppression when starting directly on a point, the 18 m release margin, cooldowns, no replay of candidates absent from the latest snapshot, minimum duration without hold, and arrival with the direction arrow disabled.

It also checks real-target arrival only with an available actual position, conservative behaviour when position is unavailable, all requested slider endpoints, independent herb/ore/hold toggles, and the direct semantics of combat/instance checkboxes: checked allows alerts.

The earlier suite retains source conversions and filters, restricted values, native tracking preservation, minimap and eye controls, close behaviour, automatic pauses, themes, position and scale, directions, live detection and reversible explicit interaction setup. The earlier wave-consumption expectations have been replaced with selection from the latest snapshot, retaining unshown candidates for handoff.

## Reproduce / Rejouer

Run from the project root using Lua 5.1:

```sh
lua tests/run.lua
lua tests/run.lua '/path/to/Interface/AddOns/GatherMate2'
RECOLTE_TEST_LOCALE=enUS lua tests/run.lua '/path/to/Interface/AddOns/GatherMate2'
python3 scripts/build_release.py
```

Extract each ZIP into its own temporary directory, then use `RECOLTE_TEST_ADDON=/absolute/extracted/Recolte`, `RECOLTE_TEST_LOCALE=frFR` and `RECOLTE_TEST_EDITION=en` for the English package. Reverse the language settings to check the French package.

## In-game validation / Validation en jeu

The user has tested previous versions. This patch's native rendering and behaviour have not yet been verified in a running game. Confirm arrival with multiple nearby nodes, floors and caves, live-target position availability, slider layout at different UI scales, Alliance/Horde palettes, sounds, combat and instances, and compatibility with other interfaces.

No real client preference, native tracking selection or GatherMate2 data was modified during automated validation. No external detection tool or yellow-dot reader is included. The 0.10-second interval is a polling request and does not guarantee spawn detection in that time.
