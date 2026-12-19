# Floating dashboard • 1.9.2 preview

The dashboard uses the same native window factory as the TargetBot creature editor. Origins support needs a live check. This is a client window, independent of the width of the bot sidebar. It requires the enabled Lua bot.

## Install and check

In 1.9.1 the launch buttons were on Cave. Version 1.9.2 puts them directly below Show all controls on Main for every class.

1. Close the client. For a fresh install, extract an individual ZIP into its own named folder under bot. For the full bundle copy your chosen profile folders directly into bot. The selected folder must contain main.lua, cavebot.lua and the dashboard folder. Keep your existing profile as a backup.
2. **Updating 1.9.0 or 1.9.1**. Copy your existing profile to the corresponding 1.9.2 name. For example, copy 1.9.1_Rookstayer_02 to 1.9.2_Rookstayer_02. Merge the matching folder from the Dashboard Update ZIP into that copy. Replace matching files and keep all subfolders. Back up an unversioned cavebot_1.4 profile and use its matching patch folder instead. The patch cannot run alone. Keep 1.3 separate.
3. Select the 1.9.2 profile. At a safe location with hunting stopped, open **Main → Open Dashboard → Overview → Check window**. Opening or checking the dashboard sends no hunt commands.
4. Look for the width, height and sidebar callback count along the bottom. Try **Resize**, then drag the title bar, close and reopen. The initial request is 730 × 504, the larger preset is 906 × 592. They shrink to fit the game area. Drag and position persistence depend on the client. Use **Center window** to reset the location.
5. Click **Analytics → History** to check a non-combat control. With no saved hunts the analytics status should show “No saved hunts”. If the count is zero or controls are missing, keep the original sidebar. Report the exact UI status and a screenshot of the first page.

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
