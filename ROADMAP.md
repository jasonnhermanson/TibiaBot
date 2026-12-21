# TibiaBot roadmap

The version numbers below are development milestones. A passing simulation is separate from a live client check. Keep the 1.3 engine as the compatibility base and ship changes incrementally.

| Version | Milestone | Status |
|---|---|---|
| 1.3 | Supplied CaveBot, TargetBot, editor, HP and Tools | Baseline |
| 1.4.0 | Hunt controls, crowded targeting, optional telemetry | Implemented |
| 1.4.1 | Indexed matching, bounded cache, wildcard profiles | Implemented |
| 1.4.2 | Regional presets and searchable directory | Implemented |
| 1.5.0 | Combat scheduling, spike guard, custom rotations and hit totals | Preview, simulated |
| 1.5.x | Combat tuning and live validation | Open |
| 1.6 | Navigation and recording | Preview, simulated |
| 1.6.1 | Five class profiles and starter rotations | Preview, simulated |
| 1.6.2 | Independent client folders and Rookstayer module | Preview, simulated |
| 1.6.3 | Rookstayer spellbook and rotations | Preview, simulated |
| 1.6.4 | Class action editor and item rotations | Preview, simulated |
| 1.6.5 | Dedicated Paladin module, range controls, ammo goals and boss swaps | Preview, simulated |
| 1.6.6 | Knight melee, rotations, taunting and defensive spells | Preview, simulated |
| 1.7.0 | Visible inventory, watch lists and free capacity | Preview, simulated |
| 1.7.1 | Supply limits, visual warnings and optional hunt pause | Preview, simulated |
| 1.7.2 | Backpack organization and equipment protection | Preview, simulated |
| 1.7.3 | Stash and depot management | Preview, simulated |
| 1.7.4 | Compact class menu and integrated Knight controls | Preview, simulated |
| 1.7.5 | NPC purchasing and selling | Included in 1.7.6, simulated |
| 1.7.6 | Route-based restocking | Preview, simulated |
| 1.7.7 | Rarity exchange and forge preview | Read-only, simulated |
| 1.8.0 | Observed kills per character and session | Preview, simulated |
| 1.8.1 | Bestiary goals and tracker review | Preview, simulated |
| 1.8.2 | Optional confirmed-completion filter | Preview, simulated |
| 1.8.3 | Grizzly Adams task groups | Preview, simulated |
| 1.8.4 | Outfit and addon material reservations | Preview, simulated |
| 1.8.5 | Bossiary goals and cooldown estimates | Preview, simulated |
| 1.8.6 | Hunting spot recommendations | Preview, simulated |
| 1.8.7 | Double Bestiary and event management | Deferred |
| 1.9.0 | [Session analytics](ANALYTICS.md) | Preview, simulated |
| 1.9.1 | [Floating dashboard](DASHBOARD.md) and sidebar fallback | Simulated, live UI check pending |
| 1.9.2 | Dashboard shortcuts and status on Main | Rookstayer dashboard visible on Origins |
| 1.9.3 | Rook spell editors, continuous healing and directional Fire Wave | Simulated, live casting pending |
| 1.9.4 | Directional waves and beams with optional positioning | Simulated, Origins tuning pending |
| 1.9.5 | Direct Rookstayer healing threshold and separate Always heal switch | Simulated |
| 1.9.6 | Rookstayer battle list pursuit and configurable rest thresholds | Simulated |
| 1.9.7 | Rook chase switch and Auto heal recovery | Simulated |
| 1.9.8 | Live hunt status, optional Store shortcuts and backpack picker | Simulated |
| 1.9.9 | Game Interface panel for native buttons | Simulated |
| 1.9.10 | Framed dashboard, task library, quest checklists and outfit guides | Simulated |
| 1.9.11 | Stash estimates and outfit material reconciliation | Simulated |
| 1.9.12 | [Quest Tracker and Origins journal](JOURNAL.md) | Simulated |
| 1.9.13 | Illustrated journal, native item and monster previews | Simulated |
| 1.9.14 | Direct hunt browser, local goal matches, shop forms and report cards | Simulated |
| 1.9.15 | Native Quest Log review and Bot Journal shortcut | Simulated |
| 1.9.16 | Three-column Collections, task history, outfit checklist, NPC keypad and Forge capacity toggle | Simulated |
| 1.9.17 | Top-down outfit and Grizzly pages, named bag picker and quest guides | Simulated |
| 1.9.18 | First 16 Rookgaard walkthroughs with shared step tracking | Simulated |
| 1.9.19 | All 25 starter entries, first 9 mainland routes and first unchecked step jump | Simulated |
| 1.9.20 | 24 additional mainland guides, chapter navigation and 30 arena opponents | Simulated |
| 1.9.21 | Five mainland access chains, 55 chapters and independent faction progress | Simulated |
| 1.9.22 | 366 catalog checklists, themed filters, endgame chapters and local resume | Simulated |
| 1.9.23 | Quest Log recognition, map landmarks and puzzle diagrams | Simulated |
| 1.9.24 | Chapter reader, Origins routes, offline atlas and Rare Loot | Simulated, live testing pending |
| 1.9.25 | Dashboard refresh, regional search and per-character reading progress | Simulated, live testing pending |
| 1.9.26 | Vocation crests, favorites, collapsible rail, XP and live combat | Simulated, live testing pending |
| 1.9.27 | Smart inventory, Rare+ and coin bags, confirmed auto-sort sessions | Simulated, live testing pending |
| 1.9.28 | Depot stop, withdrawal verification, capacity trigger and merchant top-up | Simulated, live testing pending |
| 1.9.29 | Loot valuation | Live testing pending |
| 1.9.30 | Spell builder | Live testing pending |
| 1.9.31 | Druid support and ice | Live testing pending |
| 1.9.32 | Sorcerer elemental rotation | Live testing pending |
| 1.9.33 | Bestiary planner | Live testing pending |
| 1.9.34 | Route map and inspector | Live testing pending |
| 1.9.35 | Quest preparation | Live testing pending |
| 1.9.36 | Boss and daily timers | Live testing pending |
| 1.9.37 | Equipment planner | Live testing pending |
| 1.9.38 | Hunt analytics | Live testing pending |
| 1.9.39 | Origins live test preparation | Live testing pending |
| 2.0 | Multi-client desktop application | Read-only prototype |

