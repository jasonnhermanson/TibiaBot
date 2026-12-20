# Stash and depot • 1.7.3 preview

## Install

For a 1.7.2 update, close Origins and merge the three Lua files and classes folder in the patch into each existing profile. Keep other class modules and storage intact. For a fresh individual profile, extract its ZIP into a folder named after the profile directly under bot. Check that main.lua and cavebot.lua are directly inside the selected folder. The complete multi-client archive contains five separate versioned profile folders. Copy only the folders you use into bot. Ignore the Markdown guides when installing.

**Main** now has **Show all controls**. If you only need the menu fix on 1.7.2, replace cavebot.lua alone and reload the profile.

## One-click stash

Eligible outfit materials now count toward [outfit goals](COLLECTIONS.md#stash-tracking) after a matching stash transfer. Add a manual lock if you want to keep a material in your bag.

Open the depot or locker window containing chest 28750. Open only the carried bags you want processed and close unrelated ground or depot bags. Window names cannot prove ownership. Choose **Main → Stash → Stash All / Stop**. The default mode accepts eligible stacks and empty potion bottles. Potions, learned ammunition and weapons, quivers, containers, extra keep IDs and shared protections remain excluded. The client may reject items the server does not accept. A second click stops future transfers.

## Deposit rules

Choose **Preview deposits** to see recognized open depot windows and their item IDs. A box must expose its container item, contain depot in its English name and have a unique ID among eligible open boxes. The locker itself is excluded as a box. Duplicate destinations and full boxes are skipped. No fallback sends these items to the stash.

Choose **Deposit rules** and enter one line per item using item ID, quantity to retain across open eligible bags, then stash or a depot box ID. Example IDs are illustrative.

```text
5021,20,stash
9001,1,3200
```

The first rule keeps 20 visible units and attempts to stash the rest. The second keeps one and deposits excess into an open depot box with ID 3200. A numeric destination can move non-stackable items, too. Rules match every copy of an ID across rarities. Protect gear before testing. Never use these example IDs without checking your client.

**Deposit mode** toggles between All eligible and Listed IDs only. In All eligible, unlisted items still follow normal stash rules. Listed IDs only leaves them untouched. Clearing the rules in listed mode deposits nothing. Protection takes priority in both modes. The preview does not move anything. Starting a run rescans the open bags.

## Verification

**Deposit report** shows the current or most recent batch. Verified means the source lost and the box gained the exact quantity. Left bag means the stash transfer reduced the source as expected. The client does not expose a stash balance through this check. Unconfirmed means the expected change was not observed in time. Recheck before repeating a run.

Avoid moving or using supplies during deposits. An attack target, changed source window, changed destination or mismatched transfer can stop the batch. Previously sent requests cannot be undone. Sorting and stashing exclude each other and the Paladin manager waits during deposits. Test with inexpensive items first. Live Origins behavior is unverified.
