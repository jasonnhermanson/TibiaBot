local widgets={}
local parent={getChildren=function()return widgets end}
local function widget(text,cb)
 local w={text=text,click=cb,getParent=function()return parent end,
 setText=function(self,v)self.text=v end,hide=function(self)self.hidden=true end,show=function(self)self.hidden=false end}
 widgets[#widgets+1]=w
 return w
end
UI={Button=widget}
function setDefaultTab()end
function importStyle()end
local load=dofile
function dofile() CaveBot.Recorder={panel=function()end} end
load('client/cavebot_1.4/cavebot.lua')
local original=widget('Main')
local finish=HuntSection("Combat")
local a=widget("Edit")
finish()
local b=widget("Next")
assert(a.hidden and not b.hidden and not original.hidden)
widgets[3].click()
assert(not a.hidden and widgets[3].text=='[-] Combat')
widgets[3].click()
assert(a.hidden and not b.hidden)
print("PASS: collapsible main menu")

-- Simulate fresh native widget wrappers on every enumeration.
parent.getChildren=function()
  local result={}
  for i,entry in ipairs(widgets) do
    local w=entry
    result[i]={getText=function()return w.text end,
      hide=function()w:hide()end,show=function()w:show()end}
  end
  return result
end
local close=HuntSection("Knight")
local knight=widgets[#widgets]
local toggle=widget("Knight on/off")
close()
local done=HuntSection("Tools")
local tools=widgets[#widgets]
local zoom=widget("Zoom")
done()
assert(not widgets[1].hidden and not original.hidden and not knight.hidden and not tools.hidden)
assert(toggle.hidden and zoom.hidden)
knight.click()
assert(not toggle.hidden and zoom.hidden and not b.hidden)
widgets[1].click()
assert(not zoom.hidden and not toggle.hidden and not a.hidden)
print("PASS: Main headers survive recreated widget wrappers and Show all controls")
widgets[1].click()
HuntClassView("Knight")
assert(not knight.hidden and not tools.hidden and widgets[3].hidden and a.hidden)
local finishRp=HuntSection("Paladin")
local rp=widgets[#widgets]
local rpButton=widget("Gear")
finishRp()
assert(rp.hidden and rpButton.hidden)
knight.click()
assert(not toggle.hidden)
HuntClassView("Paladin")
assert(knight.hidden and toggle.hidden and not rp.hidden and not widgets[3].hidden)
widgets[1].click()
assert(not knight.hidden and not toggle.hidden and not rpButton.hidden)
print("PASS: compact class views, late sections, class changes and show all")
