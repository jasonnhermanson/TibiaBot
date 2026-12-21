-- Client bindings can return new Lua wrappers for the same native widgets.
-- Capture only the rows appended after each header, never compare wrapper keys.
setDefaultTab("Main")
local sections,all,selected={},false,nil
local view,compact
local registered={}
function DashboardRows191(title,rows) registered[title]=rows end
function DashboardSections191() return registered,selected end
function DashboardIsCompact191() return compact end
function DashboardCompact191(on)
  compact=on
  all=false
  if view and view.setText then view:setText(on and "Restore sidebar" or "Show all controls") end
  for _,update in ipairs(sections) do update(true) end
end
local function visible(title)
  if all or not selected then return true end
  if title=="Knight" or title=="Paladin" or title=="Rookstayer" then return title==selected end
  return selected~="Knight" or (title~="Combat" and title~="Actions")
end
function HuntClassView(name)
  selected=name
  for _,update in ipairs(sections) do update(false) end
end
view=UI.Button("Show all controls",function()
  if compact then return DashboardCompact191(false) end
  all=not all
  if view and view.setText then view:setText(all and "Compact view" or "Show all controls") end
  for _,update in ipairs(sections) do update(true) end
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
    DashboardRows191(title,children)
    local function update(reset)
      if compact or not visible(title) then
        show(false)
        header:hide()
      else
        header:show()
        if reset then show(all) end
      end
    end
    sections[#sections+1]=update
    update(true)
  end
end

-- Cavebot by otclient@otclient.ovh
-- visit http://bot.otclient.ovh/

local cavebotTab = "Cave"
local targetingTab = "Target"

CaveBot = {} -- global namespace
CaveBot.Extensions = {}
-- Load independently so an optional display failure cannot disable the hunt engines.
if UI.Label and macro then
  local ok=pcall(dofile,"/dashboard/window.lua")
  if not ok then UI.Label("Use sidebar (UI)") end
end
setDefaultTab(cavebotTab)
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
-- A restored configuration must not resume a hunt during test startup.
if CaveBot.isOn and CaveBot.isOn() then CaveBot.setOff() end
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
-- A restored configuration must not resume a hunt during test startup.
if TargetBot.isOn and TargetBot.isOn() then TargetBot.setOff() end
dofile("/classes/aim.lua")
dofile("/classes/rookstayer.lua")

dofile("/classes/actions.lua")
dofile("/classes/knight.lua")
