# Bot Journal and Origins journal • 1.9.22

## Using the 366-entry catalog

Choose **Main → Quests**. Pick **Endgame** for the longer encounters, **Origins** for server-specific notes, or **All** for the entire index. The new category buttons sort the added summaries. Existing guides remain available in Walkthroughs, Access chains, Rookgaard and the alphabetical lists. In compact mode use Next for more categories.

1. Open a title and check **Wiki guide** for available supplies, locations, rewards and server notes. On Origins consult the server steps before following standard Tibia instructions.
2. Select **Steps** for a route summary, or **Walkthrough** on older guides. A row reads from left to right. Select any cell on the row to toggle it. Some outfit and service branches are alternatives. Only check the path you chose.
3. Use **Resume step** on the new summaries to open the first unchecked row. **Chapters** jumps to a section. With two columns, return via **Checklist → Chapters**. Opening pages leaves progress alone.
4. Finish manually after checking the in-game log. Checking every box is optional. Earlier mission, material and completion flags stay intact. The journal denominator can increase because it also counts new steps.

The update adds 303 summaries with 1,211 rows and 103 chapter links to the original 63 guides. The 2,095 total rows include short pointers, event objectives and group listings. **Reference** flags partial or uncertain content. Timed events and world changes depend on the server. Some puzzles, notably Banshee switch patterns and the Pits lever locations, require the linked map or diagram. This offline guide does not detect events or automatically verify kills, trades or quest credit. Standard sources can describe versions newer than Tibia 13.5. Live Origins behavior has not been tested.

