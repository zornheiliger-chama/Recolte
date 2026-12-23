# Validation · Récolte 0.4.6 beta

Date: **23 December 2026**. Target: WoW Forever **1.60.1**, interface **16001**.

## Results / Résultats

- Lua 5.1.5 syntax validation for all addon modules and test files.
- **648 checks** with a French interface and the installed GatherMate2 1.52.8 iterator code.
- **648 checks** with an English interface and the same iterator code.
- **648 checks** using standalone GatherMate2 contract fixtures.
- **649 checks per packaged edition** with the opposite client language; the additional assertion verifies that the release's language override is respected.
- ZIP manifests, source equality except intentional edition metadata, dependency exclusion and SHA-256 checksums verified.

These are the same functional checks in multiple configurations, not additive totals. Widgets and native game APIs are simulated. Loading installed iterator code is not an in-game session.

## New coverage / Nouveaux contrôles

`tests/session.lua` adds 32 checks through the actual report header callbacks and refresh/pagination paths. They cover all five columns in both directions, numeric versus lexical order, whole-session pagination, deterministic ties, known zero versus missing quotes, unknown values last, recipe count sorting with and without Atelier, selection and recipe-page preservation, updated quantities, tab persistence, localized header tooltips and empty reports. Displayed rows and real callbacks are used with isolated report data fixtures. All earlier 616 functional checks remain. Native header hit areas and arrows still need a live client check.

The reported clipping was reproduced by the growth regression with wider simulated digit metrics: the old fixed 46-unit rank field failed to contain the full text. The fixed version measures the entire rank/cap string, adds eight units of padding and reserves at least 64 units. Dot, separators and gain message follow the field's right edge. Six new assertions cover complete 239/300 and 300/300 text, adequate width and dot clearance; all earlier 610 checks remain. These simulated metrics exercise the failure but do not replace native font rendering checks.

This version applies the approved three-row layout: name, distance/presence, then progression with a wider unboxed hover group clear of Next. The extra heading is removed; existing source-state assertions now inspect its tooltip label, while visible preview and native-confirmation details remain checked. Existing name-width expectations follow the wider row. All 610 functional checks remain; no new tests mirror purely cosmetic coordinates. Native digit rendering, alignment, long messages, icon on/off and all three themes remain to be confirmed in game at different UI scales.

StatusDot.tga remains unchanged: its 128 × 128 dimensions, white RGB mask, complete 32-bit alpha payload, antialiased circular edge and archive inclusion are checked.

`tests/options_window.lua` first reproduced the reported failure against the pre-fix callback: clicking X left the root window shown. After the fix, the same test verifies closing from General and Session report, unchanged alert preference, reopening with the same selected tab, whole-window scaling at a short screen height, restored scaling and movable-preview cleanup. The callbacks retain a stable root frame reference even though the settings builder later reuses its local panel variable. The earlier 597 checks remain in the suite.

`tests/session.lua` exercises actual module event paths: source-correlated harvesting, actual self-loot receipts, partial stacks, duplicates, zero line IDs, non-player and crafted loot rejection, bonus drops, creature/mixed sources, stale spell context, delayed auto-loot links, positional French formats and restricted text. It checks pause duration and recording, reload persistence, fresh-login reset, per-character separation, alert-switch independence, pagination, row selection and confirmed report reset.

The read-only economy bridge is checked for current-region/realm/faction isolation, lowest recorded unit quotes, manual sell overrides, missing prices and explicit valuation coverage. Recipe checks cover active professions, character isolation, direct and learned-intermediate links, unsupported recipes, cyclic graphs, bag counts and restricted inventory data. Without Atelier, the report retains quantities and explains unavailable enrichment. General controls remain the same objects after tab changes. Earlier 522 checks remain in the suite.

The new report's native rendering and loot-event ordering still require a live Forever session, including auto-loot, partial looting, full bags, bonus gems, reload/login boundaries and Atelier synchronization while the report is open. Harvesting APIs are simulated; only GatherMate2 iterator code is loaded from the installed dependency in the indicated configurations. Craft links are bounded suggestions, not a complete crafting planner. Prices are recorded gross estimates, not actual sale income.

