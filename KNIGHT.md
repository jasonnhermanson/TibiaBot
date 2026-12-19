# Knight interface • 1.7.4 preview

## Install

Close Origins. To keep your 1.7.3 settings, back up the existing profile and merge the contents of the matching class folder from the update into it, including the two files under classes. Use the cavebot_1.4 patch folder for the stock profile. Leave storage, routes, target profiles and other class files intact. Rename the profile folder to 1.7.4_Knight_03 if desired and reselect it. For a clean install, extract the individual Knight ZIP into bot/1.7.4_Knight_03. Check that main.lua is directly inside that folder.

## First hunt

1. Choose Knight under **Main → Classes** if the class label shows another vocation. Open **[+] Knight**. Compact view keeps the active class visible. **Show all controls** reveals advanced controls. **Compact view** closes the sections again.
2. Open **Knight guide** for help. Hover over buttons for tips when supported. Green ON and red OFF show switch settings. The master starts off on every reload. Settings for chase, heals, defense and taunt only take effect when the master is on.
3. Check your HP tab and Target profile. Start with **Auto** and **Chase OFF**. Turn **Knight ON**, then choose **Target only** to test on a weak monster. Enabling Knight ends Actions and Custom rotation. Switch Knight off before using either advanced controller. Their saved lists remain available.
4. The first two lines show current activity and adjacent monsters. Displayed spells are attempts, not confirmation. A visible player blocks taunt and area attacks marked with a positive minimum.

## Controls

| Control | Behavior |
|---|---|
| Mode | Auto follows attack priority. Single accepts zero-minimum rows. Area accepts positive-minimum rows and waits if none qualify. Weapon skips attack spells. Support settings stay independent. |
| Chase and Range | Off selects adjacent targets. On allows 2 to 6 pursuit steps, starting at 4. Target profile limits still apply. Low HP and looting suspend pursuit. CaveBot routes are separate. |
| HP and MP | Edit the HP floor for attacking and percentage of mana to reserve. Existing values are kept. New defaults are 80 and 30. |
| Spike guard | A 12 percentage point HP drop within one second holds offense, taunt and defense for 2.5 seconds. Healing remains available. |
| Knight rotation | Enter one attack per line. Exact monster names take precedence over wildcard rules. |
| Edit heals | Enter up to 12 lines of words, mana, cooldown in milliseconds and maximum HP percent, separated by vertical bars. Put urgent spells first. Saving turns Knight heals off. |
| Edit Taunt | The starting example is `exeta res|40|6000|3`. The last value is the minimum adjacent monster count. |
| Edit Defense | Use the heal format for one defensive spell. The last value is the HP threshold. Defense can run below the attack floor. |

## Healing and attack priority

Leave **Knight heals OFF** to keep your HP spell setup. When both Knight and Knight heals are on, Knight replaces only the two HP spell rows. Potions stay independent. The first affordable eligible heal takes priority and can cast during a hunt pause without a target. It can use reserved mana. Turn the master or Knight heals off to return control to HP. Check that the desired HP rows are enabled.

For healing and defense, use `words|mana|cooldown ms|HP percent`. Enter your server's spell words. No Knight heal or defense is preselected. Verify costs and delays on your server.

After healing, the order is defense, taunt and attacks. These require an adjacent living target. Attack format is `words|mana|cooldown ms|range|minimum monsters|monster or *`. The initial list is shown below.

```text
exori gran|360|6100|1|2|*
exori|125|4100|1|2|*
exori ico|30|6100|1|0|*
```

Only simulated behavior has been verified for this version.
