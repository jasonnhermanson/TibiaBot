# Knight • 1.6.6 preview

For a 1.6.5 Knight update, close the client and merge the contents of TB03_Knight into the matching profile under the bot directory. Keep the classes and targetbot subfolders intact. The update contains no storage, routes or targeting lists. Use the complete bundle for a new installation.

1. Choose **Main → Classes → Knight** and expand **Main → Knight**. Check healing on the HP tab and set your attack HP floor and mana reserve under Combat.
2. Review **Knight rotation**. The initial attack order is exori gran and exori for two or more adjacent monsters, then exori ico for a single strike. The list restarts at the highest available priority each time. An empty list disables Knight attacks while keeping basic weapon attacks and any enabled support spells.
3. Select a Target profile and turn on **Knight on/off**. Test with **Target only**. The Knight switch resets on reload. When off, the existing targeting profile controls combat. When on, Knight replaces its movement and spell rules. Actions and Custom rotation take priority over all Knight spells, including support.
4. Leave **Knight chase** off to select only adjacent monsters. Turning it on allows paths up to four steps within the profile distance limit. Chase stops below the attack HP floor and while looting. This setting only controls combat movement. CaveBot can still follow a route.
5. **Edit Taunt** uses spell words, mana, cooldown in milliseconds and minimum adjacent monsters. The editable starting value is `exeta res|40|6000|3`. **Edit Defense** uses the same first three fields and an HP percentage as the last field. Enter a server-supported defensive spell before enabling it. Both switches start off and editing turns the corresponding switch off. Choose **Toggle Taunt** or **Toggle Defense** to enable each one separately.

## Rotation format

Each line uses `words|mana|cooldown ms|range|minimum monsters|monster name`. Use 0 for a single-target attack and * for any monster. Exact names take precedence. The range field also determines the radius for counting monsters. The Knight module requires a living adjacent target for every cast.

```
exori gran|360|6100|1|2|*
exori|125|4100|1|2|*
exori ico|30|6100|1|0|*
```

Defense has priority over taunt, then attacks. Healing delays, spike guard, mana reserve and shared cooldowns apply to all three. Defense may fire below the attack floor. A visible player on the same floor suppresses taunting and area attacks marked with a positive monster count, including when in a party. The count includes living monsters outside the targeting list.

The spell values are editable starting assumptions. Check words, costs, cooldowns and spell effects on your server. The bot tracks attempted casts and cannot confirm the server accepted them. Simulated tests do not verify live gameplay.
