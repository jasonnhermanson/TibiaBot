# Changelog

## 1.9.39 • Origins live test preparation

Open Main → Field Kit → Origins checks for a local startup report. CaveBot and TargetBot start off. Pause hunt immediately disarms Field Kit spells. Missing protection zone readings also disarm them. See [the test guide](LIVE_TEST.md).

## 1.9.38 • Hunt analytics

Open Hunt analytics to compare saved runs by name. Cycle XP, estimated net profit, kills and HP lost per hour. The time filter uses measured minutes. Click a row for a breakdown. Export CSV opens copyable text. Excluded incomplete measurements stay blank. The Field Kit overview now groups all ten tools and links to existing backpack and resupply screens.

## 1.9.37 • Equipment planner

Create up to three plans per vocation. Capture empty slots copies worn gear only into blank plan rows. Edit a slot to enter item ID, required level and price. Compare worn gear and open bag contents without equipping anything. Costs cover missing priced pieces. Check unknown prices and hidden bags separately.

## 1.9.36 • Boss and daily timers

Combine Collections boss cooldowns with custom rolling daily reminders. Log completion after claiming a reward. Reminders post once per due time per session in the Main Field Kit label. They require a client clock and do not claim rewards or infer server reset schedules.

## 1.9.35 • Quest preparation

Search all 390 guides by name or place. Pin a guide and open its walkthrough directly. Compare a saved packing list against visible inventory, one ID,quantity,label row per item. Reference notes are separate from your confirmed requirements. Landmark bearings are straight offsets. Selecting one opens TibiaMaps.

## 1.9.34 • Route map and inspector

Open Route_Map.html offline to inspect a local CaveBot file by floor, pan, zoom, append points and copy the edited text. Keep a backup. The in-client Route inspector flags missing labels, long gaps and invalid coordinates. Selecting a point opens TibiaMaps online. Neither tool executes or changes your active route.

## 1.9.33 • Bestiary planner

Search by creature, region or your hunt spots. Open goals sorts the smallest confirmed remaining counts first. Choose a creature, verify its count with the in-game tracker, then use Confirm kills. Selecting an area shows other creatures there. Skip done reuses the existing task and material exceptions. The regional lists are reference data, not verified Origins spawns.

## 1.9.32 • Sorcerer elemental rotation

Select Sorcerer and open its page. Configure monster,energy or monster,fire overrides and monster,hold exclusions. Unlisted targets follow Default. Cheap finisher uses the lowest mana single strike at the chosen target HP. The module uses your assignments and never assumes server resistances. The controller does not move the character.

## 1.9.31 • Druid support and ice

Select Druid, then open the Druid page. Configure exact ally names and thresholds, for example Alice,65. Enable Ally healing and arm Druid to prioritize the lowest eligible visible ally in range. The list is a whitelist, not automatic party detection. Turn Offense off for support only. Adjust ice rules and heal words to match Origins. Preview sends no spell.

## 1.9.30 • Spell builder

Use Spell builder to create up to 24 offensive rules in each of three presets per character and vocation. Select a row to change words, mana, cooldown, range, enemy count, target or HP floor. Move up changes priority. Imports copy the saved custom rotation into an empty preset. Enable the row, save, then arm Builder. Stop competing controllers first. Pausing stops this controller.

## 1.9.29 • Loot valuation

Use Loot values to enter item ID, price, weight in ounces, disposition and name. The opt-in gp/oz filter narrows existing loot choices. Unknown IDs, ungraded non-stackable gear and recognized Rare+ pass through. Keep protects the ID. Sell and stash label recommendations only. Analytics uses these prices when no session price exists. Rare sightings record observed candidates, not confirmed pickups.

## 1.9.28

- Added a resupply dashboard with live counts, low thresholds, unit price caps and remaining budget.
- Added an optional depot waypoint, listed deposits, stackable supply withdrawals and a low capacity trigger. Merchant-only routes remain supported. See [Resupply](RESUPPLY.md).

## 1.9.27

- Added an item view, free space alerts and destination rules for coins and visible Rare+ items.
- Added opt-in automatic sorting for a confirmed set of bags while hunting is paused. Manual preview and sorting remain available.
- Protected recognized Rare+ items during stash, NPC sale eligibility checks and the Tools drop macro.

## 1.9.26

- Five illustrated vocation crests and navigation icons. The dashboard remembers the last section selected in the navigation rail.
- Added five configurable shortcuts, level progress, current target health, spell status and the shared attack delay.

## 1.9.25

- Updated all eleven dashboard sections and the Bot Journal with a shared palette. Added quick links on wide screens.
- Added regional filtering, location search, Focus and character-specific paragraph checks across 390 guides. Use Classic to access earlier quest tools.
- Added a settings-preserving dashboard upgrade for the five standard profiles.

