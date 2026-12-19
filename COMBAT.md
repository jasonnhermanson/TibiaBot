# Combat 1.5.0 preview

Back up the installed profile. With the client closed, merge the update's cavebot_1.4 directory into the bot directory. Keep the directory name. The update contains four Lua files, with no personal data, route, target profile or HP files. It assumes the 1.4.1 targeting update is installed. Restart the client and check the version under Main.

## First hunt

1. Confirm HP settings and verify the learned gear sets. Use a weak monster first.
2. Leave Combat on Paladin with Custom rotation off to keep existing Auto Damage, Smart Damage and AoE Only controls.
3. Spike guard defaults on. A loss of 12 or more HP percentage points within one second holds new offensive casts and ammo summoning for 2.5 seconds. Further spikes can extend the pause. Toggle it off to disable that check. Normal attacks and healing remain available.
4. Check the Paladin tab for damage and hit count for the current monster species. Up to 256 species are retained for this session. Reset hit totals clears the counters separately from Smart Damage samples. English outgoing attack messages can include arrows, spells and other hits. Totals are not elemental resistance measurements.
5. Pause hunt and verify attacks stop. HP, Tools, stash and Gear + Ammo have independent switches. Keep healing configured separately.

## Optional custom rotations

Turn Custom rotation off before editing or changing vocation. Choose Next vocation as needed. Non-Paladin slots disable the Paladin automated weapon/ammo manager and built-in Auto Damage. They start with empty rotations. HP settings stay shared. The Paladin example button fills an empty Paladin rotation without enabling it. Review the example spell costs against your server.

Use Edit rotation, one row per spell. Use plain spell words with no quotes. Columns in order are words, mana cost, cooldown in milliseconds, range, minimum nearby monsters and exact target name or *. Zero monsters means single target. For a player-centered area spell use a positive minimum and enter the radius as range. Directional waves and runes are not modeled.

    exori gran con|55|8100|5|0|lloyd
    exori con|25|2100|5|0|lloyd
    exevo mas san|160|4100|3|2|*
    exori gran con|55|8100|5|0|*
    exori con|25|2100|5|0|*

Exact target rules are tried first, then wildcard rules, in listed order. If all boss rules are unavailable, wildcard rules can still cast. Remove area rows for strictly single-target encounters. An area rule skips when another player is visible. The custom scheduler requires a live targeted monster on the same floor, at least 80% HP, and 30% maximum mana left after casting. It waits at least 2.1 seconds between custom attempts. Cooldowns begin on attempts because the server does not acknowledge them through this script.

Turn Custom rotation on only after saving valid rules. While on, it replaces standard TargetBot offensive spells and runes and Paladin Auto Damage, including AoE Only. An empty list issues no spells. Normal weapon attacks and healing continue. Turn it off and select Paladin to restore the original Paladin logic.

A support spell sent via TargetBot holds offense for 650 ms. A pending ammo summon can reserve the next spell slot. Independent hotkeys and third-party macros do not use the shared timer. Deliberately omit Sharpshooter from custom rotations if it prevents healing.
