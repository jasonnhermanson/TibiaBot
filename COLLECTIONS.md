# Collections • 1.8.6 preview

## Install

- **Existing 1.7.7**. Close the client and back up the profile. Copy your profile folder, rename the copy to the matching 1.8.6 name and merge the contents of that folder from the Collections Update ZIP into the copy. Replace matching files and keep the new collection subfolder. For the unversioned cavebot_1.4 install use its corresponding patch folder. The patch alone is incomplete.
- **Earlier versions or fresh install**. Extract an individual ZIP into its own versioned folder under bot. Alternatively copy the desired versioned folders from the full bundle directly into bot. Each selectable folder must contain main.lua. Keep 1.3 separate.
- Select the new profile, confirm the class and check HP, route and targeting settings. Use a separate folder per simultaneous client. Each character name has its own journal within that folder. Use separate profiles for identical names on different worlds.

## First hunt

Open **Main → Collections**. Try **Read tracker** with the Bestiary Tracker visible. Review every proposed row before saving. This is a best-effort reader for visible, recognizable text. Ambiguous and truncated entries may be missing. If the client hides those widgets, use **Confirm progress** and type a line like `book|mammoth|120|500` with your actual numbers. Select **Suggest hunts**.

**Kill log** counts English “Loot of …” lines by creature for the session and across sessions. **New session** clears only session totals. Party loot, missing or repeated messages, different names and bonus events can make observations differ from server credit. Goals start counting observations when configured. At the estimated goal the report says **verify**. Confirming an entry replaces its count and clears that entry's pending observations. No event multiplier is applied.

**Skip done** starts off. When enabled, TargetBot skips confirmed completed species on new selections unless an unfinished task, material source or Bossiary goal still needs them. This can leave hostile creatures attacking you. Existing attacks and area damage are unaffected. The filter resets on reload or character change.

## Goal editors

Use one line per row. These numbers and item IDs are examples only. Use the names and requirements shown on your server. Each list editor replaces its entire list when saved. Removing a line removes the goal. Use **Confirm progress** for partial updates.

| Control | Example input | Meaning |
|---|---|---|
| Edit Bestiary | `mammoth\|120\|500` | Creature, confirmed kills, required kills |
| Grizzly tasks | `sea hunt\|10\|100\|sea serpent,young sea serpent` | Task name, confirmed, goal, qualifying species |
| Outfit materials | `druid addon\|1234\|100\|20\|demon` | Unique label, item ID, required, already set aside outside open bags, optional source species |
| Edit bosses | `lloyd\|1\|5\|60` | Boss name, confirmed, goal, cooldown minutes. Use zero for no automatic timer |
| Set boss timer | `lloyd\|15` | Minutes remaining for a configured boss. Zero clears it |
| My hunt spots | `my cave\|mammoth,winter wolf` | Custom location and species |

**Confirm progress** can also update existing tasks and bosses using `task|sea hunt|12|100` or `boss|lloyd|2|5`. The journal does not accept or turn in quests. Boss timers start from matching loot messages and use the local clock. Check actual eligibility in game.

**Material report** allocates open bag stock once across goals in label order. Allocate stored stock only once too. Until the stored amount meets each requirement or you remove that goal, its item ID stays protected from automatic stashing and NPC sales, and its sources remain targetable. Update the stored amount when you put supplies away or use them.

**Suggest hunts** ranks spots by distinct unfinished goals. A task with two matching species earns one point. Shared materials count once per missing ID. Open bags reduce shortages. Boss goals with an active timer are omitted. Regional matches may span multiple caves. Verify local spawns and access before traveling. This report does not change routes.

## Data and testing

The 14 starter spots are editable in the Lua source. Use My hunt spots for local additions. The broader regional index is a deduplicated adaptation of [the regional catalog and its sources](https://github.com/jasonnhermanson/TibiaBot/blob/main/regions/catalog.json), including [TibiaGG](https://tibia.gg/en/wiki/hunting-places) and TibiaWiki, under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). Regenerate with `python scripts/collection_regions.py`. Run `lua tests/collections.lua` and `lua tests/run.lua` from the project root. Live Origins validation is pending.
