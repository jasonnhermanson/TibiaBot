-- Client bindings can return new Lua wrappers for the same native widgets.
-- Capture only the rows appended after each header, never compare wrapper keys.
setDefaultTab("Main")
local sections={}
UI.Button("Show all controls",function()
  for _,show in ipairs(sections) do show(true) end
end)
function HuntSection(title)
  local children={}
  local expanded=false
  local header
  local function show(open)
    expanded=open
    for _,w in ipairs(children) do
      if expanded then w:show() else w:hide() end
    end
    if header and header.setText then header:setText((expanded and "[-] " or "[+] ")..title) end
  end
  local caption="[+] "..title
  header=UI.Button(caption,function() show(not expanded) end)
  if not header or not header.getParent then return function()end end
  local parent=header:getParent()
  if not parent or not parent.getChildren then return function()end end
  if header.setHeight then header:setHeight(24) end
  local boundary=#parent:getChildren()
  return function()
    local rows=parent:getChildren()
    local marker=rows[boundary]
    if not marker or (marker.getText and marker:getText()~=caption) then return end
    for i=boundary+1,#rows do
      local w=rows[i]
      if w.hide and w.show and (not w.isExplicitlyVisible or w:isExplicitlyVisible()) then
        children[#children+1]=w
      end
    end
    sections[#sections+1]=show
    show(false)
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
