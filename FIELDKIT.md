# Field Kit

Open **Main → Field Kit** or **Overview → Field Kit** on wide screens. Select a tool. Back and Next page through longer lists. Reopen a tool to refresh its snapshot. New automated features start disabled.

For a clean install use the versioned profile folder under bot. For the cumulative update, close Origins, copy the 1.9.38 profile to the matching new version and merge the matching folder from the update archive. Preserve the original. The update excludes routes, target configurations and saved storage. Reapply personal Lua edits separately. Test in a safe location first. The examples are simulations, and live server words, item IDs, prices and cooldowns need verification.

## 1.9.29 • Loot valuation

Use Loot values to enter item ID, price, weight in ounces, disposition and name. The opt-in gp/oz filter narrows existing loot choices. Unknown IDs, ungraded non-stackable gear and recognized Rare+ pass through. Keep protects the ID. Sell and stash label recommendations only. Analytics uses these prices when no session price exists. Rare sightings record observed candidates, not confirmed pickups.

## 1.9.30 • Spell builder

Use Spell builder to create up to 24 offensive rules in each of three presets per character and vocation. Select a row to change words, mana, cooldown, range, enemy count, target or HP floor. Move up changes priority. Imports copy the saved custom rotation into an empty preset. Enable the row, save, then arm Builder. Stop competing controllers first. Pausing stops this controller.

## 1.9.31 • Druid support and ice

Select Druid, then open the Druid page. Configure exact ally names and thresholds, for example Alice,65. Enable Ally healing and arm Druid to prioritize the lowest eligible visible ally in range. The list is a whitelist, not automatic party detection. Turn Offense off for support only. Adjust ice rules and heal words to match Origins. Preview sends no spell.

## 1.9.32 • Sorcerer elemental rotation

Select Sorcerer and open its page. Configure monster,energy or monster,fire overrides and monster,hold exclusions. Unlisted targets follow Default. Cheap finisher uses the lowest mana single strike at the chosen target HP. The module uses your assignments and never assumes server resistances. The controller does not move the character.

## 1.9.33 • Bestiary planner

Search by creature, region or your hunt spots. Open goals sorts the smallest confirmed remaining counts first. Choose a creature, verify its count with the in-game tracker, then use Confirm kills. Selecting an area shows other creatures there. Skip done reuses the existing task and material exceptions. The regional lists are reference data, not verified Origins spawns.

## 1.9.34 • Route map and inspector

Open Route_Map.html offline to inspect a local CaveBot file by floor, pan, zoom, append points and copy the edited text. Keep a backup. The in-client Route inspector flags missing labels, long gaps and invalid coordinates. Selecting a point opens TibiaMaps online. Neither tool executes or changes your active route.

## 1.9.35 • Quest preparation

Search all 390 guides by name or place. Pin a guide and open its walkthrough directly. Compare a saved packing list against visible inventory, one ID,quantity,label row per item. Reference notes are separate from your confirmed requirements. Landmark bearings are straight offsets. Selecting one opens TibiaMaps.

## 1.9.36 • Boss and daily timers

Combine Collections boss cooldowns with custom rolling daily reminders. Log completion after claiming a reward. Reminders post once per due time per session in the Main Field Kit label. They require a client clock and do not claim rewards or infer server reset schedules.

## 1.9.37 • Equipment planner

Create up to three plans per vocation. Capture empty slots copies worn gear only into blank plan rows. Edit a slot to enter item ID, required level and price. Compare worn gear and open bag contents without equipping anything. Costs cover missing priced pieces. Check unknown prices and hidden bags separately.

## Before testing 1.9.39

Use one controller at a time. New controllers share Combat's HP floor, mana reserve and attack lock. Pause hunt and entering a protection zone where detected disarm Field Kit spells. Use Stop kit spells on the Field Kit overview to stop only its controller. The Druid and Sorcerer pages require the matching selected class. A named ally is not necessarily a party member. Confirm all spell words, targeting behavior, ranges and cooldowns in game before a hunt.

For named run comparisons, use Dashboard → Analytics to start, name, finish and save at least two sessions. The offline map is a route diagram. It shows neither terrain nor whether the path is walkable.

## 1.9.38 • Hunt analytics

Open Hunt analytics to compare saved runs by name. Cycle XP, estimated net profit, kills and HP lost per hour. The time filter uses measured minutes. Click a row for a breakdown. Export CSV opens copyable text. Excluded incomplete measurements stay blank. The Field Kit overview now groups all ten tools and links to existing backpack and resupply screens.

## 1.9.39 • Origins live test preparation

Open Main → Field Kit → Origins checks for a local startup report. CaveBot and TargetBot start off. Pause hunt immediately disarms Field Kit spells. Missing protection zone readings also disarm them. See [the test guide](LIVE_TEST.md).
