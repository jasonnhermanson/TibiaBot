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
widgets[2].click()
assert(not a.hidden and widgets[2].text=='[-] Combat')
widgets[2].click()
assert(a.hidden and not b.hidden)
print("PASS: collapsible main menu")
