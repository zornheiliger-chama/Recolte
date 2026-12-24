# Validation · Récolte 0.5.1 beta

Date: **24 December 2026**. Target: WoW Forever **1.60.1**, interface **16001**.

## Results / Résultats

- Lua 5.1.5 syntax validation for all addon modules and tests.
- **697 checks** with a French interface and installed GatherMate2 1.52.8 iterator code.
- **697 checks** with an English interface and the same iterator code.
- **697 checks** using standalone GatherMate2 contract fixtures.
- **698 checks per packaged edition** on the opposite client language; the additional assertion verifies the edition override.
- ZIP manifests, complete source/media equality except edition metadata and SHA-256 checksums verified.

These are repeated configurations of the same suite, not additive totals. Native game APIs/widgets are simulated; installed iterator code is not an in-game session.

## Sound-label fix

Only the six localized sound-choice labels change. Existing ping/raid/ready settings keys, control widths and native sound IDs are unchanged. No new tests mirror the labels or cosmetic coordinates. The existing 697 functional checks remain; native font rendering still needs an in-game check.

## Native recipe coverage

The previous price/integration checks are removed with their feature. Existing loot/session, recipe linkage, bag counts, sorting, banner, filter and options checks remain adapted to the three-column standalone report. The resulting baseline has 632 checks. `tests/crafting.lua` adds 65 checks, for a total of 697.

Native capture tests exercise actual event/update paths: own learned recipes, all profession slots including secondary Cooking, parent skill-line normalization, filtered-list fallback when GetAllRecipeIDs is absent, rechecking old IDs without modifying game filters, missing versus exact-zero coverage, optional and duplicate reagents, unlearned/dummy/recraft/variable/currency/foreign recipes, own GUID isolation and reload persistence. Linked, guild, NPC and changing sources cannot overwrite the character's cache. Empty lists and incomplete data retain previous knowledge; explicit unlearned results remove it. Work is bounded to 25 recipes per update and commits only complete batches; closing or changing source cancels a scan. Visible native-window polling also covers missing show events. Invalid/restricted API and bag data fail closed. No auction calls or external saved-data reads are used.

The native API contract was checked directly against Blizzard client-source declarations in the Gethe/wow-ui-source **forever** mirror, downloaded on 24 December 2026: [recipe functions](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/TradeSkillUIDocumentation.lua), [recipe structures](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/TradeSkillUITypesDocumentation.lua) and [native profession list](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_ProfessionsTemplates/Blizzard_Professions.lua). The client list uses GetFilteredRecipeIDs; GetAllRecipeIDs is optional and is never required. A filtered capture is not claimed to be exhaustive. Source declarations are not native game testing.

## Preserved coverage

`tests/options_window.lua` first reproduced the reported failure against the pre-fix callback: clicking X left the root window shown. After the fix, the same test verifies closing from General and Session report, unchanged alert preference, reopening with the same selected tab, whole-window scaling at a short screen height, restored scaling and movable-preview cleanup. The callbacks retain a stable root frame reference even though the settings builder later reuses its local panel variable. The earlier 597 checks remain in the suite.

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

The user has tested previous versions. This version's native rendering and behaviour have not yet been verified in a running game. Confirm the character's profession ranks and caps, colour transitions after skill-ups, progression-first selection across both professions, the badge and its tooltip, and handoff. The catalogued required ranks and colour bands are estimates of known original-world thresholds; server-specific changes can differ. No exact skill-up probability or guaranteed point is claimed. Also confirm all three clickable report headers, native own-profession capture and filtered-list behaviour, cache persistence and the gain tooltip to the right, the three left-aligned content rows, clearance from Next, long names and capped messages, progression-only filtering, the tooltip below Next, the taller banner and raised distance line, the texture-based banner and compass at different UI scales, native TGA loading and filtering, faction emblems, and automatic taxi departure/landing behaviour. Also confirm Next, larger gently pulsing live confirmations, floors, caves, native range, sounds, combat, instances and compatibility with other interfaces.

No real client preference, native tracking selection or GatherMate2 data was modified during automated validation. No external detection tool or yellow-dot reader is included. The 0.10-second interval is a polling request and does not guarantee spawn detection in that time.