See [route sources](#route-sources) below for full references.

## Access chains in 1.9.21

Choose **Main → Quests → Access chains**. The first column opens the quest checklist. The second opens its chapters. The wide layout adds a third button that opens the first unchecked step. In compact mode use Walkthrough and Jump to step. Reading a page will not start the quest. Check a step by selecting its row. Step counts are local and separate from a game-confirmed reward. The Bot Journal count also includes mission and supply rows.

[Origins Open Quest System](https://tibia-origins.fandom.com/wiki/Quests) opens areas, doors and travel. Level, cooldown, room and reward conditions may still apply. The routes below describe standard Tibia for players pursuing the mission log and rewards. Check the in-game log before spending items. The five guides add 297 steps across 55 chapters. Some route details, especially the Goroma tunnels, are easiest to follow using the maps in the linked guides.

- [Efreet](https://tibia.fandom.com/wiki/The_Djinn_War_-_Efreet_Faction) and [Marid](https://tibia.fandom.com/wiki/The_Djinn_War_-_Marid_Faction) are exclusive choices in standard Tibia. The dashboard keeps separate records to accommodate Origins characters. Check To Appease the Mighty before joining.
- [Explorer Society](https://tibia.fandom.com/wiki/The_Explorer_Society_Quest) covers rank progression, extra assignments and portals. Start at Joining for Yalahar. The extra assignments are individually selectable.
- [In Service of Yalahar](https://tibia.fandom.com/wiki/In_Service_of_Yalahar_Quest) includes the approach, optional sea routes, ten missions and rewards. On paired rows follow only the option for Palimuth (P) or Azerus (A). A check records that you handled the row, not which side you took. Follow the server prompt for the final selection.
- [Shattered Isles](https://tibia.fandom.com/wiki/The_Shattered_Isles_Quest) includes independent island routes and pirate missions. Use Chapters to select a destination directly. Optional activities count toward the local checklist, so use Complete after claiming the desired reward.

The steps in collection/walks.lua are abbreviated adaptations of these TibiaWiki contributor guides under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). The server note paraphrases the Origins Wiki contributors.

## Dashboard lists

- **Main → Outfit Materials** opens the directory. Choose an outfit to see each material, count and shortage. Use **Next** to continue through its pages and then the following outfit.
- **Main → Grizzly Tasks** keeps level ranges, All and Done once above the task rows. Next continues to the next range after the last page.
- **Main → Quests → All → select a quest → Wiki guide** shows available reference details. Checklist returns to local progress.

The reference data in collection/wiki.lua adapts [TibiaWiki's quest tables](https://tibia.fandom.com/wiki/Quests) by its contributors, abbreviated and reorganized under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). 294 entries match table rows. The remaining 71 have shorter event, access or log notes. Additional references include [Tibia Origins Wiki](https://tibia-origins.fandom.com/wiki/Quests), [TibiaWiki Brasil](https://www.tibiawiki.com.br/Quest_Log) and [Tibia.gg](https://tibia.gg/en/articles/mini-world-changes). These are summaries. Standard levels and rewards may differ on Origins or from version 13.5. Verify against the in-game log.

## Step-by-step walkthroughs

Open **Main → Quests → Walkthroughs**, pick a title, then choose **Walkthrough** or **Steps**. Use Next for longer routes. Click any cell in a step row to check or undo it. Reading a guide leaves the quest untouched. The first check starts local tracking. Use Checklist and Complete after claiming the reward. Checking or undoing a walkthrough step leaves completed quests complete.

The Bot Journal shares these checks. Its total also includes supplies, older mission checks and personal notes. These steps never move your character, send NPC chat, or confirm a server reward. These are standard Tibia routes. Origins availability, item trades and crafting times need live verification.

The following TibiaWiki contributor articles were condensed and reorganized for collection/walks.lua. The adapted walkthrough data is available under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

- [Bear Room Quest](https://tibia.fandom.com/wiki/Bear_Room_Quest)
- [Citizen Outfits Quest on Rook](https://tibia.fandom.com/wiki/Citizen_Outfits_Quest_on_Rook)
- [Combat Knife Quest](https://tibia.fandom.com/wiki/Combat_Knife_Quest)
- [Doublet Quest](https://tibia.fandom.com/wiki/Doublet_Quest)
- [Dragon Corpse Quest](https://tibia.fandom.com/wiki/Dragon_Corpse_Quest)
- [Druid Outfits Quest on Rook](https://tibia.fandom.com/wiki/Druid_Outfits_Quest_on_Rook)
- [Goblin Temple Quest](https://tibia.fandom.com/wiki/Goblin_Temple_Quest)
- [Katana Quest](https://tibia.fandom.com/wiki/Katana_Quest)
- [Minotaur Hell Quest](https://tibia.fandom.com/wiki/Minotaur_Hell_Quest)
- [Pick Quest](https://tibia.fandom.com/wiki/Pick_Quest)
- [Present Quest](https://tibia.fandom.com/wiki/Present_Quest)
- [Rapier Quest](https://tibia.fandom.com/wiki/Rapier_Quest)
- [Short Sword Quest](https://tibia.fandom.com/wiki/Short_Sword_Quest)
- [Small Health Potion Quest](https://tibia.fandom.com/wiki/Small_Health_Potion_Quest)
- [Studded Legs Quest](https://tibia.fandom.com/wiki/Studded_Legs_Quest)
- [Studded Shield Quest](https://tibia.fandom.com/wiki/Studded_Shield_Quest)

## 1.9.19 starter and mainland routes

**Quests → Rookgaard** includes 25 guides. This starter group covers all 24 previous entries plus the historical Brave New World skip path. The area above the steps distinguishes Rookgaard, Dawnport, Festival and Legacy. Read the first steps before acting. The Beginning, Torch and Brave New World are historical. A guide does not establish availability on Origins. Newhaven is outside the 13.5 baseline.

**Quests → Mainland guides** shows the available mainland walkthroughs. On any walkthrough choose **Jump to step** to go to the page containing the first unchecked step. Check off steps that do not apply if you want the button to skip them. Coordinates are standard map X, Y, floor. The Rookie Guard source gives two catapults in the route and four in the dialogue. Follow the local NPC prompt.

Additional walkthrough sources, condensed and reorganized under the same terms as above.

- [Captain Iglues Treasure Quest](https://tibia.fandom.com/wiki/Captain_Iglues_Treasure_Quest)
- [Child of Destiny](https://tibia.fandom.com/wiki/Child_of_Destiny_Quest)
- [Dawnport Quest](https://tibia.fandom.com/wiki/Dawnport_Quest)
- [Sanctuary of the Lizard God Quest](https://tibia.fandom.com/wiki/Sanctuary_of_the_Lizard_God_Quest)
- [Tutorial](https://tibia.fandom.com/wiki/Tutorial)
- [The Beginning](https://tibia.fandom.com/wiki/The_Beginning_Quest)
- [Torch Quest](https://tibia.fandom.com/wiki/Torch_Quest)
- [The Rookie Guard](https://tibia.fandom.com/wiki/The_Rookie_Guard_Quest)
- [Arito's Task Quest](https://tibia.fandom.com/wiki/Arito%27s_Task_Quest)
- [Nomads Land Quest](https://tibia.fandom.com/wiki/Nomads_Land_Quest)
- [Black Knight Quest](https://tibia.fandom.com/wiki/Black_Knight_Quest)
- [Crusader Helmet Quest](https://tibia.fandom.com/wiki/Crusader_Helmet_Quest)
- [Noble Armor Quest](https://tibia.fandom.com/wiki/Noble_Armor_Quest)
- [Barbarian Axe Quest](https://tibia.fandom.com/wiki/Barbarian_Axe_Quest)
- [Stealth Ring Quest](https://tibia.fandom.com/wiki/Stealth_Ring_Quest)
- [Deeper Fibula Quest](https://tibia.fandom.com/wiki/Deeper_Fibula_Quest)
- [Demon Helmet Quest](https://tibia.fandom.com/wiki/Demon_Helmet_Quest)

The [Brave New World skip report](https://www.tibiaqa.com/30291/in-which-quests-can-we-take-a-shortcut-and-skip-missions) is community evidence. Confirm the log title in game.

## Mainland additions in 1.9.20

**Main → Quests → Mainland guides** listed 38 routes in 1.9.20. Use **Next** for later titles. Open **Chapters** on The Ice Islands or Barbarian Arena to jump to a mission or difficulty. Selecting a chapter only changes pages. The first row of that chapter is highlighted. Checklist progress remains local to the character.

These 24 guides include the newly indexed Spike Sword Quest. They summarize standard Tibia directions and may require the linked maps for exact turns, especially in the Parchment Room, Okolnir and Formorgar Mines. Confirm local access rules, prices and rewards before spending supplies. Adapted and condensed from these TibiaWiki contributor pages under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

- [Barbarian Arena Quest](https://tibia.fandom.com/wiki/Barbarian_Arena_Quest)
- [Barbarian Test Quest](https://tibia.fandom.com/wiki/Barbarian_Test_Quest)
- [Battle Axe Quest](https://tibia.fandom.com/wiki/Battle_Axe_Quest)
- [Behemoth Quest](https://tibia.fandom.com/wiki/Behemoth_Quest)
- [Berserk Potion Quest](https://tibia.fandom.com/wiki/Berserk_Potion_Quest)
- [Berserker Treasure Quest](https://tibia.fandom.com/wiki/Berserker_Treasure_Quest)
- [Darashia Dragon Quest](https://tibia.fandom.com/wiki/Darashia_Dragon_Quest)
- [Dragon Tower Quest](https://tibia.fandom.com/wiki/Dragon_Tower_Quest)
- [Edron Goblin Quest](https://tibia.fandom.com/wiki/Edron_Goblin_Quest)
- [Elvenbane Quest](https://tibia.fandom.com/wiki/Elvenbane_Quest)
- [Fire Axe Quest](https://tibia.fandom.com/wiki/Fire_Axe_Quest)
- [Frost Dragon Quest](https://tibia.fandom.com/wiki/Frost_Dragon_Quest)
- [Hydra Egg Quest](https://tibia.fandom.com/wiki/Hydra_Egg_Quest)
- [Lion Trophy Quest](https://tibia.fandom.com/wiki/Lion_Trophy_Quest)
- [Medusa Shield Quest](https://tibia.fandom.com/wiki/Medusa_Shield_Quest)
- [Naginata Quest](https://tibia.fandom.com/wiki/Naginata_Quest)
- [Orc Fortress Quest](https://tibia.fandom.com/wiki/Orc_Fortress_Quest)
- [Orc Shaman Quest](https://tibia.fandom.com/wiki/Orc_Shaman_Quest)
- [Parchment Room Quest](https://tibia.fandom.com/wiki/Parchment_Room_Quest)
- [Sam's Old Backpack Quest](https://tibia.fandom.com/wiki/Sam%27s_Old_Backpack_Quest)
- [Scale Armor Quest](https://tibia.fandom.com/wiki/Scale_Armor_Quest)
- [Sinatuki Quest](https://tibia.fandom.com/wiki/Sinatuki_Quest)
- [Spike Sword Quest](https://tibia.fandom.com/wiki/Spike_Sword_Quest)
- [The Ice Islands](https://tibia.fandom.com/wiki/The_Ice_Islands_Quest)

## Upgrade from 1.9.x

Close the client. Duplicate your current folder, for example copy `1.9.6_Rookstayer_02` to `1.9.22_Rookstayer_02` under bot. Merge the matching folder from `1.9.22_Dashboard_Update.zip` into that copy, replacing matching files while keeping storage and routes. Check that main.lua is directly inside the profile. Keep the old folder for rollback. For a new installation use the [full profile instructions](DASHBOARD.md#install-and-check).

Select the new profile, leave hunting paused and open **Main → Bot Journal** or **Open Dashboard → Collections**. The enabled Origins Lua bot is required. If the card view fails to load, check that dashboard/journal.lua, dashboard/journal.otui and collection/index.lua were copied. The classic [Collections controls](COLLECTIONS.md) are the fallback.

## Card pictures

Keep dashboard/journal.png beside journal.lua. The 25 original illustrations are shared by subject. A picture is a visual hint. Check the card name for the exact target. When supported, the client draws linked item IDs and stash items. Bestiary and Bossiary sample visible monsters while either section is open and remember appearances until the script reloads. If the client rejects the image APIs, the journal can still draw small emblems. If images appear blank, check the PNG and profile folder name. These features have been tested with simulated client calls.

## Track a quest

1. Search by name or listed supply. Cycle **All +** to filter. Rookstayers see Rookgaard entries first.
2. Select the card and choose **Start** to track it on this character. **Pause** keeps checks. **Details** opens the summary, missions and supplies. Use **Back** and **Next** to page, **Return** to leave details and **Menu** for the regular dashboard.
3. Select a mission and use **Check** or **Undo**. Use **Add step** to record missing requirements. An empty checklist means information is missing. It does not establish that a quest is free of prerequisites.
4. For a counted material, enter the amount set aside, target amount and optional numeric item ID from the client. Save to link the material to inventory tracking. Exclude open bags and tracked stash stock from the manual quantity. [Stash estimates](COLLECTIONS.md#stash-tracking) need reconciliation after withdrawals or manual moves.
5. After confirming the reward in game, select the summary and choose **Complete**. Use **Reopen** for corrections. These actions change local records only. They do not accept quests, contact NPCs, turn in materials or read server quest flags.

## Other sections

Bestiary uses region names and observed kills. Bossiary includes 319 Origins boss entries with tiers. Grizzly tracks task targets. Outfits includes 29 guides. Stash lets you correct estimated totals. Rewards lists 84 attribute objectives. Hunts shows location suggestions. Confirm loot-based estimates against game counters, especially after party hunts. Keep a separate profile for each client.

## Coverage and sources

The reference catalog includes 366 quest and event titles. There are 25 starter guides and 38 mainland guides. Some missions are partial. Tools, alternative items and access requirements may be optional on Origins. Standard Tibia 13.5 is the requested baseline. The index filters known later versions and labels missing release data where available. This is not a complete historical snapshot or a live server database.

- [TibiaGG quest index](https://tibia.gg/en/wiki/quests), [The Rookie Guard](https://tibia.gg/en/wiki/the-rookie-guard) and [Forgotten Knowledge](https://tibia.gg/en/wiki/forgotten-knowledge) supplied reference facts for titles, versions, supplies and mission labels.
- Tibia Origins Wiki contributors supplied [quest changes](https://tibia-origins.fandom.com/wiki/Quests), [boss tiers](https://tibia-origins.fandom.com/wiki/Bosses) and [attribute objectives](https://tibia-origins.fandom.com/wiki/Quest_Attribute_Rewards). Origins-specific notes take priority where available. Wiki-derived data was filtered, condensed and reorganized for cards. Adapted Origins wiki material in collection/index.lua is shared under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

Run `lua tests/journal.lua` and `lua tests/collections.lua` from the repository root. Simulated widgets test interactions and storage. Check actual font widths, focus and window fit in Origins before hunting.

## Finding the menu and suggestions

Check **Config version 1.9.22** on Main after switching profiles. A window titled 1.9.6 is running the old interface. Select **Main → Bot Journal** for cards or **Main → Suggest Hunts** for the location browser. A single Rookstayer ZIP is sufficient. Extract it into its own named folder with main.lua at the top. Keep your old profile. To retain settings, close the client and copy the old storage folder and personal routes and target presets into the new profile before opening it.

With an empty character, browse locations immediately. Rookstayers see Rookgaard first. Select **Creatures**, choose a species and use **View goal** to open Bestiary. For a preset task use **Grizzly → select a task → Track**. Verify the target count against Origins. Tracking does not accept an NPC task. **Hunts → Refresh** recalculates the list. Session matches are observations from loot messages. Goal matches come from open Bestiary entries, Grizzly tasks, eligible bosses and missing materials with creature mappings. Browsing does not check access or character safety or start walking. The game quest log is not imported.

Open **Dashboard → Inventory → NPC shop cards**. Use Shop settings, New buy or New sell. Saving updates the order plan. Return via Menu and use Inventory to preview and confirm. The classic editors remain available as a fallback when the journal cannot be opened.

## Read the Origins Quest Log

Press **Main → Read Quest Log**. If the game log is closed, open the game's **Quest Tracker → Add Tracked Quest** within 30 seconds. Press the bot button again to cancel a pending scan. If the native window covers the review cards, close it after the scan. Use **Bot Journal** for ordinary browsing.

The reader checks visible English labels exposed to Lua under the Quest Log window. It ignores the footer count, unknown names, conflicting labels and hidden controls. Search filters, unloaded rows or client restrictions can limit the matches. Clear the search and enable Show Completed for the widest coverage. If the UI is unavailable, use the local cards manually. The 30-row screenshot is a test fixture only. No character progress is preloaded.

**Apply done** saves matched rows explicitly marked completed. **Save done** handles one entry. **Track** starts local tracking of an unmarked row. **Details** opens the checklist. Unmarked and missing rows never clear existing completions. This does not read mission text, claim rewards, accept quests or change the native tracker. Re-scan to check for changes.

## 1.9.22 quick access

Main has four direct buttons for Quests, Grizzly Tasks, Bosses and Outfit Materials. The standard dashboard has a three-column Collections home with a compact fallback. Bot Journal opens the illustrated view. Use Classic controls only for older tools. The standard pages use existing dashboard widgets even if journal styles fail.

Select Outfit Materials, a name and an item. Use the quantity buttons, Fill to goal or the keypad. An optional ID links bags and estimated stash deposits. Manual amounts exclude both for linked items. Missing only hides completed rows. NPC / access shows the guide. The 29 reference guides include two Rookgaard variants and 127 material lines, including partial recipes. Verify server-specific alternatives before turn-in. The guide does not claim to cover every outfit.

See [the complete task and boss list](TASKS.md) for levels, points, linked bosses and history. Use Inventory → NPC shop cards → How to trade for the shop steps. Select a field and use the numeric keypad to change it. Merchant selection uses visible NPCs.


## Route sources

The 1.9.22 data in collection/catalog.lua condenses and rearranges quest facts into original checklist wording. The following pages on TibiaGG credit the corresponding TibiaWiki quest and spoiler contributors. The adapted route data is shared under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). The five local navigation summaries for Adventurers Guild, Friends and Traders, Outfit and Addon Quests, Lower Roshamuul and The Ultimate Challenges use the existing quest index. Origins adjustments follow the local server notes referenced above. When a longer guide has a map, follow its landmarks and confirm switches in the game.

- [20 Years a Cook](https://tibia.gg/en/wiki/20-years-a-cook)
- [25 Years of Tibia](https://tibia.gg/en/wiki/25-years-of-tibia)
- [A Father's Burden](https://tibia.gg/en/wiki/a-fathers-burden)
- [A Piece of Cake](https://tibia.gg/en/wiki/a-piece-of-cake)
- [A Pirate's Death to Me](https://tibia.gg/en/wiki/a-pirates-death-to-me)
- [A Pirate's Tail](https://tibia.gg/en/wiki/a-pirates-tail)
- [Adorned UH Rune Quest](https://tibia.gg/en/wiki/adorned-uh-rune-quest)
- [Adventures of Galthen](https://tibia.gg/en/wiki/adventures-of-galthen)
- [Afflicted Outfits Quest](https://tibia.gg/en/wiki/afflicted-outfits-quest)
- [Against the Spider Cult Quest](https://tibia.gg/en/wiki/against-the-spider-cult-quest)
- [Alawar's Vault Quest](https://tibia.gg/en/wiki/alawars-vault-quest)
- [An Interest In Botany Quest](https://tibia.gg/en/wiki/an-interest-in-botany-quest)
- [An Uneasy Alliance](https://tibia.gg/en/wiki/an-uneasy-alliance)
- [Ancient Aucar Outfits Quest](https://tibia.gg/en/wiki/ancient-aucar-outfits-quest)
- [Annual Autumn Vintage](https://tibia.gg/en/wiki/annual-autumn-vintage)
- [Assassin Outfits Quest](https://tibia.gg/en/wiki/assassin-outfits-quest)
- [Asura Palace Quest](https://tibia.gg/en/wiki/asura-palace-quest)
- [Awash World Change](https://tibia.gg/en/wiki/awash-world-change)
- [Bank Robbery Mini World Change](https://tibia.gg/en/wiki/bank-robbery-mini-world-change)
- [Barbarian Outfits Quest](https://tibia.gg/en/wiki/barbarian-outfits-quest)
- [Battle Mage Outfits Quest](https://tibia.gg/en/wiki/battle-mage-outfits-quest)
- [Beggar Outfits Quest](https://tibia.gg/en/wiki/beggar-outfits-quest)
- [Bewitched](https://tibia.gg/en/wiki/bewitched)
- [Bigfoot's Burden](https://tibia.gg/en/wiki/bigfoots-burden)
- [Blood Brothers](https://tibia.gg/en/wiki/blood-brothers)
- [Blood Herb Quest](https://tibia.gg/en/wiki/blood-herb-quest)
- [Bored Mini World Change](https://tibia.gg/en/wiki/bored-mini-world-change)
- [Braindeath Quest](https://tibia.gg/en/wiki/braindeath-quest)
- [Brotherhood Outfits Quest](https://tibia.gg/en/wiki/brotherhood-outfits-quest)
- [Cartography 101 Quest](https://tibia.gg/en/wiki/cartography-101-quest)
- [Cave Explorer Outfits Quest](https://tibia.gg/en/wiki/cave-explorer-outfits-quest)
- [Chakoya Iceberg Mini World Change](https://tibia.gg/en/wiki/chakoya-iceberg-mini-world-change)
- [Children of the Revolution](https://tibia.gg/en/wiki/children-of-the-revolution)
- [Chyllfroest Mini World Change](https://tibia.gg/en/wiki/chyllfroest-mini-world-change)
- [Circle Room Quest](https://tibia.gg/en/wiki/circle-room-quest)
- [Citizen Outfits Quest](https://tibia.gg/en/wiki/citizen-outfits-quest)
- [Citizen of Issavi Outfits Quest](https://tibia.gg/en/wiki/citizen-of-issavi-outfits-quest)
- [Crystal Wand Quest](https://tibia.gg/en/wiki/crystal-wand-quest)
- [Crystal Warlord Outfits Quest](https://tibia.gg/en/wiki/crystal-warlord-outfits-quest)
- [Cults of Tibia](https://tibia.gg/en/wiki/cults-of-tibia)
- [Dangerous Depths](https://tibia.gg/en/wiki/dangerous-depths)
- [Dark Armor Quest](https://tibia.gg/en/wiki/dark-armor-quest)
- [Dark Trails](https://tibia.gg/en/wiki/dark-trails)
- [Dead Archer Quest](https://tibia.gg/en/wiki/dead-archer-quest)
- [Decaying Defender Outfits Quest](https://tibia.gg/en/wiki/decaying-defender-outfits-quest)
- [Deepling Outfits Quest](https://tibia.gg/en/wiki/deepling-outfits-quest)
- [Deeplings World Change](https://tibia.gg/en/wiki/deeplings-world-change)
- [Demon Outfits Quest](https://tibia.gg/en/wiki/demon-outfits-quest)
- [Demon Wars World Change](https://tibia.gg/en/wiki/demon-wars-world-change)
- [Demon's Lullaby](https://tibia.gg/en/wiki/demons-lullaby)
- [Demona Ring Quest](https://tibia.gg/en/wiki/demona-ring-quest)
- [Devil Helmet Quest](https://tibia.gg/en/wiki/devil-helmet-quest)
- [Devovorga's Essence Mini World Change](https://tibia.gg/en/wiki/devovorgas-essence-mini-world-change)
- [Discoverer Outfits Quest](https://tibia.gg/en/wiki/discoverer-outfits-quest)
- [Double Hero Quest](https://tibia.gg/en/wiki/double-hero-quest)
- [Down the Drain Mini World Change](https://tibia.gg/en/wiki/down-the-drain-mini-world-change)
- [Draccoon Herald Outfits Quest](https://tibia.gg/en/wiki/draccoon-herald-outfits-quest)
- [Draconia Quest](https://tibia.gg/en/wiki/draconia-quest)
- [Dragon Slayer Outfits Quest](https://tibia.gg/en/wiki/dragon-slayer-outfits-quest)
- [Dream Warden Outfits Quest](https://tibia.gg/en/wiki/dream-warden-outfits-quest)
- [Dream Warrior Outfits Quest](https://tibia.gg/en/wiki/dream-warrior-outfits-quest)
- [Dreamer's Challenge Quest](https://tibia.gg/en/wiki/dreamers-challenge-quest)
- [Druid Outfits Quest](https://tibia.gg/en/wiki/druid-outfits-quest)
- [Elemental Spheres](https://tibia.gg/en/wiki/elemental-spheres)
- [Elementalist Outfits Quest](https://tibia.gg/en/wiki/elementalist-outfits-quest)
- [Elephant Tusk Quest](https://tibia.gg/en/wiki/elephant-tusk-quest)
- [Emperor's Cookies Quest](https://tibia.gg/en/wiki/emperors-cookies-quest)
- [Explorer Brooch Quest](https://tibia.gg/en/wiki/explorer-brooch-quest)
- [Falconer Outfits Quest](https://tibia.gg/en/wiki/falconer-outfits-quest)
- [Fanfare Quest](https://tibia.gg/en/wiki/fanfare-quest)
- [Feaster of Souls](https://tibia.gg/en/wiki/feaster-of-souls)
- [Ferumbras' Ascension Quest](https://tibia.gg/en/wiki/ferumbras-ascension-quest)
- [Festive Outfits Quest](https://tibia.gg/en/wiki/festive-outfits-quest)
- [Fire from the Earth Mini World Change](https://tibia.gg/en/wiki/fire-from-the-earth-mini-world-change)
- [Fire-Fighter Outfits Quest](https://tibia.gg/en/wiki/fire-fighter-outfits-quest)
- [Fishing Box Quest](https://tibia.gg/en/wiki/fishing-box-quest)
- [Forgotten Knowledge](https://tibia.gg/en/wiki/forgotten-knowledge)
- [Formal Dress Outfits Quest](https://tibia.gg/en/wiki/formal-dress-outfits-quest)
- [Formorgar Mines Hoist Quest](https://tibia.gg/en/wiki/formorgar-mines-hoist-quest)
- [Formorgar Mines Quest](https://tibia.gg/en/wiki/formorgar-mines-quest)
- [Fury Gates Mini World Change](https://tibia.gg/en/wiki/fury-gates-mini-world-change)
- [Geomancer Quest](https://tibia.gg/en/wiki/geomancer-quest)
- [Ghoul Room Quest](https://tibia.gg/en/wiki/ghoul-room-quest)
- [Giant Smithhammer Quest](https://tibia.gg/en/wiki/giant-smithhammer-quest)
- [Glooth Engineer Outfits Quest](https://tibia.gg/en/wiki/glooth-engineer-outfits-quest)
- [Glooth Glider Quest](https://tibia.gg/en/wiki/glooth-glider-quest)
- [Goblin Merchant](https://tibia.gg/en/wiki/goblin-merchant)
- [Golden Outfits Quest](https://tibia.gg/en/wiki/golden-outfits-quest)
- [Grave Danger](https://tibia.gg/en/wiki/grave-danger)
- [Griffin Shield Quest](https://tibia.gg/en/wiki/griffin-shield-quest)
- [Grimvale](https://tibia.gg/en/wiki/grimvale)
- [Grimvale Mini World Change](https://tibia.gg/en/wiki/grimvale-mini-world-change)
- [Hand of the Inquisition Outfits Quest](https://tibia.gg/en/wiki/hand-of-the-inquisition-outfits-quest)
- [Heart of Destruction](https://tibia.gg/en/wiki/heart-of-destruction)
- [Heaven Blossom Quest](https://tibia.gg/en/wiki/heaven-blossom-quest)
- [Hero of Rathleton](https://tibia.gg/en/wiki/hero-of-rathleton)
- [Hidden Threats Quest](https://tibia.gg/en/wiki/hidden-threats-quest)
- [Hive Born World Change](https://tibia.gg/en/wiki/hive-born-world-change)
- [Hive Outpost Mini World Change](https://tibia.gg/en/wiki/hive-outpost-mini-world-change)
- [Horse Station World Change](https://tibia.gg/en/wiki/horse-station-world-change)
- [Hot Cuisine](https://tibia.gg/en/wiki/hot-cuisine)
- [Hunter Outfits Quest](https://tibia.gg/en/wiki/hunter-outfits-quest)
- [Hunting for Tokens Quest](https://tibia.gg/en/wiki/hunting-for-tokens-quest)
- [Insectoid Invasion World Change](https://tibia.gg/en/wiki/insectoid-invasion-world-change)
- [Insectoid Outfits Quest](https://tibia.gg/en/wiki/insectoid-outfits-quest)
- [Into The Bone Pit Quest](https://tibia.gg/en/wiki/into-the-bone-pit-quest)
- [Inukaya Quest](https://tibia.gg/en/wiki/inukaya-quest)
- [Iron Hammer Quest](https://tibia.gg/en/wiki/iron-hammer-quest)
- [Iron Helmet Quest](https://tibia.gg/en/wiki/iron-helmet-quest)
- [Iron Ore Quest](https://tibia.gg/en/wiki/iron-ore-quest)
- [Isle of the Mists Quest](https://tibia.gg/en/wiki/isle-of-the-mists-quest)
- [Jack to the Future Quest](https://tibia.gg/en/wiki/jack-to-the-future-quest)
- [Jester Outfits Quest](https://tibia.gg/en/wiki/jester-outfits-quest)
- [Jungle Camp Mini World Change](https://tibia.gg/en/wiki/jungle-camp-mini-world-change)
- [Killing in the Name of...](https://tibia.gg/en/wiki/killing-in-the-name-of)
- [Kilmaresh (Quest)](https://tibia.gg/en/wiki/kilmaresh-quest)
- [Kingsday Mini World Change](https://tibia.gg/en/wiki/kingsday-mini-world-change)
- [Kissing a Pig](https://tibia.gg/en/wiki/kissing-a-pig)
- [Knight Outfits Quest](https://tibia.gg/en/wiki/knight-outfits-quest)
- [Koshei the Deathless Quest](https://tibia.gg/en/wiki/koshei-the-deathless-quest)
- [Krailos (Quest)](https://tibia.gg/en/wiki/krailos-quest)
- [Last Creep Standing](https://tibia.gg/en/wiki/last-creep-standing)
- [Life Ring Quest](https://tibia.gg/en/wiki/life-ring-quest)
- [Lion's Rock Quest](https://tibia.gg/en/wiki/lions-rock-quest)
- [Liquid Black](https://tibia.gg/en/wiki/liquid-black)
- [Lone Medusa Quest](https://tibia.gg/en/wiki/lone-medusa-quest)
- [Longsword Quest](https://tibia.gg/en/wiki/longsword-quest)
- [Loose Ends](https://tibia.gg/en/wiki/loose-ends)
- [Lottery Ticket Quest](https://tibia.gg/en/wiki/lottery-ticket-quest)
- [Lumberjack Mini World Change](https://tibia.gg/en/wiki/lumberjack-mini-world-change)
- [Machinery of War Quest](https://tibia.gg/en/wiki/machinery-of-war-quest)
- [Mad Mage Room Quest](https://tibia.gg/en/wiki/mad-mage-room-quest)
- [Mage Outfits Quest](https://tibia.gg/en/wiki/mage-outfits-quest)
- [Makeshift Warrior Outfits Quest](https://tibia.gg/en/wiki/makeshift-warrior-outfits-quest)
- [Marlin Trophy Quest](https://tibia.gg/en/wiki/marlin-trophy-quest)
- [Mastermind Potion Quest](https://tibia.gg/en/wiki/mastermind-potion-quest)
- [Measuring Tibia](https://tibia.gg/en/wiki/measuring-tibia)
- [Minotaur Leather Quest](https://tibia.gg/en/wiki/minotaur-leather-quest)
- [Mintwallin Cyclops Quest](https://tibia.gg/en/wiki/mintwallin-cyclops-quest)
- [Newly Wed Outfits Quest](https://tibia.gg/en/wiki/newly-wed-outfits-quest)
- [Nightmare Isles Mini World Change](https://tibia.gg/en/wiki/nightmare-isles-mini-world-change)
- [Nightmare Outfits Quest](https://tibia.gg/en/wiki/nightmare-outfits-quest)
- [Nightmare Teddy Quest](https://tibia.gg/en/wiki/nightmare-teddy-quest)
- [Nimmersatt's Lair](https://tibia.gg/en/wiki/nimmersatts-lair)
- [Nobleman Outfits Quest](https://tibia.gg/en/wiki/nobleman-outfits-quest)
- [Nomads Mini World Change](https://tibia.gg/en/wiki/nomads-mini-world-change)
- [Noodles is Gone Mini World Change](https://tibia.gg/en/wiki/noodles-is-gone-mini-world-change)
- [Norseman Outfits Quest](https://tibia.gg/en/wiki/norseman-outfits-quest)
- [Obsidian Knife Quest](https://tibia.gg/en/wiki/obsidian-knife-quest)
- [Opticording Sphere Quest](https://tibia.gg/en/wiki/opticording-sphere-quest)
- [Oramond (Quest)](https://tibia.gg/en/wiki/oramond-quest)
- [Orcsoberfest](https://tibia.gg/en/wiki/orcsoberfest)
- [Oriental Outfits Quest](https://tibia.gg/en/wiki/oriental-outfits-quest)
- [Oriental Trader Mini World Change](https://tibia.gg/en/wiki/oriental-trader-mini-world-change)
- [Ornamented Shield Quest](https://tibia.gg/en/wiki/ornamented-shield-quest)
- [Overhunting World Change](https://tibia.gg/en/wiki/overhunting-world-change)
- [Panpipe Quest](https://tibia.gg/en/wiki/panpipe-quest)
- [Pilgrimage of Ashes Quest](https://tibia.gg/en/wiki/pilgrimage-of-ashes-quest)
- [Pirate Outfits Quest](https://tibia.gg/en/wiki/pirate-outfits-quest)
- [Plate Armor Quest](https://tibia.gg/en/wiki/plate-armor-quest)
- [Poacher Caves Mini World Change](https://tibia.gg/en/wiki/poacher-caves-mini-world-change)
- [Podzilla](https://tibia.gg/en/wiki/podzilla)
- [Poison Daggers Quest](https://tibia.gg/en/wiki/poison-daggers-quest)
- [Poltergeist Outfits Quest](https://tibia.gg/en/wiki/poltergeist-outfits-quest)
- [Power Bolts Quest](https://tibia.gg/en/wiki/power-bolts-quest)
- [Power Ring Quest](https://tibia.gg/en/wiki/power-ring-quest)
- [Primal Ordeal](https://tibia.gg/en/wiki/primal-ordeal)
- [Purple Tome Quest](https://tibia.gg/en/wiki/purple-tome-quest)
- [Rascoohan Outfits Quest](https://tibia.gg/en/wiki/rascoohan-outfits-quest)
- [Rathleton (Quest)](https://tibia.gg/en/wiki/rathleton-quest)
- [Realm of Dreams Quest](https://tibia.gg/en/wiki/realm-of-dreams-quest)
- [Research and Development Quest](https://tibia.gg/en/wiki/research-and-development-quest)
- [Rest in Hallowed Ground Quest](https://tibia.gg/en/wiki/rest-in-hallowed-ground-quest)
- [Revenant Outfits Quest](https://tibia.gg/en/wiki/revenant-outfits-quest)
- [Rift Warrior Outfits Quest](https://tibia.gg/en/wiki/rift-warrior-outfits-quest)
- [Ring Quest](https://tibia.gg/en/wiki/ring-quest)
- [Rise of Devovorga](https://tibia.gg/en/wiki/rise-of-devovorga)
- [River Runs Deep Mini World Change](https://tibia.gg/en/wiki/river-runs-deep-mini-world-change)
- [Rootwalker Outfits Quest](https://tibia.gg/en/wiki/rootwalker-outfits-quest)
- [Roshamuul (Quest)](https://tibia.gg/en/wiki/roshamuul-quest)
- [Rotten Blood](https://tibia.gg/en/wiki/rotten-blood)
- [Rottin Wood and the Married Men](https://tibia.gg/en/wiki/rottin-wood-and-the-married-men)
- [Royal Bounacean Advisor Outfits Quest](https://tibia.gg/en/wiki/royal-bounacean-advisor-outfits-quest)
- [Royal Costume Outfits Quest](https://tibia.gg/en/wiki/royal-costume-outfits-quest)
- [Sea of Light](https://tibia.gg/en/wiki/sea-of-light)
- [Secret Service](https://tibia.gg/en/wiki/secret-service)
- [Serpentine Tower Quest](https://tibia.gg/en/wiki/serpentine-tower-quest)
- [Shadows of Yalahar](https://tibia.gg/en/wiki/shadows-of-yalahar)
- [Shaman Outfits Quest](https://tibia.gg/en/wiki/shaman-outfits-quest)
- [Shaman Treasure Quest](https://tibia.gg/en/wiki/shaman-treasure-quest)
- [Silver Amulet Quest](https://tibia.gg/en/wiki/silver-amulet-quest)
- [Silver Brooch Quest](https://tibia.gg/en/wiki/silver-brooch-quest)
- [Six Rubies Quest](https://tibia.gg/en/wiki/six-rubies-quest)
- [Skeleton Decoration Quest](https://tibia.gg/en/wiki/skeleton-decoration-quest)
- [Skull of Ratha Quest](https://tibia.gg/en/wiki/skull-of-ratha-quest)
- [Small Ruby Quest](https://tibia.gg/en/wiki/small-ruby-quest)
- [Small Sapphire Quest](https://tibia.gg/en/wiki/small-sapphire-quest)
- [Soil Guardian Outfits Quest](https://tibia.gg/en/wiki/soil-guardian-outfits-quest)
- [Soul War](https://tibia.gg/en/wiki/soul-war)
- [Spider Nest Mini World Change](https://tibia.gg/en/wiki/spider-nest-mini-world-change)
- [Spike Tasks](https://tibia.gg/en/wiki/spike-tasks)
- [Spirit Grounds Mini World Change](https://tibia.gg/en/wiki/spirit-grounds-mini-world-change)
- [Spirithunters Quest](https://tibia.gg/en/wiki/spirithunters-quest)
- [Spring into Life](https://tibia.gg/en/wiki/spring-into-life)
- [Stampede Mini World Change](https://tibia.gg/en/wiki/stampede-mini-world-change)
- [Steal From Thieves Quest](https://tibia.gg/en/wiki/steal-from-thieves-quest)
- [Steamship World Change](https://tibia.gg/en/wiki/steamship-world-change)
- [Steel Helmet Quest](https://tibia.gg/en/wiki/steel-helmet-quest)
- [Strong Potions Quest](https://tibia.gg/en/wiki/strong-potions-quest)
- [Summoner Outfits Quest](https://tibia.gg/en/wiki/summoner-outfits-quest)
- [Swamp Fever World Change](https://tibia.gg/en/wiki/swamp-fever-world-change)
- [Thais Lighthouse Quest](https://tibia.gg/en/wiki/thais-lighthouse-quest)
- [Thawing Mini World Change](https://tibia.gg/en/wiki/thawing-mini-world-change)
- [The Ancient Tombs](https://tibia.gg/en/wiki/the-ancient-tombs)
- [The Annihilator Quest](https://tibia.gg/en/wiki/the-annihilator-quest)
- [The Ape City](https://tibia.gg/en/wiki/the-ape-city)
- [The Blessed Stake Quest](https://tibia.gg/en/wiki/the-blessed-stake-quest)
- [The Colours of Magic](https://tibia.gg/en/wiki/the-colours-of-magic)
- [The Cradle Of Monsters](https://tibia.gg/en/wiki/the-cradle-of-monsters)
- [The Cursed Crystal Quest](https://tibia.gg/en/wiki/the-cursed-crystal-quest)
- [The Demon Oak Quest](https://tibia.gg/en/wiki/the-demon-oak-quest)
- [The Desert Dungeon](https://tibia.gg/en/wiki/the-desert-dungeon)
- [The Dream Courts](https://tibia.gg/en/wiki/the-dream-courts)
- [The Exterminator Quest](https://tibia.gg/en/wiki/the-exterminator-quest)
- [The Fire-Feathered Serpent World Change](https://tibia.gg/en/wiki/the-fire-feathered-serpent-world-change)
- [The First Dragon (Quest)](https://tibia.gg/en/wiki/the-first-dragon-quest)
- [The Gravedigger of Drefia](https://tibia.gg/en/wiki/the-gravedigger-of-drefia)
- [The Great Dragon Hunt Quest](https://tibia.gg/en/wiki/the-great-dragon-hunt-quest)
- [The Hidden City of Beregar](https://tibia.gg/en/wiki/the-hidden-city-of-beregar)
- [The Hunt for the Sea Serpent Quest](https://tibia.gg/en/wiki/the-hunt-for-the-sea-serpent-quest)
- [The Inquisition](https://tibia.gg/en/wiki/the-inquisition)
- [The Isle Of Evil](https://tibia.gg/en/wiki/the-isle-of-evil)
- [The Lament](https://tibia.gg/en/wiki/the-lament)
- [The Lightbearer](https://tibia.gg/en/wiki/the-lightbearer)
- [The Lost Brother Quest](https://tibia.gg/en/wiki/the-lost-brother-quest)
- [The Mage's Tower World Change](https://tibia.gg/en/wiki/the-mages-tower-world-change)
- [The Mermaid Marina Quest](https://tibia.gg/en/wiki/the-mermaid-marina-quest)
- [The Mummy's Curse World Change](https://tibia.gg/en/wiki/the-mummys-curse-world-change)
- [The New Frontier](https://tibia.gg/en/wiki/the-new-frontier)
- [The Order of the Cobra](https://tibia.gg/en/wiki/the-order-of-the-cobra)
- [The Order of the Falcon](https://tibia.gg/en/wiki/the-order-of-the-falcon)
- [The Order of the Lion](https://tibia.gg/en/wiki/the-order-of-the-lion)
- [The Outlaw Camp](https://tibia.gg/en/wiki/the-outlaw-camp)
- [The Paradox Tower](https://tibia.gg/en/wiki/the-paradox-tower)
- [The Pits of Inferno](https://tibia.gg/en/wiki/the-pits-of-inferno)
- [The Postman Missions](https://tibia.gg/en/wiki/the-postman-missions)
- [The Queen of the Banshees](https://tibia.gg/en/wiki/the-queen-of-the-banshees)
- [The Repenters](https://tibia.gg/en/wiki/the-repenters)
- [The Scatterbrained Sorcerer](https://tibia.gg/en/wiki/the-scatterbrained-sorcerer)
- [The Secret Library](https://tibia.gg/en/wiki/the-secret-library)
- [The Spirit Will Get You Quest](https://tibia.gg/en/wiki/the-spirit-will-get-you-quest)
- [The Sweaty Cyclops Quest](https://tibia.gg/en/wiki/the-sweaty-cyclops-quest)
- [The Tainted Souls Quest](https://tibia.gg/en/wiki/the-tainted-souls-quest)
- [The Thieves Guild](https://tibia.gg/en/wiki/the-thieves-guild)
- [The Travelling Trader Quest](https://tibia.gg/en/wiki/the-travelling-trader-quest)
- [The Ultimate Booze Quest](https://tibia.gg/en/wiki/the-ultimate-booze-quest)
- [The White Raven Monastery](https://tibia.gg/en/wiki/the-white-raven-monastery)
- [Their Master's Voice World Change](https://tibia.gg/en/wiki/their-masters-voice-world-change)
- [Thornfire World Change](https://tibia.gg/en/wiki/thornfire-world-change)
- [Threatened Dreams](https://tibia.gg/en/wiki/threatened-dreams)
- [Throwing Star Quest](https://tibia.gg/en/wiki/throwing-star-quest)
- [Tibia Anniversary](https://tibia.gg/en/wiki/tibia-anniversary)
- [Tibia Tales](https://tibia.gg/en/wiki/tibia-tales)
- [Time Ring Quest](https://tibia.gg/en/wiki/time-ring-quest)
- [Tinder Box Quest](https://tibia.gg/en/wiki/tinder-box-quest)
- [To Appease the Mighty Quest](https://tibia.gg/en/wiki/to-appease-the-mighty-quest)
- [To Blind the Enemy Quest](https://tibia.gg/en/wiki/to-blind-the-enemy-quest)
- [To Outfox a Fox Quest](https://tibia.gg/en/wiki/to-outfox-a-fox-quest)
- [Tomes of Knowledge Quest](https://tibia.gg/en/wiki/tomes-of-knowledge-quest)
- [Too Hot To Handle](https://tibia.gg/en/wiki/too-hot-to-handle)
- [Top of the City Quest](https://tibia.gg/en/wiki/top-of-the-city-quest)
- [Tower Defence Quest](https://tibia.gg/en/wiki/tower-defence-quest)
- [Treasure Hunt Quest](https://tibia.gg/en/wiki/treasure-hunt-quest)
- [Treasure Island Quest](https://tibia.gg/en/wiki/treasure-island-quest)
- [Triangle Tower Quest](https://tibia.gg/en/wiki/triangle-tower-quest)
- [Troll Cave Quest](https://tibia.gg/en/wiki/troll-cave-quest)
- [Troll Sabotage Quest](https://tibia.gg/en/wiki/troll-sabotage-quest)
- [Twenty Miles Beneath The Sea](https://tibia.gg/en/wiki/twenty-miles-beneath-the-sea)
- [Twisted Waters World Change](https://tibia.gg/en/wiki/twisted-waters-world-change)
- [Unnatural Selection](https://tibia.gg/en/wiki/unnatural-selection)
- [Vampire Hunter Quest](https://tibia.gg/en/wiki/vampire-hunter-quest)
- [Vampire Shield Quest](https://tibia.gg/en/wiki/vampire-shield-quest)
- [Venore Daily Tasks](https://tibia.gg/en/wiki/venore-daily-tasks)
- [Voodoo Doll Quest](https://tibia.gg/en/wiki/voodoo-doll-quest)
- [War Against The Hive](https://tibia.gg/en/wiki/war-against-the-hive)
- [Warmaster Outfits Quest](https://tibia.gg/en/wiki/warmaster-outfits-quest)
- [Warpath Mini World Change](https://tibia.gg/en/wiki/warpath-mini-world-change)
- [Warrior Outfits Quest](https://tibia.gg/en/wiki/warrior-outfits-quest)
- [Waterfall Quest](https://tibia.gg/en/wiki/waterfall-quest)
- [Waterskin of Mead Quest](https://tibia.gg/en/wiki/waterskin-of-mead-quest)
- [Wayfarer Outfits Quest](https://tibia.gg/en/wiki/wayfarer-outfits-quest)
- [Wedding Ring Quest](https://tibia.gg/en/wiki/wedding-ring-quest)
- [What a foolish Quest](https://tibia.gg/en/wiki/what-a-foolish-quest)
- [Winterlight Solstice](https://tibia.gg/en/wiki/winterlight-solstice)
- [Within the Tides](https://tibia.gg/en/wiki/within-the-tides)
- [Wizard Outfits Quest](https://tibia.gg/en/wiki/wizard-outfits-quest)
- [Wrath of the Emperor](https://tibia.gg/en/wiki/wrath-of-the-emperor)
- [Yalaharian Outfits Quest](https://tibia.gg/en/wiki/yalaharian-outfits-quest)
