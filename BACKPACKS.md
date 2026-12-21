# Smart inventory • 1.9.27

1. Pause the hunt. Open only bags you own, each with a unique type ID. Close bags opened on the ground or inside a depot. The client cannot prove ownership.
2. Open **Dashboard → Backpacks → View items**. Refresh the snapshot to see counts, locks and destinations. Item icons require UIItem support and sufficient width. The header warns at two or fewer free slots in any bag or below 100 capacity when available.
3. Select a destination and category. Choose visible items, enter an ID or drag items into **Main → Backpacks → Stage item IDs for rules** where the client supports an item tray. Select **Add staged IDs** and review before saving. The tray stores IDs for this session only.
4. For **Gold**, use **Add coin IDs** to select 3031, 3035 and 3043. Verify those IDs on your server. **Main → Tools → Exchange money** separately converts full stacks of 100 gold or platinum. It waits during previews and sorting. Stop auto sort to allow conversion.
5. For **Rare+**, choose a dedicated bag and **Save Rare+ bag**. Recognized Rare and higher tiers override ordinary ID rules. Locked IDs and learned weapons stay put. The sorter reads visible labels only. Unreadable tiers follow ordinary ID rules. Protect valuable IDs manually if rarity requires Look. Rare+ sorting is independent of the Target loot mode.
6. Use **Preview moves** for a manual review. For repeated sorting, choose **Auto sort OFF**, review the bags and rules, then **Start auto sort**. This authorizes all matching stacks in those bags, including future arrivals. The session checks every two seconds and verifies each transfer. Click **Auto sort ON** or **Main → Backpacks → Stop auto sort** to stop. A sent transfer cannot be recalled.

Auto sort starts disabled. It stops on combat, hunting, changes to the character or open bag set, a full required destination, or a failed confirmation. It never resumes automatically. Review the status before restarting. The older manual procedure follows.

# Backpack organizer • 1.9.17

## Dashboard picker

1. Pause hunting. Open only your own bags and close depot and loot windows. Open **Dashboard → Backpacks**.
2. Choose the destination by name and ID. If two open bags share that ID, close the duplicate or choose a distinct type.
3. Choose a category, select items from your open bags or use **Add by ID**, then **Save rule**. Check existing selections when reassigning a category.
4. Review protected IDs and **Preview moves**. Return to **Backpacks → Sort preview** within 60 seconds to run the reviewed batch.

## Sidebar setup

1. Pause the hunt. Open only your own source and destination bags. Close unrelated windows, including bags opened inside a depot or on the ground. Client window names and item IDs cannot prove ownership.
2. Under **Main → Backpacks → Bag IDs**, find the destination ID in brackets after its name. The numbers underneath are the item IDs inside. Use a different bag type for each destination. Two open bags with the same destination ID are ambiguous.
3. Enter any upgrade gear or other items that should stay in place under **Protected IDs**. Separate IDs with spaces, commas or newlines. All copies of that ID are covered regardless of rarity. Clear the field to remove manual locks.
4. Choose **Potions bag**, **Ammo bag**, **Equipment bag**, **Products bag** **Valuables bag** or **Gold bag**. Enter the destination ID first, followed by item IDs. For example, if bag 2854 should receive items 236 and 237, enter `2854,236,237`. Verify IDs in your client first. Only assigned IDs move. Leave a category empty to disable it. Settings are independent per profile.
5. Choose **Preview bags** and review the moves and skipped items. Close the preview, then press **Sort / Stop** within 60 seconds. Press again to cancel remaining moves. The organizer checks both source and destination counts after each transfer. It cannot undo a request already sent to the server.

## Protection and limits

| Item | Sorting | Existing Stash All |
|---|---|---|
| Protected ID or learned Paladin weapon | Never | Never |
| Assigned potion, ammo, equipment or valuable | Explicit route only | Never |
| Learned ammo or legacy Extra keep ID | Explicit route only | Never |
| Assigned creature product | Explicit route only | Existing stash eligibility rules apply |

The **Bag IDs** report marks manual and learned weapon locks with [locked] and other shared exclusions with [keep]. The stash tool retains additional potion and ammo checks. The built-in Tools drop, exchange and stacking macros also respect manual locks. They do not change equipping, combat, item use or the game's manual controls. The shared Lua check for future disposal tools is `Bags172.protected(itemId)`.

The organizer recognizes open windows with bag or backpack in the English name and filters known loot, depot and quiver windows. It does not move containers, equipment directly from worn slots or contents of closed bags. Each planned stack reserves one free slot. Full destinations are skipped even when a partial stack might fit. Up to 100 stacks can be previewed per batch. A changed bag, replaced stack, active attack target or unconfirmed transfer stops the run. Stashing and sorting cannot run together. The Paladin gear manager waits during sorting. If the client replaces item objects after a transfer, preview again before continuing.

Test with inexpensive items first. Only simulated client behavior has been verified.
