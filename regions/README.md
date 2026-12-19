# Regional targeting pack

Requires TibiaBot 1.4.1 targeting files. Merge the cavebot_1.4 directory into your bot folder or copy only the desired R_*.json files to targetbot_configs. Reload and choose one in Target. Do not paste this pack into the in-game text editor.

Open Hunt_Index.html locally for search and single-profile downloads. Region names group hunting locations for convenience. They do not impose map boundaries or automatically change the active file. Matching uses the existing five-step path check. A higher base priority favors focus names (6), then regional names (3), then any other monster (1). Existing proximity, current target and low-health bonuses can change the actual attack order. No chase, luring, spell attack or looting in these profiles. Separate Paladin damage controls still apply. The wildcard includes passive monsters and summons. Use a selective profile for encounters with enemies you must leave alive.

The optional custom field gives up to 32 names priority 9 in a separate download. Keep one copy per custom hunt by renaming the file. All_5 covers unlisted areas.

## Coverage and sources

The directory groups 446 [TibiaXP / TibiaWiki listings](https://tibiaxp.com/en/locais/) into 444 distinct place and region pairs, consolidating repeated Poacher Caves entries and capitalization. Additional aliases help with familiar server names. Regional groupings and creature names draw on [TibiaGG](https://tibia.gg/en/wiki/hunting-places) and the source links in catalog.json. Names were normalized and combined across nearby regions. Priorities are editorial choices. This is not a verified spawn database for any OT server. The adapted directory data is shared under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

Build with Python 3.9+ from the repo root using `python regions/build.py`. The output is regions/dist/CaveBot_Regions.zip. Generation uses local files only.
