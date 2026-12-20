# Rarity inspection and Forge controls • 1.9.16

## Update from 1.7.4 or 1.7.6

Close Origins and back up the profile. Merge the contents of the matching class folder from the update into the existing profile. Keep the cavebot and classes subfolders intact. Leave storage, routes and targeting files in place. For a custom slot, retain your own control.lua. Rename the folder to the new version if desired and reselect it. The stock cavebot_1.4 profile has its own patch folder. Do not apply this patch to CaveBot 1.3.

For a clean install, extract an individual ZIP into its own folder under bot. For example, bot/1.9.16_Knight_03/main.lua should exist. For the full bundle, extract elsewhere and copy the versioned class folders into bot. The outer ZIP folder and Markdown files are not selectable profiles.

## Main → Rarity / Forge

Auto dust starts OFF on each load. Open Exaltation Forge → Conversion. Select Read forge dust to check the balance, cost, new limit and control status. Toggle Auto dust ON only if you want the bot to spend dust. Keep the Forge open. Manual dust readings never trigger spending.

The default trigger is strictly above 500 before payment. This is not a reserve. After two matching samples and a uniquely identified, affordable upgrade, the bot calls the visible control once. It waits up to ten checks for the new limit. Failure stops automation. A successful increase needs a return to or below the threshold before another automatic increase. Changing the threshold or character disables it. No confirmation dialogs are auto-accepted. Rarity sacrifice and other conversions remain manual. The simulator uses the screenshot values. Live Origins controls remain unverified.

1. Open your carried bags and close unrelated bags. Use **Upgrade keep IDs** to review the existing Backpacks protected list. Add the IDs of your upgrade gear, keeping previous entries. Saving replaces the entire list. The shared list protects every copy of each ID across rarities from sorting, stashing and the NPC sale tool. It cannot block a manual click in the game.
2. Select **Rarity preview**. It looks for readable names, bracketed prefixes or explicit rarity lines in tooltips on visible non-stackable items. It cannot classify an item from its border color. The numbers after bag names are positions in the visible list.
3. **Review** includes recognized Uncommon, Rare and Epic labels for manual inspection. It cannot establish whether the server accepts an item. **Keep** includes protected IDs, worn or quiver matches, tracked supplies, Legendary and Mythic items. If equipment cannot be read, all inspected items stay in Keep. **Unknown rarity** includes missing and conflicting labels. High-tier classification is a preview filter only. Add important IDs to the shared protection list.
4. Open **Rarity Exchange** and select an item yourself. Use **Exchange labels** to check which visible classification and dust labels the client exposes. Read the actual client before acting. The labels do not identify a particular backpack slot.
5. Open **Exaltation Forge → Conversion** and click **Read forge dust**. The reader requires one visible top-level window with the expected English title, the Increase Dust Limit heading and one clear numeric ratio. Check the ratio against your game. An ambiguous or missing reading requires **Enter dust**.
6. For manual calculations enter current/limit and optionally the current upgrade cost, for example `218/735,330`. The example is 112 dust short. The threshold defaults to strictly above 500. At 500 there is no flag. At 501 the report flags the balance. The upgrade cost and threshold are independent.

The server's Lua support for custom windows and item metadata is unverified. Reports are temporary. No game window data is transmitted.
