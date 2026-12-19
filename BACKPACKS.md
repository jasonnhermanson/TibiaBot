# Backpack organizer • 1.9.8

## Dashboard picker

1. Pause hunting. Open your own bags, then click **Main → Backpacks** or **Dashboard → Backpacks**.
2. Click **Pick bag** repeatedly until you see the destination name, ID and free slots. Close extra copies of the same bag type.
3. Click a category and enter only its item IDs. The title confirms the destination. Saving assigns the whole category to this bag. Clear the list to remove the assignment. Repeat for each category. **Bag IDs and contents** lists item IDs.
4. Check **Protected IDs**, then **Preview bags**. Review the proposed moves and skips. **Sort preview** starts the reviewed batch within 60 seconds. **Stop sorting** cancels pending moves. No closed bag is opened.

## Sidebar setup

1. Pause the hunt. Open only your own source and destination bags. Close unrelated windows, including bags opened inside a depot or on the ground. Client window names and item IDs cannot prove ownership.
2. Under **Main → Backpacks → Bag IDs**, find the destination ID in brackets after its name. The numbers underneath are the item IDs inside. Use a different bag type for each destination. Two open bags with the same destination ID are ambiguous.
3. Enter any upgrade gear or other items that should stay in place under **Protected IDs**. Separate IDs with spaces, commas or newlines. All copies of that ID are covered regardless of rarity. Clear the field to remove manual locks.
4. Choose **Potions bag**, **Ammo bag**, **Equipment bag**, **Products bag** or **Valuables bag**. Enter the destination ID first, followed by item IDs. For example, if bag 2854 should receive items 236 and 237, enter `2854,236,237`. Verify IDs in your client first. Only assigned IDs move. Leave a category empty to disable it. Settings are independent per profile.
5. Choose **Preview bags** and review the moves and skipped items. Close the preview, then press **Sort / Stop** within 60 seconds. Press again to cancel remaining moves. The organizer checks both source and destination counts after each transfer. It cannot undo a request already sent to the server.

## Protection and limits

| Item | Sorting | Existing Stash All |
|---|---|---|
| Protected ID or learned Paladin weapon | Never | Never |
| Assigned potion, ammo, equipment or valuable | Explicit route only | Never |
| Learned ammo or legacy Extra keep ID | Explicit route only | Never |
| Assigned creature product | Explicit route only | Existing stash eligibility rules apply |

The **Bag IDs** report marks manual and learned weapon locks with [locked] and other shared exclusions with [keep]. The stash tool retains additional potion and ammo checks. Locks apply to the organizer and stash only. They do not change equipping, combat, item use or the game's manual controls. The shared Lua check for future disposal tools is `Bags172.protected(itemId)`.

The organizer recognizes open windows with bag or backpack in the English name and filters known loot, depot and quiver windows. It does not move containers, equipment directly from worn slots or contents of closed bags. Each planned stack reserves one free slot. Full destinations are skipped even when a partial stack might fit. Up to 100 stacks can be previewed per batch. A changed bag, replaced stack, active attack target or unconfirmed transfer stops the run. Stashing and sorting cannot run together. The Paladin gear manager waits during sorting. If the client replaces item objects after a transfer, preview again before continuing.

Test with inexpensive items first. Only simulated client behavior has been verified.
