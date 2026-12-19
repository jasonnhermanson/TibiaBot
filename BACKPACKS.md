# Backpack organizer • 1.7.2 preview

Close the client before upgrading a 1.7.1 profile. Copy main.lua, organizer.lua, stash_fast.lua and the classes folder from the update into the bot profile. Merge the classes folder so its other files stay in place. Repeat for each client you use. Back up personal Lua edits first. The patch contains no routes, target lists, class settings or storage.

## First sort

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