## 1.9.24

- Read 366 catalog guides and 24 additional references. Resume a chapter without changing quest credit.
- Open Origins routes for 13 titles and review unmatched visible log labels.
- Add six loot modes. List + Rare+ keeps the configured list and adds rare or better gear.
- Highlight guide actions in gold, distinguish the selected section, and resolve puzzle art per client.
- Test live server labels, item rarity and layout before relying on automation.

## 1.9.23

- Expand the catalog to 2,439 checklist steps. Add landmarks, diagrams and opt-in Quest Log matching.

## 1.9.22

- Add 303 condensed guides, 1,211 checkable rows and 103 chapter links. Preserve all 884 earlier rows.
- Add themed filters and first-unchecked resume. Label event, group and incomplete notes. See JOURNAL.md for sources and limits.
- Exercise all new routes and chapter jumps at both dashboard widths. Live Origins verification remains open.

## 1.9.21

- Add Access chains with chapter and resume buttons. Track both Djinn factions separately and cover the Explorer Society, Yalahar and Shattered Isles. Preserve all 587 older walkthrough step keys.

## 1.9.20

- Add 24 mainland guides and 262 checkable steps, including Spike Sword and the Svargrond quest chain. Add chapter selection for The Ice Islands and Barbarian Arena. Keep established walkthrough IDs.

## 1.9.19

- Complete the 24 existing starter entries and include Brave New World as a legacy skip path. Add nine mainland walkthroughs and a jump to the first unchecked step. Keep existing progress keys.

## 1.9.18

- Add 16 Rookgaard walkthroughs. Share step progress between the native dashboard and illustrated journal.

## 1.9.17

- Keep outfit and Grizzly controls above paginated materials and tasks. Add quest reference pages and a named bag picker with selectable items.

## 1.9.16

- Add direct Quests, Grizzly Tasks, Bosses and Outfit Materials buttons. Group 42 tasks by level, 319 bosses by Origins tier and 127 material lines under 29 outfits. Track confirmed history per character.
- Default to three dashboard columns. Use dashboard buttons for shop plans, reports and manual quantities. Keep the illustrated Bot Journal.
- Add opt-in Forge capacity upgrades from a verified visible Conversion panel. Test locally before enabling.

## 1.9.15

- Rename the bot shortcut to Bot Journal. Add Read Quest Log with a bounded scan, review cards and local completion import. Match the supplied Origins labels, including two additional category titles.

## 1.9.14

- Add Main → Suggest Hunts with a location browser for empty profiles, session matches, Rookgaard priority and creature links. Grizzly presets supply the species list on first tracking.
- Route classic guide buttons and NPC order editors into cards. Preserve trade preview, manual confirmation and fallback editors. No server quest log sync.

## 1.9.13

- Add 25 original journal illustrations and client item previews for linked IDs. Observe visible monsters while browsing Bestiary and Bossiary for session portraits. Keep the small emblems for clients missing artwork APIs.

## 1.9.12

- Add Main → Quest Tracker and a searchable eight-section card view in Collections. Retain classic controls for fallback.
- Include a 13.5 reference catalog, Origins overrides, boss tiers and attribute objectives. Track local starts, steps, materials and finishes separately per character.
- Guard stale stash edits and test the journal with simulated widgets. Live Origins verification pending.

## 1.9.11

- Stash All now accepts eligible outfit materials and estimates deposits from observed bag changes. Linked goals share the stock. Existing manual locks, sale exclusions and reserve rules remain.
- Added Read stash for reviewing exposed item totals and Stash counts for correcting withdrawals or other manual changes.

## 1.9.10

- Added a taller framed dashboard, compact screen layout and health, mana and session readouts.
- Added 14 outfit guides, shopping lists, 40 editable Grizzly Adams presets, quest checklists and a combined report. Counts are per character. Reference values require Origins verification.

## 1.9.9

- Added Game Interface to Main and the dashboard. It lists native controls by position, checks identity before activation and leaves unavailable entries disabled.

## 1.9.8

- Added live hunt and spell status to all dashboard pages and more specific target range and path feedback.
- Added an open-bag destination picker, free slots, category assignments and sort preview countdown.
- Added optional Dashboard and Backpacks shortcuts for compatible Store grids.

## 1.9.7

- Added Main and Combat chase switches for Rookstayer. Chase defaults off and controls pursuit, aiming steps and TargetBot loot walking. Pause hunt also stops route following.
- Rook Auto heal can reach the rest resume threshold and leaves gaps for attacks between heals when combat guards permit.

## 1.9.6