`tests/gain_filter.lua` checks the default and saved option, all three positive tiers, gray/capped/inaccessible/unlearned/unknown cases, unavailable skill APIs, selection and Next, filtered nearby counts, silence and lack of consumption for excluded targets, and direct-alert guard behaviour. It exercises the real settings checkbox, immediate removal of a held target after a skill-up to gray, restoration after disabling the filter, native confirmation filtering, trained-cap transitions and renewed eligibility after training. Fictional gray previews remain available. All earlier progression, ordering, flight, arrival and control checks still pass.

The taller banner's bounds now use its actual height. Next's tooltip has an explicit top-to-bottom anchor beneath its button; the button has more bottom margin and the distance line has been raised. These layout edits were reviewed in code; native rendering still requires in-game verification at different scales.

`tests/growth.lua` checks required skill ranks, the orange/yellow/green/gray boundaries for starting and later nodes, base rank versus gathering bonuses, accessibility, trained caps, unlearned professions, unknown nodes, unavailable and restricted APIs, sparse profession slots, cached reads and coalesced skill events.

Selection checks prove that orange outranks yellow, green and gray before item quality or distance, that Next follows the same order, and that radius and arrival rules remain effective. Native confirmation wins at equal progression. A higher-gain known location can replace a lower-gain native target, with one banner and one sound per scan. Interrupted targets remain available; an equal-gain confirmation does not requeue its already displayed known route.

The suite verifies that a skill-up changes the active badge without restarting its timer or sound, that the badge tooltip follows the resource's profession, that it closes with the banner, and that the four-colour preview leaves real ranks unchanged. Earlier quality, faction artwork, compass, flight and control checks remain in the suite.

`tests/priority.lua` checks Black Lotus versus Dreamfoil, Silver/Gold/Truesilver and ore variants, exclusion of bonus loot, client-quality overrides, safe fallback and restricted values, load-event cache refresh, stable quality/distance order, radius and arrival preservation, promotion of a higher-quality location during a maintained route, return to its interrupted route with Next, native confirmation at equal progression, and actual quality propagation through GatherMate2 iterators.

It also checks the HD needle's rotation in the four directions and asset selection. The former banner colour assertions now verify the real faction texture paths, compass skin and emblem.

`tests/flight.lua` checks immediate taxi departure pause, hidden banner and compass, no source scans in flight, manual Next respecting pause, automatic landing resume, preservation of enabled preference, other flying states, explicit flight setting, unavailable or restricted APIs, and continued manual pause after landing.

Eleven TGA media files are checked for power-of-two dimensions, 32-bit RGBA format, complete pixel payload and antialiased alpha edges. Installable archives are checked to include every media file exactly. Assets are original vector artwork rasterized with AppKit; no third-party media is bundled. Native glyphs and faction/resource icons are loaded from installed game/dependency textures.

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

The user has tested previous versions. This version's native rendering and behaviour have not yet been verified in a running game. Confirm the character's profession ranks and caps, colour transitions after skill-ups, progression-first selection across both professions, the badge and its tooltip, and handoff. The catalogued required ranks and colour bands are estimates of known original-world thresholds; server-specific changes can differ. No exact skill-up probability or guaranteed point is claimed. Also confirm all five clickable report headers, direction arrows, both sort orders across pages and refreshes, then the gain tooltip to the right, the three left-aligned content rows, clearance from Next, long names and capped messages, progression-only filtering, the tooltip below Next, the taller banner and raised distance line, the texture-based banner and compass at different UI scales, native TGA loading and filtering, faction emblems, and automatic taxi departure/landing behaviour. Also confirm Next, larger gently pulsing live confirmations, floors, caves, native range, sounds, combat, instances and compatibility with other interfaces.

No real client preference, native tracking selection or GatherMate2 data was modified during automated validation. No external detection tool or yellow-dot reader is included. The 0.10-second interval is a polling request and does not guarantee spawn detection in that time.
