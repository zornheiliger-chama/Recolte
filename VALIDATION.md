# Validation · Récolte 0.2.4 beta

Date: **22 December 2026**. Target: WoW Forever **1.60.1**, interface **16001**.

## Results / Résultats

- Lua 5.1.5 syntax validation for all addon modules and test files.
- **410 checks** with a French interface and the installed GatherMate2 1.52.8 iterator code.
- **410 checks** with an English interface and the same iterator code.
- **410 checks** using standalone GatherMate2 contract fixtures.
- **411 checks per packaged edition** with the opposite client language; the additional assertion verifies that the release's language override is respected.
- ZIP manifests, source equality except intentional edition metadata, dependency exclusion and SHA-256 checksums verified.

These are the same functional checks in multiple configurations, not additive totals. Widgets and native game APIs are simulated. Loading installed iterator code is not an in-game session.

## New coverage / Nouveaux contrôles

`tests/priority.lua` checks Black Lotus versus Dreamfoil, Silver/Gold/Truesilver and ore variants, exclusion of bonus loot, client-quality overrides, safe fallback and restricted values, load-event cache refresh, stable quality/distance order, radius and arrival preservation, promotion of a higher-quality location during a maintained route, return to its interrupted route with Next, live confirmation priority, and actual quality propagation through GatherMate2 iterators.

It also checks the HD needle's rotation in the four directions and asset selection. The former banner colour assertions now verify the real faction texture paths, compass skin and emblem.

`tests/flight.lua` checks immediate taxi departure pause, hidden banner and compass, no source scans in flight, manual Next respecting pause, automatic landing resume, preservation of enabled preference, other flying states, explicit flight setting, unavailable or restricted APIs, and continued manual pause after landing.

Ten TGA media files are checked for power-of-two dimensions, 32-bit RGBA format, complete pixel payload and antialiased alpha edges. Installable archives are checked to include every media file exactly. Assets are original vector artwork rasterized with AppKit; no third-party media is bundled. Native glyphs and faction/resource icons are loaded from installed game/dependency textures.

`tests/notification.lua` verifies fresh-snapshot selection by Next, immediate manual handoff before minimum duration and automatic spacing, skip suppression, no-alternative feedback, combat pause preservation, live-target skip cooldown, translated tooltips, and fictional preview handling.

It checks the separate compass's parent and anchors, direction toggling, larger real-confirmation font and scale, centred positioning after enlargement, matching control scale, pulse maximum and minimum, retained fades, stable notification start time, steady predictions and previews, and actual painted banner colours and emblems when changing Alliance/Horde/Sober skins, including subsequent alerts.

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

The user has tested previous versions. This patch's native rendering and behaviour have not yet been verified in a running game. Confirm higher-quality resource selection and handoff, the texture-based banner and compass at different UI scales, native TGA loading and filtering, faction emblems, and automatic taxi departure/landing behaviour. Also confirm Next, larger gently pulsing live confirmations, floors, caves, native range, sounds, combat, instances and compatibility with other interfaces.

No real client preference, native tracking selection or GatherMate2 data was modified during automated validation. No external detection tool or yellow-dot reader is included. The 0.10-second interval is a polling request and does not guarantee spawn detection in that time.