- Rookstayer now defaults to Battle list pursuit even on upgrades. Select Profile for named targets or Adjacent for melee-only targeting. Added editable rest and resume percentages. Wave positioning yields to pursuit until melee range.

## 1.9.5

- Click the Rookstayer healing percentage to edit it. Always heal has its own switch. A 100% threshold allows attacks between heals at full health.

## 1.9.4 preview

- Added four-direction hit estimates, configurable waves and beams, optional single-step positioning, and per-class spell lists.

## 1.9.3 preview

- Added Rookstayer spell editors and interval buttons on Combat, optional continuous healing, and repeat Fire Wave with confirmed facing. Kept existing spell settings and rotations.

## 1.9.2 preview

- Moved Open Dashboard, Combat controls and their status lines from Cave to Main. Added tab checks and Rookstayer coverage.

## 1.9.1 preview

- Added a native [floating dashboard](DASHBOARD.md) with nine sections, paging, two sizes, compact sidebar and a client capability check. The original sidebar remains available. Live Origins rendering is unverified.

## 1.9.0 preview

- Added [session analytics](ANALYTICS.md) with active time, XP, kills, damage, supply and loot pricing, corrections and per-character comparisons. Retains the last 20 reports. Live Origins checks pending.

## 1.8.6 preview

- Combined 1.8.0 through 1.8.6 in [Collections](COLLECTIONS.md).
- Observed kills per character and session.
- Bestiary goals and tracker review.
- Optional confirmed-completion filter.
- Grizzly Adams task groups.
- Outfit and addon material reservations.
- Bossiary goals and cooldown estimates.
- Hunting spot recommendations.

## 1.7.7 preview

- Added on-demand rarity inspection, shared upgrade protection, readable exchange labels and a forge dust calculator. No sacrifices or dust spending.

## 1.7.6 preview

- Combined the 1.7.5 manual shop controls with buy-only restock waypoints, per-session budgets and inventory checks. Sales require a separate manual preview and confirmation.

## 1.7.4 preview

- Added compact class filtering, a Knight guide, colored switches, attack modes, range controls and optional priority healing. Knight now owns its rotation while enabled.

## 1.7.3 preview

- Fixed Main sections hiding unrelated widgets when the client recreates widget wrappers. Added Show all controls.
- Added stash quantity reserves, listed-only deposits, explicit depot box destinations, a preview and transfer report.

## 1.7.2 preview

- Added per-profile backpack destinations, item protection, a move preview and verified transfers. Stash All now checks protected IDs before queuing and moving items.

## 1.7.1 preview

- Added per-profile thresholds for item counts, active ammunition and free capacity. Optional hunt pause waits for three critical scans and a clear screen.

## 1.7.0 preview

- Added shared visible inventory counts, equipped items, open bag and quiver totals, free capacity, profile watch lists and a copyable snapshot.

## 1.6.6 preview

- Added a Knight module with adjacent targeting, optional short chase, editable melee attacks, taunt and low-health defense. Inventory and supplies are next.

## 1.6.5 preview

- Moved Paladin combat and gear management into a class module. Added optional exact-name boss swapping, separate quiver targets and range controls. Pausing the hunt suspends gear management.

## 1.6.4 preview

- Added class-specific action lists with item fallback, rotation import, preview, priority and cycle modes.
## 1.6.3 preview

- Added optional Rookstayer attack and healing words, editable prioritized rotations and per-client casting limits.
## 1.6.2 preview

- Added a dedicated Rookstayer module, three island target presets and a generator for separate per-client profiles.
## 1.6.1 preview

- Added five direct class choices, separate attack limits and spike switches, and optional starter rotations. Existing saved rotations take precedence.

## 1.6.0 preview

- Four top tabs and expandable Main controls for narrow sidebars.
- Confirmed rope and dig recordings, assisted tool use, bounded crossing retries, same-floor nearest waypoint selection and blocked-path pauses.

## 1.5.0 preview

- Added Combat tab and independent saved rotation lists for Paladin, Knight, Druid and Sorcerer. A custom rotation replaces the built-in offensive spell and rune choices while enabled.
- Coordinated Paladin, TargetBot, ammo and support spell attempts. Added a switchable HP spike guard and session totals from supported English outgoing hit messages.
- Kept the cavebot_1.4 installation directory so existing local storage and profiles remain in place. No storage migration required.

## 1.4.2
- Added generator and searchable offline hunt directory for 28 regional presets.

## 1.4.1
- Indexed exact targets, bounded wildcard parsing and caching, and added stationary profiles.

## 1.4.0
- Added shared hunt controls, maintained six-tile crowd scanning and introduced an optional read-only Lua desktop monitor.

## 1.3
- Imported the user's existing OTClient profile as the starting point.
