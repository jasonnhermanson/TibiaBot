# Collections • 1.9.22

**Main → Quests** now covers 366 entries. Select a category and title, then use Steps or Walkthrough. See [route details and limitations](JOURNAL.md#using-the-366-entry-catalog).

Use the [dashboard update instructions](DASHBOARD.md#install-and-check). Keep the collection folder when merging the update. Each character has its own journal in its profile. Use separate folders for identical names on different worlds.

Use **Main → Bot Journal** or **Dashboard → Collections → Bot Journal** for the [card interface](JOURNAL.md). The older controls below remain available as a fallback.

## Classic Collections

**My progress** shows active and finished tasks, next quest steps, tracked material shortages and boss timers. Use **Back** and **Next** for more controls. Clicking Collections in the left menu returns to the journal home.

### Outfit guide

Search by outfit, item or NPC. Choose an outfit and open its guide or **Missing items**. The guide is a standard Tibia reference for 14 outfits. It covers selected access notes and materials. It cannot verify your unlocks. The **Mark outfit done** flag is personal and leaves material locks untouched.

Click any material to edit its counts. For instance, in Druid → demon dust, save `30|100` to record 30 of 100 set aside. To count open bags too, append a third field with the numeric item ID from your client. In this mode the first value is the amount set aside outside open bags and tracked stash. Each linked ID shares bag inventory with existing Material report goals in label order. An asterisk means open bag stock was unavailable. Record manual quantities only once per assignment. The shopping list distinguishes uncounted requirements from measured shortages.

Linking an ID creates a goal in Outfit materials and protects it from NPC sales and box deposits until the stored amount meets the goal. Some common materials also have starter source creatures for hunt suggestions. Check the source list in Outfit materials. Saving only two fields again removes that link and its protection for this entry. Use the existing Outfit materials editor for additional server items and outfits.

### Stash tracking

1. Link each material once using the item ID from Origins. For example, for demon dust enter `0|100|ID` with the numeric ID in place of ID. The first number counts only separately reserved items outside your open bags and tracked stash. If upgrading, subtract any quantities previously entered manually before importing the same stock.
2. Run **Stash All / Stop** as usual. Eligible outfit items may now enter chest 28750. Manual locks, keep IDs, reserves, deposit filters, potion and ammo rules still apply. Use **Protected IDs** to keep a material in your bag. Named depot boxes never credit the stash.
3. **Material report** shows the amount assigned from stash. **Ready ~** means a goal uses estimated stash quantities. A stack is counted once across goals in label order. The guide marks materials ready and leaves outfit completion to you.
4. For earlier deposits, manual moves, withdrawals or turn-ins, open the game stash and choose **Collections → Read stash**. Review the draft carefully. Widget counts may be capped or differ from displayed totals. Only saving updates listed IDs. Missing and duplicate entries are ignored. If Origins hides item data, use **Stash counts** and enter `itemID|total`. Set an ID to zero to clear it. Omitted IDs remain unchanged.

Counts are local to each character and profile. A matching decrease in the source and open bags after a stash request is evidence of a transfer. The bot cannot independently confirm server acceptance. Avoid other inventory changes during a run. A stopped or failed run may need reconciliation. Stash counts persist for later links and are independent of per-outfit allocations.

### Grizzly Adams

Open **Task library**. Search a creature or boss and choose a preset. Review the confirmed count, target and qualifying creature names before saving. These 40 examples use standard Tibia values. Saving tracks the task locally. Accept and turn in tasks with the NPC. The existing Grizzly tasks editor supports other server tasks.

A tilde means the estimate includes local loot messages. **Verify** means the estimate reached the goal. Use **Task details** to compare observations with confirmed progress. Changing a confirmed count clears the pending observations for that task. Changing only the goal keeps them. Use **Confirm progress** to reconcile even if the confirmed count did not change.

### Quest log

Choose **New quest**, type a title on the first line and one step per following line. Click individual steps to check or reopen them. **Edit steps** preserves lines marked `[x]`. This is a manual checklist. It does not read the server's quest flags.

### Reference data

The guide uses factual material counts and task targets from [TibiaGG's Killing in the Name of…](https://tibia.gg/en/wiki/killing-in-the-name-of) and its outfit quest pages. Confirm requirements with Origins NPCs. No server-specific catalog was available.

[Assassin](https://tibia.gg/en/wiki/assassin-outfits-quest) · [Barbarian](https://tibia.gg/en/wiki/barbarian-outfits-quest) · [Beggar](https://tibia.gg/en/wiki/beggar-outfits-quest) · [Citizen](https://tibia.gg/en/wiki/citizen-outfits-quest) · [Druid](https://tibia.gg/en/wiki/druid-outfits-quest) · [Hunter](https://tibia.gg/en/wiki/hunter-outfits-quest) · [Knight](https://tibia.gg/en/wiki/knight-outfits-quest) · [Nobleman](https://tibia.gg/en/wiki/nobleman-outfits-quest) · [Norseman](https://tibia.gg/en/wiki/norseman-outfits-quest) · [Oriental](https://tibia.gg/en/wiki/oriental-outfits-quest) · [Pirate](https://tibia.gg/en/wiki/pirate-outfits-quest) · [Shaman](https://tibia.gg/en/wiki/shaman-outfits-quest) · [Warrior](https://tibia.gg/en/wiki/warrior-outfits-quest) · [Wizard](https://tibia.gg/en/wiki/wizard-outfits-quest)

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

**Material report** allocates open bag stock once across goals in label order. Allocate stored stock only once too. Outstanding goals keep their sources targetable until separate reserves and estimated stash stock meet the requirement. Keep stash totals current after manual changes.

**Suggest hunts** ranks spots by distinct unfinished goals. A task with two matching species earns one point. Shared materials count once per missing ID. Open bags reduce shortages. Boss goals with an active timer are omitted. Regional matches may span multiple caves. Verify local spawns and access before traveling. This report does not change routes.

## Data and testing

The 14 starter spots are editable in the Lua source. Use My hunt spots for local additions. The broader regional index is a deduplicated adaptation of [the regional catalog and its sources](https://github.com/jasonnhermanson/TibiaBot/blob/main/regions/catalog.json), including [TibiaGG](https://tibia.gg/en/wiki/hunting-places) and TibiaWiki, under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). Regenerate with `python scripts/collection_regions.py`. Run `lua tests/collections.lua` and `lua tests/run.lua` from the project root. Live Origins validation is pending.
