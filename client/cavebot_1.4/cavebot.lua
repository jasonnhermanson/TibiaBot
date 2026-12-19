-- Attach to the existing Main scroll panel, including buttons made by macro().
-- Keep ordinary controls visible if a client does not expose widget parents.
function HuntSection(title)
  local children={}
  local expanded=false
  local header
  local function toggle()
    expanded=not expanded
    for _,w in ipairs(children) do
      if expanded then w:show() else w:hide() end
    end
    if header and header.setText then header:setText((expanded and "[-] " or "[+] ")..title) end
  end
  header=UI.Button("[+] "..title,toggle)
  if not header or not header.getParent then return function()end end
  local parent=header:getParent()
  if not parent or not parent.getChildren then return function()end end
  if header.setHeight then header:setHeight(24) end
  local prev={}
  for _,w in ipairs(parent:getChildren()) do prev[w]=true end
  return function()
    for _,w in ipairs(parent:getChildren()) do
      if not prev[w] and w.hide and w.show and (not w.isExplicitlyVisible or w:isExplicitlyVisible()) then
        children[#children+1]=w
        w:hide()
      end
    end
  end
end

-- Cavebot by otclient@otclient.ovh
-- visit http://bot.otclient.ovh/

local cavebotTab = "Cave"
local targetingTab = "Target"

setDefaultTab(cavebotTab)
CaveBot = {} -- global namespace
CaveBot.Extensions = {}
importStyle("/cavebot/cavebot.otui")
importStyle("/cavebot/config.otui")
importStyle("/cavebot/editor.otui")
importStyle("/cavebot/supply.otui")
dofile("/cavebot/actions.lua")
dofile("/cavebot/config.lua")
dofile("/cavebot/editor.lua")
dofile("/cavebot/example_functions.lua")
dofile("/cavebot/recorder.lua")
dofile("/cavebot/walking.lua")
-- in this section you can add extensions, check extension_template.lua
--dofile("/cavebot/extension_template.lua")
dofile("/cavebot/depositer.lua")
dofile("/cavebot/supply.lua")
-- main cavebot file, must be last
dofile("/cavebot/cavebot.lua")
CaveBot.Recorder.panel()

setDefaultTab(targetingTab)
TargetBot = {} -- global namespace
importStyle("/targetbot/looting.otui")
importStyle("/targetbot/target.otui")
importStyle("/targetbot/creature_editor.otui")
dofile("/targetbot/creature.lua")
dofile("/targetbot/creature_attack.lua")
dofile("/targetbot/creature_editor.lua")
dofile("/targetbot/creature_priority.lua")
dofile("/targetbot/looting.lua")
dofile("/targetbot/walking.lua")
-- main targetbot file, must be last
dofile("/targetbot/target.lua")
dofile("/classes/rookstayer.lua")

dofile("/classes/actions.lua")
dofile("/classes/knight.lua")
