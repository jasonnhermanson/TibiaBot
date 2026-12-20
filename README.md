# TibiaBot • 1.9.22 • [Bot Journal and Origins journal](JOURNAL.md)

**Main → Quests** now covers 366 entries. Select a category and title, then use Steps or Walkthrough. See [route details and limitations](JOURNAL.md#using-the-366-entry-catalog).

[Grizzly tasks and all bosses](TASKS.md) · [Forge controls](EXCHANGE.md) · [Dashboard](DASHBOARD.md)
[Outfits, tasks and quests](COLLECTIONS.md) · [Game Interface](DASHBOARD.md#game-interface)

[Dashboard status and shortcuts](DASHBOARD.md#live-hunt-status) · [Backpack picker](BACKPACKS.md)

[Battle list pursuit and rest percentages](DASHBOARD.md#rookstayer-chase-and-rest)

[Configure spells and optional movement](DASHBOARD.md#aiming-waves-and-beams)

[Set up healing and Fire Wave](DASHBOARD.md#rookstayer-autocasting)

[Dashboard setup and Origins compatibility check](DASHBOARD.md)

[Session setup, pricing and comparisons](ANALYTICS.md)

[Bestiary, tasks, outfit materials, bosses and hunt suggestions](COLLECTIONS.md)

[Rarity and forge preview](EXCHANGE.md)

[Shop orders and restock routes](TRADE.md)

[Knight controls and installation](KNIGHT.md)

[Stash, depot and Main menu fix](DEPOT.md)

[Backpack organization and protection](BACKPACKS.md)

[Supply alerts](SUPPLIES.md)

[Inventory setup](INVENTORY.md)

[Knight setup](KNIGHT.md)

[Paladin setup](PALADIN.md)

[Action editor](ACTIONS.md)

[Multi-client setup and Rookstayer](MULTICLIENT.md)

[Navigation](NAVIGATION.md) · [Combat setup](COMBAT.md) · [Roadmap](ROADMAP.md) · [Changelog](CHANGELOG.md)

An incremental Lua upgrade of CaveBot 1.3 for compatible OTClient bot loaders. The original Cave and Target engines, recorder, configuration editors, HP and Tools modules stay in the client. A separate LÖVE desktop app displays multiple clients. The desktop app is read-only. It cannot run hunts without the client modules.

## Install beside 1.3

1. Download this repository as a ZIP and extract it. Copy only `client/cavebot_1.4` into your client's bot directory, beside `cavebot_1.3`.
2. Copy your trusted routes into `cavebot_configs` and your target JSON into `targetbot_configs`. The included sample waits in place and targets rats. Route files can execute Lua. Review files before importing.
3. Reload the bot and select `cavebot_1.4`. Check **HP** before hunting. New installations start without personal settings. Recheck hotkeys, healing, equipment IDs and switches. Keep 1.3 intact for rollback.
4. Choose a target profile in **Target**. Try **Main → Target only** on a weak creature. Check **Pause hunt**, then select a route under **Cave** and try **Start both**.
5. **Pause hunt** turns off route and targeting, requests a walking stop when supported, cancels a monster attack, and pauses Paladin damage and staking. HP, the gear manager, stash and independent Tools macros have separate switches. Stop those individually or turn off the whole profile.

## Changes from the supplied 1.3 base

- Ranged combat keeps the six-tile scan in crowds. Dead and unmatched monsters and non-monsters are filtered before pathfinding. Per-target distance and existing priority rules still apply.
- Target patterns are rebuilt when profiles load. Saved stale patterns no longer override edited names.
- Main groups hunt controls. Expand **Classes**, **Paladin**, **Stake**, **Combat**, **Stash**, **Monitor** and **Tools** inside Main. Gear learning, spell words, corpse IDs, protected supplies and stash chest 28750 are examples for Origins. Check them before enabling on another server. Stash processes open bags, so close unrelated bags first.
- The optional export writes only slot, sequence, HP and mana percentages and two enable flags. No outbound network service or desktop input automation.

## Desktop monitor

Install [LÖVE 11.x](https://love2d.org/). On Windows, drag the `desktop` folder onto love.exe, or run `love desktop` from the repository root. A packaged .love file can also be opened with LÖVE.

In each client, enable **Main → Export on / off** after choosing a different slot (1–99). Drag each `tibiabot_N.status` from the client write directory into the monitor. It waits for a second sequence number before displaying data, hides stale values after four seconds and never writes into a client. Scroll for more slots. Click x to detach a file. Export starts off after reload. Avoid sharing one writable bot storage directory across clients.

**Export unavailable** means the client's Lua environment lacks the required write capability or the write failed. The monitor needs a local file accessible to both programs. Profiles can run without export. Only use supported clients and servers that allow automation. This preview has been tested using simulated client APIs, not a live server.

## Development

Run from the repository root using Lua 5.1+ or texlua.

```sh
lua tests/navigation.lua
lua tests/menu.lua
lua tests/run.lua
lua tests/combat.lua
lua tests/paladin.lua
lua tests/knight.lua
lua tests/inventory.lua
lua tests/supplies.lua
lua tests/organizer.lua
lua tests/deposits.lua
lua tests/trade.lua
lua tests/collections.lua
lua tests/dashboard.lua
lua tests/journal.lua
lua tests/aim.lua
lua tests/rookwave.lua
lua tests/session.lua
lua tests/exchange.lua
lua tests/rotation.lua
lua tests/test.lua
lua tests/stash.lua
lua tests/desktop.lua
```

The client is based on the supplied OTClient CaveBot 1.3 distribution. Original attribution is retained in cavebot.lua. Keep personal profiles, storage and credentials local. No license grant is implied for third-party code.

## Target profiles • 1.4.1

In Target, choose **All_5** for general ranged hunts. All_6 expands the path limit to six steps. Adjacent uses one step. Catacombs_All, Shapers_All, Servants_All and Vampires_All give selected names priority and use the same five-step fallback for other monsters. They disable chasing, luring, movement skills and looting. Keep client chase mode off as well.

The wildcard matches living monsters classified by the client. This can include summons or passive creatures. Players and NPCs are filtered before name lookup. Normal path, floor, protection zone and distance checks still apply. Use an explicit list for selective fights.

Names are comma-separated and case insensitive. Only * (any sequence) and ? (zero or one byte) are special. Exact names use a lookup table. Matching no longer executes raw regex. The cache holds up to 512 names. Each profile accepts up to 256 groups, 256 KiB of names and 128 wildcard tokens of at most 96 bytes each. Split oversized profiles. Edit groups above 4096 bytes outside the in-game editor. Run `lua tests/targets.lua` to exercise the matcher.

## Regional downloads

[Build and search regional profiles](regions/README.md) for 28 regions. Each R_ profile includes a five-step wildcard fallback.
