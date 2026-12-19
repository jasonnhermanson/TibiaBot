# 1.6.0 navigation preview

## Install and locate controls

Close the client and back up your profile. Merge the update's cavebot_1.4 folder into your bot directory. Keep the folder name so the loader finds your settings. Reload and check for 1.6.0. Never run two versions of the same module in one folder.

Only Main, Cave, Target and HP use the top row. Under Main click the full-width [+] section names for Combat, Paladin, Stake, Stash, Monitor and Tools. Click again to collapse. Hiding a section leaves its switches unchanged. On clients that don't return widget handles, the controls appear in sequence on Main.

## Record a short crossing

1. Choose a new route in Cave. Stop hunting and enable Auto Recording in the Cave editor. Scroll down on Cave for Auto tools, Nearest waypoint and tool IDs.
2. Auto tools starts on. Keep a rope (3003) and shovel (3457) in open bags. Edit the IDs if your server uses different tools. Each crossing saves the tool ID at recording time.
3. Stand still on a recognized rope spot for 0.8 seconds. For a closed dig spot, stand adjacent facing it directly north, east, south or west. Wait 0.8 seconds, then step into the opened hole within 12 seconds. Avoid pausing on these tiles unless you want the tool used. Automatic attempts require no current attack target.
4. Look for Rope saved or Dig saved after the floor changes. Turn recording off to save. Test one crossing before recording a longer route. Back up routes before editing. Earlier versions cannot read the new rope and dig actions.
5. With Auto tools off you can still use the configured tools by hand while recording. Walk away and return to retry detection. An unrecognized tool ID uses the original usewith behavior. Ordinary stairs and teleports keep position markers. A floor change alone cannot identify a shovel or rope. No spell-only detection. For a hole already open during recording, record the closed state later if you want automatic digging on replay.

## Playback and recovery

Each new action stores tool ID, source x/y/z, original tile ID, observed open ID (zero if unknown) and landing x/y/z. Replay approaches the recorded tile and waits for the expected floor within one tile of the landing. A previously observed open hole is entered without digging. If the open ID was never seen, an already-open hole may pause with Tile changed. Older usewith actions are unchanged.

Tool use is limited to three attempts. Missing tools, unexpected tiles or an unconfirmed transition pause the route. Check the Cave status, correct the obstruction and restart at that action. Same-floor no-path retries pause after six failed stationary attempts unless Skip blocked is enabled. While stopped, Nearest waypoint selects a reachable goto within 15 tiles on the current floor. Inspect the selection before restarting, especially where a route crosses itself. This does not automatically start walking.

Tile IDs are configurable in cavebot/recorder.lua. Defaults are common OTC conventions, not verified server mappings. References for the defaults include https://github.com/OTCv8/otclientv8/blob/master/modules/game_bot/default_configs/vBot_4.8/vBot/extras.lua and https://github.com/mCodex/nExBot/blob/main/cavebot/tools.lua .
