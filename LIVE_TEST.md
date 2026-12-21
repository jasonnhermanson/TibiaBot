# Origins live test • 1.9.39

Test one character at a time. Record each result as pending, passed or failed. The preflight reads local state. It cannot validate server spells, item IDs, routes or prices.

## Install and check startup

1. Close Origins. Keep the working folder intact. Extract a fresh versioned folder under bot with main.lua directly inside. For the update, duplicate your 1.9.38 folder, change only the version to 1.9.39 and merge the matching patch folder into that copy. Preserve personal Lua edits separately.
2. Log in somewhere safe in a protection zone. Open the main backpack. Verify the character, selected class and monitor slot. Review HP helpers, item use and other saved macros separately. Pause hunt leaves independent helpers available.
3. Open **Main → Field Kit → Origins checks**. Refresh. Review every CHECK before leaving town. A question mark means the reading is unavailable. A custom class or slot can differ from the bundle default. View report provides text to copy. Nothing is sent automatically.
4. With a harmless target configuration selected and no hostile creatures nearby, try Target only, then Pause hunt. Confirm walking and targeting are off. Reload in town and repeat the checks. If either engine starts unexpectedly, disable the bot and record the error.

## First controlled encounter

Choose one weak monster away from bystanders. Keep route walking, trade and depot actions off. Verify spell words, level, mana and cooldowns manually. Use one controller at a time. Field Kit casting requires a working protection zone reading. Stay at the keyboard.

| Profile | What to verify |
|---|---|
| Paladin 01 | Check ammo count, range and a single-target spell. Confirm the HP limit blocks attacks. |
| Rookstayer 02 | Select Rook Starter, keep chase disabled and confirm healing takes priority. |
| Knight 03 | Confirm adjacent attacks, then step out of range and check that chase stays off. |
| Druid 04 | Preview one consenting named ally in range. Try support alone before enabling ice attacks. Check that unlisted players are ignored. |
| Sorcerer 05 | Set one monster to Hold and verify no cast. Test a single element before enabling finishers. |

Press **Pause hunt** during the encounter. Confirm both engines stop and Field Kit stays disarmed after resuming. Check loot using a low-value item. Verify actual bag contents before relying on rare sightings. Test a short known route separately. Review resupply quantities, price limits, keep lists and depot destination before any small transaction.

## Record and recover

For each profile save the copied report, client build, action, expected result, actual result and first console error. Remove personal information. Stop on unintended movement, casting, transfers or repeated errors. Disable the bot, close Origins and select your untouched previous folder to roll back.
