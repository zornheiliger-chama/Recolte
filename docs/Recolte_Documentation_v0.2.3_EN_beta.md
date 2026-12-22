# Récolte · English guide 0.2.3 beta

By Chamalla. WoW Forever 1.60.1, interface 16001.

## Changes in 0.2.3

- **Next** on the banner skips the current target for this approach and immediately selects another eligible location from a fresh scan. Use it when you cannot see that location's minimap marker. The addon does not inspect the marker itself.
- With no alternative, the banner closes and chat gives feedback. Next does not recycle already handled locations or bypass filters and automatic pauses. A deliberate click does bypass minimum display duration and automatic notification spacing.
- In a preview, **Next** only switches between fictional examples and never consumes real locations.
- The direction arrow is now a **separate compass medallion centred below the banner**, with a gap, a graduated rim and a filled needle. It follows the banner's position, scale, skin and visibility. It remains hidden when direction data is unavailable.
- **Alliance / Horde / Sober** skins apply to the banner, buttons and compass. Faction skins use a blue or red background and the matching emblem; Sober has no emblem. Changes apply immediately and to subsequent alerts.
- A **confirmed short-range resource** uses a larger name and an additional 12% size emphasis over the configured scale. The banner and compass gently pulse between 82% and 100% opacity on a 1.8-second cycle. Pulsing does not replay the sound or restart display time. Predictions and fictional previews do not pulse.

## Required dependencies and installation

Install **both GatherMate2 and GatherMate2_Data**, using their Forever versions, then import herb and ore data from the Import section of `/gathermate`. **Installing the database module alone does not import it.** Locally inspected references: GatherMate2 1.52.8, HereBeDragons revision 35, Data v43.0. None of these dependencies is included in Récolte.

- [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2)
- [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data)

Close the game, extract the English ZIP and copy only its **Recolte** folder into `World of Warcraft/_forever_/Interface/AddOns/`. The final path must be `AddOns/Recolte/Recolte.toc`. Replace the previous folder when updating. Restart WoW, enable the dependencies and Récolte, open `/recolte` and select **Test alert**.

Install one edition. The French and English ZIPs use the same folder and `RecolteDB` saved variable, so settings survive switching languages. The English ZIP forces the interface to English even on a French client. GatherMate2 resource names still follow its language. A source checkout follows the client language automatically.

## Arrival and target handoff

The engine requests a scan every 0.10 seconds. It announces the nearest eligible location not already handled. Other candidates remain available and are selected from the current snapshot at each handoff; there is no stored queue of messages.

At a horizontal distance of **10 metres or less**, a location is considered reached, even if its actual resource is absent. Its banner closes and another eligible location can take over during that scan, subject to the 0.35-second minimum spacing between known-location alerts. **Arrival overrides the minimum banner duration**, including a 60-second setting.

Locations already beneath the player are not announced. Reached locations remain suppressed while within 18 metres. To announce one again, you must move beyond 18 metres and its repeat cooldown must have elapsed. This margin prevents small position changes from making the same target reappear.

With **Maintain the nearby target** enabled, the banner stays beyond the minimum duration until arrival or loss of proximity. Known locations are maintained within the configured radius plus a 12 m margin, with a 1.5-second grace period for brief interruptions. With hold disabled, the banner expires at the minimum duration and the nearest remaining eligible location can take over. Other known-location predictions cannot interrupt that minimum. A newly identified live resource remains higher priority.

For live resources, the 10 m arrival check requires an accessible identity and actual position. If position is unavailable, the addon never invents a distance from an unrelated GatherMate2 point: the banner stops being maintained when that native target is lost or when manually dismissed. Arrival still works with the arrow disabled if position data is available.

## Control panel

**Right click the minimap button**, right click the eye or use `/recolte`.

| Setting | Default | Range or choices |
| --- | --- | --- |
| Banner skin | Sober | Sober, Alliance, Horde |
| Known location radius | 80 m | Slider, 20–200 m |
| Minimum banner duration | 6 s | Slider, 2–60 s; arrival and new live detections take priority |
| Maintain nearby target | On | On / off |
| Banner size | 100% | Slider, 60–160% |
| Herbs | On | Independent of ore |
| Ore | On | Independent of herbs |
| Enable alerts in combat | Unchecked | Check to allow combat alerts |
| Enable alerts in instances | Unchecked | Check to allow instance alerts |
| Same location cooldown | 180 s | 30–600 s |
| Sound | Map ping | Map ping, raid warning, ready check; can be disabled |
| Icon and direction arrow | On | Independent toggles |
| Nearby real resources | On in Récolte | Native interaction may require explicit setup |
| Native tracking and GatherMate2 filters | Respected | Can be disabled |
| Link button to tracking | On | Can be disabled |

