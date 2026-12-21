# 1.9.39 dashboard

Click Sections to collapse navigation. Use >> to expand it. Hover over an icon for help. Open Dashboard returns to the last rail selection. On Overview choose Edit favorites, uncheck a shortcut, check another and select Done. Up to five shortcuts are saved per profile. Reset favorites restores the defaults. Changing a favorite never starts a hunt.

The crest identifies the selected class. HP and MP show percentages. XP shows progress to the next level when exposed by the client. Live combat shows the current target, spell controller state and shared attack delay. Individual spell cooldowns can last longer. The overview reads these values without issuing combat commands.

Overview groups hunt controls, favorites and combat information on wide displays. Resize switches widths. Smaller windows use Back and Next. Main → Quests opens the [regional guide](GUIDES_1.9.39.md). Use Dashboard to return home or Classic for the earlier quest tools.

Close the client before upgrading. Duplicate your 1.9.28 profile, rename the copy to 1.9.39 keeping its class and slot, then merge the matching update folder. Keep your original as a backup. Test navigation, portrait, bars and session readouts in town before hunting.

# Floating dashboard • 1.9.22 preview

**Main → Quests** now covers 366 entries. Select a category and title, then use Steps or Walkthrough. See [route details and limitations](JOURNAL.md#using-the-366-entry-catalog).

Open **Main → Bot Journal** or **Dashboard → Collections → Bot Journal** for the [journal](JOURNAL.md).
The dashboard uses the same native window factory as the TargetBot creature editor. The 1.9.2 Rookstayer screenshots confirm the native window and Combat pages render on Origins. Spell casting still needs a live check. This is a client window, independent of the width of the bot sidebar. It requires the enabled Lua bot.

## Install and check

In 1.9.1 the launch buttons were on Cave. Version 1.9.2 and later put them directly below Show all controls on Main for every class.

1. Close the client. For a fresh install, extract an individual ZIP into its own named folder under bot. For the full bundle copy your chosen profile folders directly into bot. The selected folder must contain main.lua, cavebot.lua and the dashboard folder. Keep your existing profile as a backup.
2. **Updating 1.9.0 through 1.9.21**. Copy your existing profile to the corresponding 1.9.22 name. For example, copy 1.9.21_Rookstayer_02 to 1.9.22_Rookstayer_02. Merge the matching folder from the Dashboard Update ZIP into that copy. Replace matching files and keep all subfolders. Back up an unversioned cavebot_1.4 profile and use its matching patch folder instead. The patch cannot run alone. Keep 1.3 separate.
3. Select the 1.9.22 profile. At a safe location with hunting stopped, open **Main → Open Dashboard → Overview → Check window**. Opening or checking the dashboard sends no hunt commands.
4. Look for the width, height and sidebar callback count along the bottom. Try **Resize**, then drag the title bar, close and reopen. The default is 906 × 750 with three columns at widths of 790 and up. Resize switches to a 700 × 750 compact preset with two columns. They shrink to fit the game area. Drag and position persistence depend on the client. Use **Center window** to reset the location.
5. Click **Analytics → History** to check a non-combat control. With no saved hunts the analytics status should show “No saved hunts”. If the count is zero or controls are missing, keep the original sidebar. Report the exact UI status and a screenshot of the first page.

## Dashboard layout

The left column holds sections and live session statistics. The right pane shows health, mana and the current controls. Below 600 pixels of window height the meters and session panel collapse. Overview still shows the percentages and session readouts. The live status stays above the bottom buttons. Use **Collections** to open the [field journal](COLLECTIONS.md).

## Game Interface

Open **Main → Game Interface** or choose **Game Interface** on the dashboard with the native five-column grid under Store visible. The page reads captions from game tooltips, text or widget IDs. Numbers follow the original grid from left to right, top to bottom. Use **Next** for remaining buttons. Hover for the original location. Select the page again to refresh.

Clicking a linked entry closes the dashboard and calls the original game button once. Entries marked **[native]** need the original button because the name or enabled click handler was unavailable. A missing or ambiguous grid offers a retry. This feature requires Origins to expose the panel and its callbacks to Lua. The optional D and B shortcuts are independent and can stay off.

## Live hunt status

Every page refreshes the line under the heading once per second. It shows manual pauses, waypoint recording, empty routes, route waits for combat or loot, protection zones and target availability. Rookstayer HP rest displays current HP and resume HP. Mana reserve refers to offensive spells. An attack cooldown alone does not stop route walking. Spell reports describe local decisions and attempts. The client may reject a cast without exposing the reason.

**Settings → Store shortcuts OFF** tries to append D (Dashboard) and B (Backpacks) to two free cells in the five-column grid under Store. It requires an exposed Store label, grid geometry and widget creation. Click again to remove them before reloading. On incompatible clients use Main → Open Dashboard or Main → Backpacks. Existing buttons keep their original functions. This integration has only been simulated.

See [Backpacks](BACKPACKS.md) for destination selection and sorting.

## Rookstayer chase and rest

**Exploring manually?** Press **Pause hunt** first. This stops the route and targeting, switches chase off and lets Auto heal continue. Independent macros may still move you. A step already sent may finish.

- **Main → Rook chase OFF** or **Combat → Chase OFF** enables pursuit when clicked. Chase starts off every reload. Turning it off limits automatic selection to adjacent monsters, blocks TargetBot loot walking and disables Move to aim. CaveBot routes continue separately.
- **Targets** selects Battle list (visible monsters on this floor, even outside your profile) or Profile (your Target rules). Switching lists never enables chase.
- **HP rest ON** holds route walking, pursuit and offensive spells at or below **Rest at** (default 40%). It releases at **Resume at** (default 70%). Click either percentage or enter both as `50,85`. Use whole percentages from 1 to 100 with resume above rest. Healing and adjacent weapon attacks can continue.
- During HP rest, enabled Auto heal keeps requesting heals until Resume at, even above the usual healing threshold. Outside rest, attacks can use gaps between heals when cooldowns, mana and spike protection permit. A manual pause stays paused.

## Rookstayer autocasting

Open **Main → Combat controls**. Leave **Actions** off when using the Rook spellbook. The HP tab skips Rookstayer spell rows.

1. Choose **Edit heal spell**, enter the exact words you normally type, save, then click **Auto heal OFF** to turn it on. The default repeats at or below 75% HP. Click **Heal at 75% or less** and save a whole number from 1 to 100. Both 85 and 85% work. Leave **Always heal OFF** to use the threshold only. Turning it on also requests heals above the threshold, including at full HP. Editing the percentage preserves both switches. At low HP, healing takes priority over attacks. Healing continues during Pause hunt. Turn Auto heal off to stop it.
2. Choose **Edit Fire Wave**, enter the exact words that cast it on your server and save. Enable **Auto Fire Wave** and **Targeting**. Wave replaces basic attacks and the Rook rotation without erasing them. Enabling Auto attack switches back. Saving new spell words disables that spell until you enable it again.
3. **Heal interval** and **Attack interval** set minimum milliseconds between requests. The starting settings are 1100 and 2100 ms. Adjust for your server. **Wave range** cycles from 1 to 7 tiles and starts at 3. **Rook spell limits** controls the HP threshold and mana reserve. A reserve of 20% holds attacks when mana is at or below 20%.

## Aiming waves and beams

**Rookstayer with Fire Wave already configured**. Leave Auto Fire Wave on. Aiming is automatic. Under **Main → Combat controls**, enable **Chase**, then **Move to aim** for repositioning. The separate Spell list switch is only needed for extra spells.

**Other waves and beams**. Use **Add wave** or **Add beam** once per learned spell. Type just its casting words. Open **Edit waves + beams** to review the rows, then enable **Spell list** and **Targeting**. Use this list instead of Actions or a custom rotation. On Rookstayer, the list and Auto Fire Wave can work together. A duplicate word in the list overrides the Fire Wave entry. Other classes can find the same list under Combat or Main → Wave aim. Spell lists are saved per class within each profile. Movement and the list start off after reload.

The editor accepts up to 12 distinct rows. Each row contains words, shape, cooldown in milliseconds and mana cost. These are example settings, not verified Origins values.

```text
test wave|13355|4100|30
test beam|beam6|4100|20
```

- Each digit describes a centered row, starting one tile in front of you. For example, 13355 means widths of 1, 3, 3, 5 and 5 tiles. Use odd widths 1 through 9 and up to nine rows. A beam6 is one tile wide for six tiles.
- **Add wave** starts with 133 and **Add beam** with beam5. Both start with 4100 ms and zero estimated mana. Set real values for cooldown and mana reserve checks. **Fire Wave shape** changes the separate Rook preset, which uses 1335555 capped by Wave range (three rows initially).
- With a living monster targeted, the bot compares eligible spells against living monsters visible on the same floor. It scores all four directions by estimated hits, including monsters outside the target list. Ties favor staying put, then including the target, keeping the current facing and finally list order. It turns and rechecks before casting. A visible player prevents the cast. Line of sight is checked when the client exposes it.
- **Move to aim** considers up to eight neighboring tiles while TargetBot is fighting. It takes one pathable step only for a higher score, avoiding occupied tiles and increases in adjacent monsters. It waits for movement to settle and recalculates. It does not plan multi-step detours. Rookstayer pursuit takes priority until melee range, then aiming can reposition. It does not request aim steps while looting, recording, paused or below the attack HP floor. Existing movement from other modules may continue. Terrain checks depend on available client APIs.
- The aim readout reports estimated direction and hit count, such as E x3. A request does not prove a server hit. Verify range and shape on a familiar group before enabling movement.

## Using the window

- **Compact sidebar** hides collapsible groups for this load only. **Restore sidebar** in Main always brings them back. Closing the dashboard leaves existing activity running. **Combat controls** in Main opens the Combat page directly.
- **Overview** shows health, mana, supply status, XP and profit rates. Start both uses the profiles selected in Cave and Target. Target only stops the route. The targeting switch changes TargetBot independently. Turning it off can leave the route running.
- **Pause hunt** stops route and targeting, requests a walking stop and cancels a monster attack. It does not stop independent tools, HP, recording, inventory jobs or analytics. Use the client's bot Off switch to disable the entire profile.
- **Combat** follows the selected class. **Equipment** includes Paladin loadout controls when applicable, inventory and rarity inspection. **Targeting** opens the native rule editor and includes staking. Highlight the rule in Target before editing. **Navigation** controls route playback, recording, nearest waypoint and auto tools. Recording appends to the selected route.
- **Inventory** groups bags, supplies, stash and trade. **Collections** and **Analytics** open their respective controls. **Settings** includes classes and monitor controls. Use Back and Next for additional pages. Tooltips depend on client support.
- The dashboard shares existing buttons and status labels. Use the original tabs for profile selection, waypoint lists, HP, inline text inputs, Tools and any missing controls. No new copy of the combat or route engine runs.

## If the window fails

| Main status | What to check |
|---|---|
| UI: style | Check dashboard/window.otui and its folder location. |
| UI: window | The native window factory or custom style could not open. Try the Target rule editor for comparison. |
| UI: controls | The native window opened but child widget creation failed. |
| UI: screen small, size or size limited | Enlarge the game window and try again. Minimum dashboard size is 540 × 430. |
| UI: show, overview, section, draw or refresh | Keep using the sidebar. Note which page you opened. |
| Use sidebar (UI) | Check dashboard/window.lua and reload the profile. |

The simulation in tests/dashboard.lua checks commands, pagination, class sections, window limits, missing APIs and recovery. It uses simulated widgets and does not render the Origins theme.