## 1.5 • Combat

- [x] Keep learned bow / crossbow and ammo presets, Smart Damage and AoE Only.
- [x] Four named rotation slots, exact boss rules and shared offensive cooldown.
- [x] Switchable HP spike guard, healing priority, ammo reservation and per-species hit totals.
- [ ] Test the live Origins log format and spell delays. Separate attack sources only where the client supplies reliable attribution.
- [ ] Validate custom rotation costs, shapes and cooldowns on each vocation.
- [ ] Evaluate elemental estimates and automatic boss equipment changes with live data.
- [ ] Keep automated Sharpshooter off until healing lockout can be handled reliably.

## Later milestones

Druid and Sorcerer now have optional dedicated controllers in Field Kit. Existing class presets remain available. Live Origins validation is pending.

- **1.6** Implemented bounded retries, nearest-point selection and tool recording. Visual map editing and live transition testing remain open.
- **1.7** Add resupply, depot and capacity management, protected gear, NPC sales and return routes. Preview any destructive exchange or forge operation first.
- **1.8** [Collections](COLLECTIONS.md) combines milestones 1.8.0 through 1.8.6. Verify live loot messages and tracker labels before relying on estimates.
- **1.9** Implemented character history, XP, loot, damage, supply expenses, estimated profit and hunt comparisons. Verify the Origins log format and inventory coverage in game.
- **2.0** Extend the Lua desktop monitor with supported client adapters, multiple profiles, maps, notifications, pause controls and packaging.
