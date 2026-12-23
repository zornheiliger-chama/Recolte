# Récolte · English guide 0.4.6 beta

By Chamalla. WoW Forever 1.60.1, interface 16001. Released 23 December 2026.

## Installation and updates

Install **BOTH GatherMate2 and GatherMate2_Data** for Forever, then import herb and ore locations through the Import section of `/gathermate`. Installing Data alone does not import it. Dependencies are not bundled.

- [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2)
- [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data)

Choose one FR or EN ZIP, close WoW, replace the entire **Recolte** folder including **Media** in `World of Warcraft/_forever_/Interface/AddOns/`, then restart. The final path is `AddOns/Recolte/Recolte.toc`. Saved preferences survive updates. Both editions share that folder and saved variable; install only one.

The edition fixes the interface language; resource names supplied by GatherMate2 follow its language. A source checkout follows the client automatically. The named ZIPs are installable packages; GitHub's automatic source archives also contain development files.

## Options fix

The X now closes the entire window from both tabs. Reopening retains the selected tab. On small screens, scaling applies to the whole window, including tabs and report. Closing also locks a movable preview without pausing alerts or altering the report.

## Session report

The menu now has **General**, retaining all existing settings, and **Session report**. Open the report directly with `/recolte session` or `/recolte rapport`.

Each actually looted item has one aggregated row: icon, **Mining / Herbalism** category, cumulative quantity, recorded AH unit price, estimated gross value and linked recipe count. Bonus stones and gems are included under their harvest category. Resources are paginated; click a row to inspect recipes below.

Recording correlates a successful gathering spell, loot source objects and the player's actual receipt messages. Detection or opening loot alone does not count. Existing bags, purchases, trades, crafted outputs and creature loot are excluded. Unavailable source or receipt data is not guessed. This correlation needs live Forever validation, especially auto-loot and full bags.

A session starts automatically on login. `/reload` preserves quantities; a fresh login starts a new report for the character. Recording is independent of alerts and the skill-up filter, so an actually harvested gray resource still counts. **Pause recording** suspends counting and the timer; **Resume** continues it. **New session**, confirmed within five seconds, clears only this report. Inventory is never modified. Characters have separate reports; there is no multi-session history.

### Column sorting

Click a table header to sort the whole session before pagination. Click the same header again to reverse direction; an arrow marks the active sort. The first click on **Resource / category** sorts names ascending, while the category remains underneath. First clicks on **Qty**, **Unit AH**, **Gross estimate** and **Linked recipes** put the highest values first. Numbers and currency use numeric comparisons; ties retain deterministic order.

**Unknown** prices and recipe counts remain last in either direction; a known zero differs from missing data. Names and quantities remain sortable without Atelier. Changing sort returns to page one, preserves the selected resource and recipe detail, and remains active during refreshes, tab changes and reopening options. It is not saved after logout. Before choosing a sort, the initial category grouping is retained.

### Atelier prices and learned recipes

**Atelier is optional for recording** and required for this report's price/recipe enrichment. Enable it, open each profession to synchronize learned recipes, and scan the AH in Atelier. Récolte reads schema-1 `AtelierDB` without writing it, starting AH requests or crafting. Atelier's private demo data is not used.

Prices use the current region/realm/faction market: an Atelier manual sell override when present, otherwise the lowest usable recorded unit listing. Hover a row for source, age and partial-snapshot status. A missing quote stays **Unknown** and is excluded from the valued subtotal. Coverage is explicit, for example 4/6 types priced. Values are gross estimates, excluding fees, deposits, market changes and actual sales; they are not profit promises.

Only this character's synchronized recipes for currently learned professions are considered, excluding recipes Atelier marks unsupported. Links can be direct or follow learned intermediates, such as ore → bar → engineering item. Graph depth and work are bounded to preserve responsiveness; an empty list does not prove that no unsynchronized recipe exists.

Each recipe shows name, profession and how many crafts its direct components in the character's bags cover. Bank contents are excluded and counts are independent, not cumulative alternatives. **Via intermediate** identifies a transformation still required; **Components missing** identifies missing direct inputs. Hover for ingredients, minimum output and recorded output unit price when known. Tools, stations, cooldowns and special requirements still need checking. This report does not calculate craft costs or profits.

