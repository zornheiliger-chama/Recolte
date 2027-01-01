# Validation · Récolte for Taurens 0.1.0 alpha

1 January 2027. Source branch: feature/recolte-for-taurens. Base: Récolte 0.6.2 beta, commit e85e8b722c942d4ab72bd1be28272c321e69eeb4.

The selected visual direction is Guardians of the Plains (03). The functional prototype uses painted textures derived from that concept, separate from the concept illustration itself. Native appearance and behaviour still need validation on a Tauren without Herbalism in WoW Forever 1.60.1. Nothing has been installed in the game; this development branch does not publish an official release or update CurseForge.

Automated coverage includes Tauren eligibility, Herbalism in either profession slot, an empty first profession slot, unreadable profile information, saved-variable and command isolation, nearest-first selection without rarity/progression, record arrival/next/dismiss behaviour, stationary anti-spam, missing and imported data, ignored GatherMate profession filters, absence of native tracking/CVar writes or spell casting, banner presence wording, options closure, flight and combat pauses, direction geometry, package load order and media paths.

- Lua 5.1 syntax validation of all shipped modules.
- 79 checks in French using the installed GatherMate2 1.52.8 iterator implementation.
- 79 checks in English using the installed iterator.
- 99 checks with the standalone iterator fixture, including explicit filter-bypass assertions.

These are configurations of one suite, not additive totals. Game APIs and widgets are simulated. The actual GatherMate iterator fragment is loaded only during tests; no third-party addon source or database is bundled.

Commands:

```sh
lua tests/taurens_run.lua '/Applications/World of Warcraft/_forever_/Interface/AddOns/GatherMate2'
RECOLTE_TEST_LOCALE=enUS lua tests/taurens_run.lua '/Applications/World of Warcraft/_forever_/Interface/AddOns/GatherMate2'
lua tests/taurens_run.lua
python3 scripts/build_taurens.py
```

The original Récolte sources are retained unchanged in this branch as a reference. Painted PNG textures are converted to uncompressed straight-alpha power-of-two TGA; the arrow remains an original vector texture. Source artwork is preserved without embedded UI text.