Settings apply immediately. Disabling a resource category closes its current banner. Skins are visual palettes and do not change the character's faction. **Test alert** shows a fictional example. **Move alert** lets you drag the banner; lock it or close the panel to finish. **Reset position** puts its centre approximately 16% below the top of the screen.

Previous preferences are preserved. The old four-second default is migrated to six seconds; other custom durations are kept.

## Buttons and native tracking

| Action | Result |
| --- | --- |
| Minimap or eye, left click | Enable / pause Récolte |
| Minimap or eye, right click | Open / close settings |
| Drag minimap button | Move it around the minimap |
| Next on the banner | Skip to another eligible nearby location |
| Close button | Dismiss only this notification |

Closing a notification prevents its immediate return while allowing other resources to be monitored. The eye leaves compact controls available after pausing. If an eligible target is still followed when resuming, its banner can return silently. You can close those compact controls without changing the addon's enabled state.

Tracking linkage changes native tracking only after an explicit enable/pause click. It respects enabled categories, preserves unrelated tracking and resumes the last available gathering track. It never automatically alternates between professions. Native tracking changes are reflected immediately. Actions unavailable during combat are not queued.

The minimap button displays ON when monitoring is active, OFF after a manual pause and ... while waiting or automatically paused. Its tooltip explains the current status.

## Detection sources and limitations

**KNOWN LOCATION NEARBY** means an imported or recorded GatherMate2 position, with current presence unverified. The configurable radius applies to these locations.

**RESOURCE DETECTED NEARBY** means a native `softinteract` target identifiable as a gathering object by cursor or name. NPCs, chests and unidentified objects are excluded. If the name is inaccessible, the banner uses a generic resource category. This experimental mode is not a scan of all surrounding resources.

**Récolte does not read native yellow minimap dots** or receive their appearance or disappearance. A requested 0.10-second scan interval does not guarantee spawn detection within that time. Actual timing also depends on the client and whether its window is active.

The arrow follows the character's facing, independently of camera rotation. It points toward a recorded position or an accessible actual position. It does not account for paths, obstacles, caves or floors. Distances are horizontal and converted from yards to metres. Locations across zone boundaries may become available only after changing maps.

## Native proximity setup

Keep **Detect nearby real resources** checked and select **Enable proximity** outside combat. This explicitly sets `SoftTargetInteract=3`, `SoftTargetInteractOnlyInRange=0` and `SoftTargetInteractRange=40`. The requested native range is in yards, shorter than minimap range, and depends on terrain and client behaviour. Native interaction indicators may also become visible.

Previous values are saved. **Restore interaction** restores only preferences still equal to what Récolte applied; subsequent player or addon changes are preserved. Unchecking proximity or pausing alerts does not restore these game preferences automatically: use the restore button. Scanning never changes interaction preferences.

## Commands

| Command | Function |
| --- | --- |
| `/recolte`, `/rcl` | Control panel |
| `/recolte test` | Fictional preview |
| `/recolte move` | Move / lock banner |
| `/recolte on`, `/recolte off` | Enable / pause |
| `/recolte interact`, `/recolte proximite` | Configure / restore interaction |
| `/recolte diag` | Version, status, interval and diagnostics |

## In-game checks

1. Open settings from the minimap and check Alliance / Horde, slider endpoints and resource categories.
2. Approach a known location and rotate the character to verify the arrow.
3. Cross below 10 m with another nearby known location: the banner should change target. With no other target, it should disappear.
4. Stay near the arrival boundary and confirm no repeats. Move beyond 18 m and return after the cooldown.
5. Disable hold and check two- and sixty-second durations. Arrival should still shorten them.
6. Check combat, instance, close, eye and tracking controls.
7. Select **Next** before the display duration elapses. Another point should appear immediately, or the banner should close with chat feedback.
8. Check the compass below the banner and the faction skins and emblems.
9. Try native proximity without gathering: a confirmation should be larger and gently pulse without repeating its sound. If unavailable, keep the output of `/recolte diag`.

**351 functional checks pass** using simulated widgets and game APIs in French and English. One configuration loads GatherMate2 1.52.8's actual iterator code. Packaged editions are checked with the opposite client language. Native range, rendering, sounds and interaction with other addons still require in-game validation. Récolte does not automate gathering or character actions.
