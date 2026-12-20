# TibiaBot 1.9.24 • Rare loot
Close Origins and back up your profile. For an existing 1.9.24 profile, replace only targetbot/looting.lua. For a clean Knight install, extract the full Knight folder under bot. Keep your existing profile name when patching. Do not load a second copy of the script.

1. Select your Target profile and enable TargetBot. Allow looting on the monster rule.
2. Under Target → Containers for loot, add your destination backpack type. Open a matching bag with free slots. Keep enough free capacity and check the maximum danger limit.
3. Select Loot: List + Rare+ to collect your listed items plus unlisted Rare, Epic, Legendary, Mythic, Mythical and Divine gear. A previously saved mode takes precedence. The selection is shared by Target configurations in the same storage.
4. Test on a nearby corpse. Check the last rarity readout and confirm the item arrived in the bag. The readout reports detection, not a successful transfer.

Click the Loot button to cycle modes. Rare+ ignores the list. Rare only excludes higher tiers too. Any roll includes Common and Uncommon. List + rolls adds all rolls to your list. Original uses the old list and Loot every item switch. Only Original uses that switch.

Automatic rarity checks cover non-stackable items other than containers. Add stackables to the item list. Unrecognized tiers are skipped unless listed in a list mode. The script uses client metadata, then English Look replies when available. Numeric-only rarity codes need verified mappings. Avoid manual Looks during a scan because responses have no request ID. Existing food, capacity and danger settings still apply.
