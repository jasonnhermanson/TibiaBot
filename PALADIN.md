# Paladin • 1.6.5 preview

For an existing 1.6.4 installation, close the client and merge the three files inside TB01_Paladin into the corresponding bot folder. Keep the classes and targetbot subfolders. Leave storage and route files in place. Use a separate folder per client.

In Main → Classes select Paladin, then expand Main → Paladin. Previous learned gear and damage samples stay in storage.

1. Disable Gear + Ammo while teaching. Equip the bow with only Diamond Arrows in the open quiver and click Learn bow + arrows. Repeat with the crossbow, Spectral Bolts and Learn xbow + Spectral. Skip teaching for saved sets.
2. Keep the quiver and equipment bag open. Ammo goals accepts two counts from 1 to 500, arrows first. The default is 500,500. Lowering a goal stops refills above it and leaves excess rounds in place.
3. Enable Gear + Ammo. Hunt / Boss switches manually. For automatic swaps, use Edit boss names, enter one exact name per line, save, then click Boss swap OFF to enable. Matching ignores case. After one second targeting listed monsters the manager requests the crossbow. Four seconds targeting unlisted monsters requests the bow. Idle time leaves the current set selected. Saving names, learning gear or switching manually turns automatic selection off. This list does not add creatures to TargetBot.
4. Range starts on profile, preserving existing TargetBot movement. Click to cycle through hold, 2-3 tiles, 3-4 tiles and profile. Hold suppresses TargetBot combat movement only. Spacing tries one walkable step every 450 ms without increasing the count of adjacent monsters. It skips stepping while looting, paused, walking or below the attack HP limit. It cannot identify every field, transition or area attack. Test in a clear area first. Overrides may set the client to stand mode.
5. Enable Auto Damage and Smart Damage for adaptive attacks. AoE Only takes precedence and waits if a player is nearby. For a custom rotation use Main → Actions instead. Hit windows can include weapon damage and do not establish actual resistances.

The module needs a compatible Lua bot loader. Local simulations cover decisions. Verify swaps, movement and spell timing in the live client.
