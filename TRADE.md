# NPC trade and restocking • 1.7.6 preview

In 1.9.14 use **Dashboard → Inventory → NPC shop cards** for settings and order forms. The line format below applies to the fallback editor. See [the journal](JOURNAL.md#finding-the-menu-and-suggestions).
## Install over 1.7.4

Close Origins and back up the profile. Merge the contents of the matching class folder in the update into the existing profile. Preserve the cavebot and classes subfolders. Leave storage and your route and target profiles intact. The stock cavebot_1.4 folder has a separate patch. Custom slot numbers should keep their current control.lua. For a clean install, extract the individual profile into bot so main.lua is directly inside the versioned class folder. The complete bundle contains five separate profiles. No 1.7.5 install is required.

## Test one manual purchase

1. Pause both engines. Keep your carried bags open. Close depot windows, corpses, ground bags and unrelated containers. Open a merchant's trade window manually.
2. Open **Main → NPC trade → Shop prices**. Verify the item ID, direction and price. Use the server's displayed currency. A missing API or duplicate price entry prevents the corresponding order.
3. In **Shop orders** type one line per ID. For example, if you have 49 of ID 268 and the NPC charges 50 each, use `buy,268,50,50`. Set **Spend limit** to 50. This permits a one-unit test under those conditions.
4. Use **Preview buy**. Check the item, quantity and total. Close the preview and click **Confirm / Stop** within 30 seconds. Press again to stop future batches. Check **Trade report** and the game inventory before repeating.
5. **Preview sell** uses the same confirmation button. A new preview replaces the old one. No route sells items.

## Rules and limits

| Example | Meaning |
|---|---|
| `buy,268,250,50` | Buy enough to reach 250 visible units if the unit price is 50 or less. |
| `sell,5021,20,10` | Sell eligible units above 20 if the offer is at least 10 per unit. |

Examples are illustrative. Replace IDs and prices with the actual offers. Enter at most 24 unique IDs. The buy budget starts at zero and applies to the whole manual batch or the entire armed route session. Proceeds never increase the budget. Preview excludes unavailable or out-of-limit manual orders. Review every line. A purchase above the total budget is blocked. The script does not read your bank balance.

Only listed, eligible stackables can be sold. Equipped and quiver items, containers, learned weapons and ammunition, protected backpack IDs, extra keep IDs, recognized potions, positive stash reserves and numeric supply alerts block sales. The merchant's reported sellable quantity must match the visible bag count. Trading works by ID, so never list IDs shared with valuables. The client cannot select a particular rarity by ID. The inventory scanner cannot identify ownership of an open bag or count hidden contents. Closed bags can cause overbuying.

Each request is limited to 100 units. The next batch waits for the expected item count change. A mismatch, timeout, bag change, attack target or changed offer stops the run. A sent request cannot be recalled. A count change does not prove the exact currency charged. Avoid manual inventory changes during a trade.

## Optional restock route

Start with a copy of a known working route. Use **Cave → Editor → restock** with value **check** at the hunt exit and **buy** at the merchant. Use ordinary Label and Go to label actions for the branch. The following is an outline. Insert your own tested walking, stairs, rope and shovel waypoints at each indicated location.

| Order | Action | Value or purpose |
|---|---|---|
| 1 | label | TBHunt |
| 2 | Your hunting waypoints | End at a known exit |
| 3 | restock | check |
| 4 | gotolabel | TBHunt |
| 5 | label | TBShop |
| 6 | Your outbound waypoints | Stop within three tiles of a single merchant |
| 7 | restock | buy |
| 8 | Your return waypoints | Walk back to the start of the hunting loop |
| 9 | gotolabel | TBHunt |

Use one merchant per route. Set **Merchant name** exactly. **Check route** validates the order and shows thresholds. It cannot validate map paths or NPC access. Numeric low thresholds under Supplies are used for matching buy IDs. Others default to 25% of the target rounded down. The threshold must be below the target. Ammo and cap keywords do not trigger shopping. The check happens at the waypoint, not in the middle of a fight.

Pause the engines, disable supply auto-pause, close the shop and open all needed bags. Select the start of the loop. Click **Restock OFF** to arm, then **Start both**. Arming authorizes purchases for the listed buy orders up to the session budget. On a low reading the bot jumps to TBShop, follows your path, says hi and trade, tops up all buy orders, closes trade and follows the return path. Otherwise it repeats TBHunt. Missing or ambiguous offers, a changed route, insufficient budget or a missing merchant pause CaveBot. TargetBot can remain on. Use Pause hunt to stop both.

For a first test use a small spend limit and one inexpensive order. Check the live client before unattended use. The NPC adapter was tested with simulated callbacks. Server-specific menus and custom trade protocols have not been validated.
