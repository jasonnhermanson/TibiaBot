# Separate client profiles

Profiles use version_class_slot, for example `1.9.0_Knight_03`. For an individual ZIP, use Extract All and put its named folder directly inside bot. The selected folder must contain main.lua. If you already installed the same release, close the client and rename the existing folder to preserve its contents. Check your settings when reselecting it.

1. Close your clients. Extract the archive outside the game folder. Copy the versioned profile folders you want into the bot directory beside the existing cavebot_1.4 folder. Keep the original as a backup. Each folder is a complete profile.
2. Open a separate game client for each character. Select a different profile folder in each bot panel. For example use 1.9.0_Paladin_01 and 1.9.0_Rookstayer_02. Verify the folder under Main → Monitor and the class on Main before enabling either bot. The suffix is a starting class only. You can select Paladin in two different folders.
3. Set up HP items, equipment and switches individually. Select a route and a target profile in each window. Each copy starts with no personal storage. If your Paladin already works you can simply keep your existing cavebot_1.4 for that character and install only 1.9.0_Rookstayer_02 for the second one.
4. With both stopped change a setting in one, reload both and confirm only the intended folder changed. The client must save storage separately per bot folder. If a client shares config or auto-selects the last folder across sessions, use separate client write directories. Do not run two characters from one writable profile. This build does not launch clients or bind automatically to a login.
5. Optional read-only desktop monitor: enable Export separately after each reload, then drop each tibiabot_N.status file onto the monitor. Each profile folder has its own default slot. External file export depends on client permissions. Check slot numbers if you also run older profiles.

## Rookstayer

Choose Main → Classes → Rookstayer with Custom rotation off. The Rookstayer profile defaults to that class. Under Main → Rookstayer the default is adjacent only. Toggle short chase allows approaching a target up to four path steps away subject to the Target profile's distance limit. This is not a leash to a fixed location. Leave chase off for stationary combat.

Choose Rook_Starter for rats, cave rats, chickens, bugs, spiders and rabbits. Rook_Wilds adds more island enemies. Rook_All accepts any eligible monster including passive creatures. These profiles do not loot. First try Target only near an adjacent rat. Start both runs the selected Cave route too.

HP rest holds new CaveBot walking and target pursuit at 40% HP or lower. It releases at 70%. It still permits adjacent weapon attacks and does not cancel a walk already sent to the client. This is not automatic healing or a logout. Configure HP item use and food in HP. The Rookstayer module suppresses built-in vocation spells, TargetBot offensive runes, mana automation, Paladin gear and stake automation. Custom scripts and route actions remain independent. Check all imported files before enabling them.

## Build additional copies

From the repository run `python scripts/clients.py --individual --first 7 --classes Paladin Paladin Rookstayer` for fresh slots 7–9. The public generator includes sample profiles only. Keep personal routes, settings and character data out of Git.

## 1.6.3 • Rookstayer spells

Under Main → Rookstayer enter your server's spell words. Both switches start off. Use Toggle Heal for self-healing and Toggle Attack for offense. Updating a field disables its switch. TargetBot must be on for attack spells. Healing continues during Pause hunt and takes priority below or at the configured HP threshold. Toggle Heal off separately if needed. Do not enable the regular vocation Custom rotation.

Use Attack words for one single-target spell, or Edit Rook rotation for a priority list. Each line accepts spell words followed by a comma and the cooldown in milliseconds. Replace these placeholders with learned server spells.

    strong spell, 8000
    regular spell, 2100

Save and press Toggle Attack. Earlier ready spells win. An active list overrides Attack words. Save an empty list to return to single-spell mode. Simple entries use the configured range and check the mana percentage before casting. Use advanced rules to reserve mana after costs.

    words|mana|cooldownMs|range|minimumNearby|target

Use zero for a single target and a positive number for player-centered area spells. Use * for any monster. Exact names take precedence. Area rules skip if another player is visible. The client does not detect learned spells or confirm casts. Never put key names or commands in the spell fields.

Rook spell limits defaults are 75,20,1100,2100,1 (heal HP%, mana reserve %, minimum heal interval in ms, minimum attack interval in ms, simple attack range). The interval is shared across attack spells. Enter your own server values. The melee/chase policy still controls target acquisition. Manual Origins multi-action hotkeys remain separate and their cooldowns cannot be tracked here.
