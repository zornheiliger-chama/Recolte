# Validation · Récolte 0.6.2 beta

28 December 2026. Target: WoW Forever 1.60.1 / interface 16001.

## Automated checks

- Lua 5.1.5 syntax validation for all addon modules and tests.
- 1,014 checks with a French interface using installed GatherMate2 1.52.8 iterator code.
- 1,014 checks with an English interface using the same installed iterator code.
- 1,014 checks using standalone GatherMate2 contract fixtures.
- 1,015 checks per packaged edition on the opposite client language, including the forced-edition assertion.
- ZIP load order, source/media equality, safe alpha masks, all texture references, checksums and distribution text audited.

These are repeated configurations of one suite, not additive totals. Native widgets and game APIs are simulated. The author of the project confirmed world anchoring in an actual game session; the expanded graphics still need assessing with individual display settings.

## Feature coverage

Existing checks retain banners, direction, category and skill-gain priorities, filters, arrival, next resource, pause rules, minimap controls, sorting, session loot correlation, native learned recipes and options-window behaviour.

Effect checks cover nine distinct compositions, changing animation phases, finite geometry and native-safe alpha at maximum intensity, intensity migration/bounds, brightness response, reused/fresh renderer equality to detect stale layers, category tint, static thumbnails, selected-preview animation, persistence and reset. Renderers reuse allocated layers and hide unused textures on transitions.

Interaction checks cover real gathering classification, canonical resource aliases, no historical-coordinate world projection, missing/secret/forbidden/invisible anchors, accessible protected anchors without native mutation or alpha inheritance, target loss, hidden ancestors, native plate creation, old-backup migration, explicit idempotent preparation, legacy restoration, transactional rollback, combat refusal and preserving later user changes.

Twelve original 512×512 straight-alpha TGA masks use additive tinting and pale highlights. The preview PNG is an outside-game rendering of production textures and actual renderer poses, with illustrative resource silhouettes. It is not a game screenshot.
