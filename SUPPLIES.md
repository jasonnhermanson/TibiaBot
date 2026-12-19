# Supplies • 1.7.1 preview

## Install over 1.7.0

Close the game and extract the update outside the bot directory. Merge only the matching TB folders into your bot directory. For example, copy the four Lua files inside TB01_Paladin into your existing TB01_Paladin folder. Choose the matching folder to preserve the default monitor slot. For a stock cavebot_1.4 profile use the separate cavebot_1.4 folder in the update. Back up personal code edits first. For custom numbered folders preserve your slot and profile label in control.lua. The update includes no saved settings, target files or routes. Use the full client bundle for fresh installs.

## Configure a profile

Open your supply bags and worn quiver. Under **Main → Inventory → All visible items**, find the actual item IDs for your server. Under **Main → Supplies → Edit limits**, enter one line per supply. Each line holds an item ID or keyword, low threshold, critical threshold and optional short label. For a Paladin who has learned both weapons, try the following.

```text
ammo,200,50,Ammo
cap,150,50,Free cap
```

The ammo rule follows the equipped weapon using learned weapon and ammunition IDs. It sums visible rounds across bags, quivers and equipment. The cap rule uses remaining carrying capacity. For a potion, enter a numeric rule such as `1234,100,25,Mana` after replacing 1234 with the actual ID. Use up to 24 distinct rules and labels of at most 16 bytes. Thresholds are whole numbers with low greater than critical. Clear the editor to disable alerts.

**From watch list** copies your Inventory watch list only into an empty rule set. It uses 100 and 25 as editable defaults for each item. This creates separate rules for each watched ammo ID. Use the ammo keyword instead if you only need the equipped weapon's supply. Changes to the watch list do not change copied rules.

## What happens during a hunt

The Main label shows the most urgent reading even when Supplies is collapsed. LOW and CRIT include the threshold itself. CHECK indicates an unavailable reading. Open **Supply report** for all readings, with low and critical limits in parentheses. Alerts are visual and refresh once per second. No item is bought, used or moved.

**Auto pause on/off** arms the current session only. Confirm all relevant bags are open first. After three consecutive critical scans for the same rule and supply, the bot waits until there is no attack target or visible living monster, then uses Pause hunt. The hunt may keep moving while waiting. The HP helpers remain independent. Restock, restart the hunt manually and rearm if desired. The bot never resumes automatically.

Editing limits, reloading, a missing reading or a triggered pause disarms automatic pausing. For item rules, changing recognized container windows or detectable pages also disarms it. Check the Supplies panel and rearm after restoring the desired windows. Capacity-only monitoring does not require bags. These checks cannot detect supplies already hidden when you arm the feature. Only visible inventory counts, and an unrelated open bag can inflate the total. See INVENTORY.md for scanner limitations.

Test with alerts only before relying on auto-pause. Live behavior depends on the client exposing stable container objects, visible spectators and equipped slots.