Visible figures refresh every second; recipe links are reread at most every five seconds. Item names resolve when the client loads them.

## Skill gain and colours

Rank/cap stays fully visible, for example **239/300** or **300/300**, without ellipsis. Its width is measured from the game's rendered font with padding; the dot and message are anchored after it. Current rank and trained cap retain the character's actual values.

Récolte reads native character professions by skill-line ID: **Mining 186** and **Herbalism 182**. Current rank and cap refresh after skill changes without opening the profession window.

The banner uses three left-aligned rows: **resource name**, **distance and presence**, then **profession progression**. The unboxed third row shows rank/cap (for example **220/240**), a dash, an orange/yellow/green/gray dot, a dash and a parenthesized message such as **(+1 possible)** or **(No skill gain)**. It stays clear of Next. Long messages scale down. Caps, inaccessible resources and unknown gains retain explicit messages with a gray dot; unavailable ranks show **?/?**. Hover details and the target's source remain in the tooltip on the right.

| Badge | Meaning | Progression priority |
| --- | --- | --- |
| Orange, +1 possible | Most favourable estimated skill gain | 1 |
| Yellow, +1 possible | Skill gain remains possible | 2 |
| Green, +1 possible | Less favourable, still possible | 3 |
| Gray, No skill gain | Trivial resource | 4 |
| Skill cap reached | No progress with the currently trained cap | Alongside no-gain resources |
| Too difficult | Effective gathering skill is insufficient | After usable resources |
| Not learned | The profession is absent | After usable resources |
| Gain unknown | Skill or threshold data unavailable | No positive gain assumed |

**The resource name retains its item-quality colour. Badge colour indicates profession progression.** An uncommon herb can therefore have orange, yellow, green or gray progression.

These are **estimates**, not future server results. No skill point or percentage is guaranteed. The catalogue covers known original-world nodes. Colour bands use the required rank and known 25/50/100-point offsets; starting nodes use 1/25/50/100. Unknown thresholds stay unknown.

Effective rank including gathering bonuses determines accessibility. Progression is estimated from base rank. A reached trained cap is shown explicitly rather than promising a gain; training a higher rank refreshes this state. Server rules and newly added Forever resources may require adjustments after in-game testing.

## Progression filter

**Only show skill-up resources** in settings is off by default, preserving the previous behaviour. Enable it to show and sound alerts only for **orange, yellow or green** resources at your current skill. Next and native confirmations respect the same filter. Gray resources, trained caps, unlearned professions, inaccessible nodes and unknown gains are excluded. GatherMate2's markers and database are unchanged.

Enabling the option immediately removes an ineligible current target. A skill-up that turns a target gray, or reaching the trained cap, also closes its banner before the minimum duration. This does not count as a manual dismissal: the target can return after training makes it eligible or when the filter is disabled. Fictional previews retain all four colours with the filter on.

## Target order

Eligible resources are ranked **orange → yellow → green → gray**. Equal progression is broken by live confirmation, primary material quality, distance and a stable identity.

An orange location can interrupt a maintained yellow or green target, including a confirmed short-range resource. Interrupted targets are deferred rather than discarded and can be offered later. **Next** applies the same order to remaining candidates. Filters, radius, arrivals, dismissal and cooldowns still apply.

Known and live candidates are compared before showing the new banner, avoiding two sounds in one scan. A live confirmation retains priority at equal progression. Ranking does not use auction prices or hypothetical rare secondary loot.

## Banner, direction and controls

At the same configured scale, the banner is 136 UI units tall. Name, distance and progression share the same left edge after the icon. The 128 × 128 HD circle texture is displayed at 12 × 12 units. Its invisible hover group is 230 × 24 units with the resource icon, and expands when the icon is hidden. Next keeps its padding and tooltip underneath.

The HD gold frame, Sober / Alliance / Horde backgrounds, resource icon and separate direction medallion remain. The arrow is relative to the character, not independent camera rotation. It uses a recorded location or accessible actual position and does not compute paths, obstacles, caves or floors.

The resource name has its own wider row, clear of close and pause controls; long names shrink or can wrap onto two lines. The second row distinguishes unverified presence, native confirmation and fictional previews; the detailed source label is available in the tooltip. Live confirmations remain larger and gently pulse on a 1.8-second cycle without replaying sound or restarting display time.

