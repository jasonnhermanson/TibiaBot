# Main → Actions • 1.6.4 preview

The action list is saved separately for each class in the current client folder. Start with a different folder in every client. Arming is local and starts off after reload. Existing rotations continue to work when Actions is off.

1. Choose Main → Classes. Open Main → Actions. Import rotation copies the selected saved rotation only into an empty list. Alternatively use Edit actions. Opening the editor disarms Actions. Invalid input keeps the previous list.
2. Select a weak monster with TargetBot on. Press Preview next. Preview issues no action of its own. Other enabled macros can still act. Verify the item or spell and choose Priority or Cycle.
3. Press Actions on / off. While on, the list takes over TargetBot offensive spells and runes, Paladin Auto Damage, Rook attack spells and the custom rotation. Healing, weapon attacks and supply controls stay independent. Turn Actions off before changing classes. Turning it off restores previous switches. Pause hunt stops attack attempts.
4. The next ready row runs at most once per 2.1 seconds. Priority starts from the first row each time. Cycle resumes after the previous choice and wraps. Unavailable rows are skipped. Exact target rules outrank * in both modes.

## Input

Use up to 24 lines. A simple line is spell words or item:ID, a comma and cooldown in milliseconds. Simple lines are adjacent only and do not specify a mana cost. Use the full format for ranged spells. Replace placeholders and item IDs with actions your character can actually use.

    strong spell, 8100
    item:1234, 4100
    basic spell, 2100

Advanced fields are action, mana cost, cooldown milliseconds, range, area minimum and target name, separated with vertical bars.

    exori gran con|55|8100|5|0|lloyd
    exevo mas san|160|4100|3|2|*
    exori con|25|2100|5|0|*

Minimum 0 means single target. Positive values describe player-centered area spells. Area rules skip when another player is visible. Use only single-target items with mana and area minimum set to zero. Items must be found by the client, typically in open bags. This does not detect an item's real splash radius. The editor cannot check learned spells or confirm server acceptance. Cooldowns start on attempts.

Combat → Attack limits applies, including the default 80% HP floor. Rookstayer also respects HP rest, its own healing threshold and mana reserve. The Actions interval and per-row range apply instead of the Rook simple attack interval and range. The native Origins multi-action keys are separate. This module does not press hotkeys.
