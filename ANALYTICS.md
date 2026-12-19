# Session analytics • 1.9.0 preview

## Install on Windows

Close the game. For a fresh profile, extract an individual ZIP into its matching versioned folder under bot. For the full bundle, copy the desired versioned folders directly into bot. Select the folder containing main.lua. Check the class, HP, gear and hunt settings before starting. Keep older installations separate.

**Updating 1.8.6 only**. Copy your existing folder, for example 1.8.6_Knight_03, to 1.9.0_Knight_03. Merge the files from the matching folder in the Analytics Update ZIP into the copy. Replace matching files. For the unversioned cavebot_1.4 profile, back it up and use the cavebot_1.4 patch instead. Keep your storage and routes. The patch alone cannot run.

## Record a hunt

1. Open **Main → Analytics**. Keep the same backpacks and quiver open for the hunt. Under **Supply prices**, enter each supply's item ID and cost per unit in whole gp, one per line. Get IDs from **Inventory → All visible items**. For example, `1234|50` means 50 gp each for ID 1234. Replace both example numbers. Use zero for ammo you value at zero. Save before starting.
2. Click **Start session**, then **Name hunt**. Give the run a recognizable name like “Svargrond, bow, AoE”. Only the analytics clock starts. Hunting controls remain independent. The sidebar shows active time, XP/h and estimated profit/h.
3. Check **Live report** after a few kills. **Price new drops** fills in unknown names. Replace each question mark with a unit value, leave it unchanged to skip, or use zero to ignore that item. Changes reprice the current hunt. Gold, platinum and crystal coins start at 1, 100 and 10,000 gp. **Loot prices** replaces the entire price list. Save existing lines you want to keep. Limits are 400 loot names and 48 supply IDs.
4. Use **Pause / resume** before banking, shopping, switching bags or taking a break. Pausing analytics leaves combat, movement and Collections running. A reload, character change or detected clock jump over 15 seconds leaves the unfinished record paused. Resume manually.
5. If needed, open **Correct totals** just before finishing. Enter `85000|12000` to set the full run's loot to 85,000 gp and expenses to 12,000 gp. Use `auto|12000` to override costs only or `auto|auto` to restore both estimates. A manual total stays fixed until changed.
6. Click **Finish + save**. **History** keeps the last 20 runs per character in the profile. Use separate profile folders for simultaneous clients and characters with identical names on different worlds.

## Compare and export

**Compare last two** shows the older run first and the newer run second. For other runs, find their numbers in **History**, enter two numbers like `4,7` in **Choose hunts**, then click **View saved**. Change equals the second hourly rate minus the first. For a single report, enter one number. Copy the text from the report window to keep it outside the client. Saved reports retain their original valuations.

Compare runs of similar duration using the same prices. For example, 200,000 net XP in 30 minutes gives 400,000 XP/h. If loot was 85,000 gp and costs were 12,000 gp, the run earned an estimated 73,000 gp, or 146,000 gp/h.

## Reading the numbers

- Active time includes travel, waiting and combat while recording. Net XP uses changes in character experience, including losses. DPS averages outgoing damage over the full recorded time. HP lost can include environmental damage.
- English loot lines count as observed kills. Party drops, repeated messages, missed lines and items left behind affect the estimate. The report lists damage by target, hits, mean hit and kills by species. It recognizes explicit personal attack messages. Check the first few against your server log. A working message callback with an unfamiliar format may still show zero.
- Loot is valued by exact lowercase name, then by removing a trailing s. Set irregular plurals separately. Each detail category keeps up to 200 names before grouping additional entries. No live market prices are fetched.
- Supply use estimates decreases across visible gear, bags and quivers for configured IDs. Moving items out of view can look like use. Summoning or looting supplies between scans can hide consumption. Changes in bag coverage and detected shop, stash or organizer operations skip uncertain intervals. Account manually for other expenses such as fees or imbuements.
- Estimated profit equals valued drops minus configured expenses. An asterisk flags partial coverage. A question mark means unavailable. Missing prices are excluded. Check the detailed report before comparing profits. You can record XP and damage without supply prices.

## Verification

Run `lua tests/session.lua` from the project root. In Origins, check one short hunt against the character XP panel, a known damage line, a stack decrease and a coin drop. Confirm that pause excludes a restock and the saved report survives a reload. Live validation is pending.
