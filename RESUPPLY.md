# TibiaBot 1.9.38 • Resupply and depot

Open **Dashboard → Inventory → Resupply and depot**. Automation starts off and must be armed each session. Each client uses its own saved settings and route. No private paths, merchants or spending limits are preselected.

## Upgrade

Close Origins. Duplicate your 1.9.28 folder, change the copy's version to 1.9.38 and merge the matching folder from the Dashboard Update ZIP. Keep the same class and slot. Preserve the original as a backup. For a clean install, extract the full profile into a matching named folder under bot with main.lua directly inside.

## Configure while paused

1. Open only your carried bags and quiver. Keep these same windows open throughout the route. Close unrelated containers, depots and old trades. Turn off supply auto-pause, auto sort and other item-moving macros.
2. In **Orders and prices → Shop settings**, set one exact merchant and a positive spending limit. The limit covers all trips during this armed session. Use **New buy** for each item ID, desired total and highest acceptable unit price. Sales are manual only. A bank reading appears only on clients exposing getBankBalance. The script does not transfer bank funds.
3. In **Supply limits**, enter one row per numeric buy ID. For example, `268,70,20,Mana` requests a trip at 70 or fewer. With a target of 250, 42 visible potions and 80 available in the depot, the order would be 128 potions. A missing numeric threshold defaults to 25% of target rounded down. Critical is the separate alert threshold. Check IDs, currency and prices in game.
4. For depot trips, enter **Depot stop** as `X,Y,Z,lockerID/boxID,bagID`. Use the locker tile, the item IDs along the path and a unique open carried bag for supplies. If a chest sits between them use `X,Y,Z,lockerID/chestID/boxID,bagID`. For stash only use `X,Y,Z,lockerID,0`. A zero bag ID disables withdrawals. The game must let the bot open separate, English-named depot or locker windows with matching container item IDs. Only visible items on the first page are considered.
5. In **Deposit rules** enter `itemID,keep,boxID` or `itemID,keep,stash` per line. The box must be the last configured box. Stash requires a visible chest with ID 28750. Routes process only listed IDs, even in All eligible mode. Keep supplies out of deposit rules. Existing locks and recognized rare items remain protected. Do not open bags on the ground. The client cannot verify ownership.
6. Optional **Return cap** triggers a depot trip at or below the specified remaining capacity. Zero disables this trigger. The route pauses if capacity is still low after unloading or buying.

## Cave route order

Use the Cave editor and record your own walking paths. These are waypoint types and values in order.

| Type | Value or purpose |
|---|---|
| label | TBHunt |
| Walking actions | Hunt loop ending at the exit |
| restock | check |
| gotolabel | TBHunt |
| label | TBShop |
| Walking actions | Stand beside your configured locker |
| restock | depot |
| Walking actions | Reach the only NPC within three tiles |
| restock | buy |
| Walking actions | Return to the start of the hunt |
| gotolabel | TBHunt |

For a merchant-only route omit the locker walk and depot action. Keep Return cap at zero. The check happens at the hunt exit. It does not find a path across the map. Use **Check route** to review settings and action order, then verify the actual paths, locker and NPC manually.

## First run

Select the start of TBHunt while paused. Use a small order and a low budget. Click **Restock OFF** to arm, then **Start both**. The depot deposits eligible surplus, verifies stackable withdrawals against the box and supply bag, and closes the windows it opened after a successful visit. A free slot is required even if a stack might fit. The merchant buys the remaining shortfall in batches of up to 100. The route skips the conversation when a depot refill meets all targets. The walk past the merchant remains part of your route.

Use **Pause hunt** to stop both engines. A failed waypoint stops CaveBot. TargetBot may remain active. A request already sent cannot be recalled. After a failure, check quantities, close any remaining depot or trade windows, review Deposit report and Trade report as applicable, and restart only from a verified point. Never retry an uncertain transfer blindly.

This release has simulated coverage. Live Origins map access, window IDs, server responses, prices and movement still require testing.