| Action | Result |
| --- | --- |
| Minimap or eye, left click | Enable / pause Récolte |
| Minimap or eye, right click | Open / close settings |
| Drag minimap button | Move it |
| Next | Skip this target for the approach and show the next eligible one |
| Close | Dismiss only this notification |
| `/recolte`, `/rcl` | Control panel |
| `/recolte test` | Fictional preview; Next cycles four colours |
| `/recolte move` | Move / lock banner |
| `/recolte on`, `/recolte off` | Enable / pause |
| `/recolte interact`, `/recolte proximite` | Configure / restore native interaction |
| `/recolte diag` | Diagnostics |

## Arrival, duration and pauses

At **10 m or less**, a location is considered reached: its banner closes and another target can take over, even before minimum display time. Reached locations remain suppressed until moving beyond **18 m** and their cooldown has elapsed.

With hold enabled, the target remains beyond minimum duration until arrival, dismissal, lost proximity or a higher-priority target. Known points use the alert radius plus a 12 m margin and 1.5-second grace period. Without hold, the banner expires at minimum duration. Fictional previews always remain bounded.

Combat, instances and flight pause monitoring by default. Flight includes taxi travel and exposed flying states; monitoring resumes on landing without changing saved enable preference or native tracking. A manual pause remains in effect.

## Settings

| Setting | Default and choices |
| --- | --- |
| Skin | Sober; Alliance or Horde |
| Known-location radius | 80 m; slider 20–200 m |
| Minimum duration | 6 s; slider 2–60 s, with arrival and priority exceptions |
| Maintain nearby target | On, can be disabled |
| Size | 100%; slider 60–160% |
| Herbs / ore | Independent toggles |
| Only show skill-up resources | Off; enable for orange, yellow and green only |
| Combat / instance / flight alerts | Initially paused, separate permissions |
| Same-location cooldown | 180 s; 30–600 s |
| Icon / arrow / sound | On, can be disabled |
| GatherMate2 filters and active tracking | Respected, can be disabled |
| Tracking linkage | On, can be disabled |

Tracking linkage changes preferences only after explicit enable/pause actions. It respects enabled categories, preserves unrelated tracking and never automatically alternates professions. Actions unavailable in combat are not queued.

## Detection sources and limitations

**KNOWN LOCATION NEARBY** is an imported or recorded GatherMate2 position, with actual presence unverified. **RESOURCE DETECTED NEARBY** is a native interaction target identifiable as a gathering object. If a name is inaccessible, it stays generic. NPCs, chests and unidentified objects are excluded.

The addon does not read native yellow minimap dots. A requested 0.10-second scan interval does not guarantee spawn detection in that time. Proximity depends on terrain, client and native interaction target; its range is shorter than the minimap's.

**Enable proximity** outside combat explicitly sets `SoftTargetInteract=3`, `SoftTargetInteractOnlyInRange=0` and `SoftTargetInteractRange=40`, saving earlier values. **Restore interaction** restores only preferences unchanged since setup. Pausing does not restore them automatically. Scanning never writes these preferences.

## In-game checks

Check the progression filter with Next and native confirmations, a target turning gray after a skill-up, and a trained cap being raised. Hover the gain indicator and check that its tooltip is on the right, with close and pause unobscured. Inspect the three left-aligned rows, name / distance and presence / progression, including long capped messages and clearance from Next. Hover Next and check that its tooltip stays below the button. Inspect spacing at different scales and with all three themes.

1. Cycle four fictional colours with `/recolte test` and Next.
2. Compare displayed ranks with both professions, including bonuses and trained cap.
3. Approach multiple difficulty levels: orange should precede yellow, green and gray, even farther away within the allowed radius.
4. Gain a skill point across a colour boundary and confirm the indicator refreshes without restarting the banner.
5. Check Next, blocked/capped states, long names, both languages and flight pauses.

**648 functional checks pass** using simulated widgets and game APIs in FR and EN, including a configuration loading GatherMate2 1.52.8's actual iterator code. Packaged editions are checked on the opposite client language. Native rendering and accuracy of estimates still require in-game confirmation.
