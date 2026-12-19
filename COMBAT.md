# Combat 1.6.1 preview

Back up the installed profile. With the client closed, merge the update's cavebot_1.4 directory into the bot directory. Keep the directory name. The 1.6.1 update contains two Lua files, with no personal data, route, target profile or HP files. It requires 1.6.0. Restart the client and check the version under Main.

## First hunt

1. Confirm HP settings and verify the learned gear sets. Use a weak monster first.
2. Leave Combat on Paladin with Custom rotation off to keep existing Auto Damage, Smart Damage and AoE Only controls.
3. Spike guard defaults on. A loss of 12 or more HP percentage points within one second holds new offensive casts and ammo summoning for 2.5 seconds. Further spikes can extend the pause. Toggle it off to disable that check. Normal attacks and healing remain available.
4. Check the Paladin tab for damage and hit count for the current monster species. Up to 256 species are retained for this session. Reset hit totals clears the counters separately from Smart Damage samples. English outgoing attack messages can include arrows, spells and other hits. Totals are not elemental resistance measurements.
5. Pause hunt and verify attacks stop. HP, Tools, stash and Gear + Ammo have independent switches. Keep healing configured separately.

## Optional custom rotations

Turn Custom rotation off before editing or changing vocation. Expand Classes under Main, then press a vocation. Expand Combat to change settings. Non-Paladin slots disable the Paladin automated weapon/ammo manager and built-in Auto Damage. They start with empty rotations. HP settings stay shared. Load starter fills an empty rotation for the selected class without enabling it. Review the example spell costs against your server.

Use Edit rotation, one row per spell. Use plain spell words with no quotes. Columns in order are words, mana cost, cooldown in milliseconds, range, minimum nearby monsters and exact target name or *. Zero monsters means single target. For a player-centered area spell use a positive minimum and enter the radius as range. Directional waves and runes are not modeled.

    exori gran con|55|8100|5|0|lloyd
    exori con|25|2100|5|0|lloyd
    exevo mas san|160|4100|3|2|*
    exori gran con|55|8100|5|0|*
    exori con|25|2100|5|0|*

Exact target rules are tried first, then wildcard rules, in listed order. If all boss rules are unavailable, wildcard rules can still cast. Remove area rows for strictly single-target encounters. An area rule skips when another player is visible. The custom scheduler requires a live targeted monster on the same floor, the configured HP minimum and mana reserve. It waits at least 2.1 seconds between custom attempts. Cooldowns begin on attempts because the server does not acknowledge them through this script.

Turn Custom rotation on only after saving valid rules. While on, it replaces standard TargetBot offensive spells and runes and Paladin Auto Damage, including AoE Only. An empty list issues no spells. Normal weapon attacks and healing continue. Turn it off and select Paladin to restore the original Paladin logic.

A support spell sent via TargetBot holds offense for 650 ms. A pending ammo summon can reserve the next spell slot. Independent hotkeys and third-party macros do not use the shared timer. Deliberately omit Sharpshooter from custom rotations if it prevents healing.

## Main → Classes

Select the class manually. The profile saves the last choice, rotation, spike guard and offensive limits. Defaults below are starting choices. Use Combat → Attack limits to edit the HP floor and mana reserve. These limits cover custom rotations and the native Paladin damage macro. The HP tab, ammo thresholds, target profile and movement settings stay independent.

| Class | Starter strategy | Minimum HP | Keep mana |
| --- | --- | --- | --- |
| Paladin | Ranged attacks and holy area damage, Lloyd rules first | 80% | 30% |
| Knight | Adjacent packs, then single-target strike | 80% | 30% |
| Druid | Strong Ice Strike and Ice Strike | 80% | 45% |
| Sorcerer | Strong Energy Strike and Energy Strike | 80% | 30% |
| Monk | Adjacent Double Jab and Swift Jab | 80% | 35% |

To keep your original Paladin Smart Damage, leave Custom rotation off. For a melee character, select Adjacent in Target if you want only adjacent targets. No preset automatically chases or changes your healing. Monk does not yet track Harmony. These examples assume learned spells and standard words. Check the cost, range and cooldown on your server before enabling.

Spell references include [Berserk](https://tibia.gg/en/wiki/berserk), [Fierce Berserk](https://tibia.gg/en/wiki/fierce-berserk), [Strong Ice Strike](https://tibia.gg/en/wiki/strong-ice-strike), [Strong Energy Strike](https://tibia.gg/en/wiki/strong-energy-strike), [Double Jab](https://tibia.gg/en/wiki/double-jab) and [Swift Jab](https://tibia.gg/en/wiki/swift-jab).
