# Inventory • 1.7.0 preview

## Install

Close the game client. For an existing 1.6.6 profile, copy **inventory.lua** and **main.lua** from the update into its bot folder alongside combat.lua. Replace main.lua when prompted. Repeat for each profile you use. Back up any personal edits to main.lua first. The update contains no settings, routes or target lists. For a new installation use the complete clients bundle and follow MULTICLIENT.md.

## Main → Inventory

Open the bags and quiver you want counted. The panel refreshes every second even when hunting is paused. **Scan now** refreshes immediately. Free cap is the player's remaining carrying capacity as returned by the client. A zero is valid. A question mark means the reading is unavailable.

- **All visible items** shows a snapshot sorted by ID with counts for bags, quivers and equipment. Names appear when the client supplies them. Numbers beside each container show visible slots used and its reported capacity. Close and reopen the report for a fresh snapshot. Text edits in this window are discarded.
- **Edit watch list** accepts one numeric ID per line, optionally followed by a space and a label up to 16 bytes. Use the IDs from your report. Save up to 24 unique IDs. **Next counts** cycles four entries at a time. A blank list displays any ammo learned in the Paladin module. A custom list replaces those defaults.
- A watched count of zero means no units were seen in the available sources. It cannot establish whether you have more in a closed bag. The no gear indicator means the client did not provide equipment slots.

The scanner includes visible contents of open bags, backpacks, quivers and containers matching a worn container ID. It skips bot-marked loot sources and recognized depot, stash, inbox, store, reward chest and corpse windows. It cannot prove ownership from the window name. A ground bag or a bag opened inside a depot can resemble a carried bag. Close unrelated containers before checking totals. Unrecognized custom bags, hidden pages and closed containers may be missing. Charges on non-stackable items count as one item when the client exposes stackability.

The scanner never opens, moves, buys, sells or consumes items. Each client should use a separate writable profile. Watch lists persist in profile storage. Inventory snapshots stay in memory.

## Shared Lua API

Use `Inventory17.snapshot()` for the last successful scan and treat it as read-only. It includes time, freeCap, equipment availability, bags, quiver, skipped window count and items indexed by numeric ID. It returns nil before scanning or after a failed scan. `Inventory17.count(id)` gives the visible total. Optional sources are `bags`, `quiver`, `equipped` and `total`. Check for nil before comparing counts. Future supply rules should check source availability before acting on a zero.
