local base="client/cavebot_1.4/"
local buttons,labels={},{}
local tick,edit,report
local c,t=false,false
local count,cap,held,monster,page=101,500,3,false,0
now=0
storage={rpSets={["1"]={weapon=3,ammo=100},["2"]={weapon=4,ammo=101}}}
function setDefaultTab()end
function macro(_,cb)tick=cb end
UI={Label=function(text)
 local l={text=text,setText=function(self,v)self.text=v end}
 labels[text]=l
 return l end,
 Button=function(name,f)buttons[name]=f end,
 Separator=function()end,TextEdit=function()end,
 MultilineEditorWindow=function(s,_,cb)report=s edit=cb end}
CaveBot={isOn=function()return c end,setOn=function()c=true end,setOff=function()c=false end,resetWalking=function()end}
TargetBot={isOn=function()return t end,setOn=function()t=true end,setOff=function()t=false end,walkTo=function()end}
local function item(id,n)return {getId=function()return id end,getCount=function()return n end}end
local function bag(name,items)return {getName=function()return name end,getItems=items,getFirstIndex=function()return page end}end
local pack=bag("Backpack",function()return count>0 and {item(100,count)} or {} end)
local q=bag("Quiver",function()return {item(101,200)}end)
local windows={pack,q}
local me={getFreeCapacity=function()return cap end}
g_game={getLocalPlayer=function()return me end,getContainers=function()return windows end,getAttackingCreature=function()end}
function getSpectators()return monster and {{isMonster=function()return true end,getHealthPercent=function()return 100 end}} or {} end
function getLeft()return item(held)end
InventorySlotFirst,InventorySlotLast=1,10
function getInventoryItem()end
dofile(base.."control.lua")
dofile(base.."inventory.lua")
dofile(base.."supplies.lua")
local function run(n)for i=1,n do now=now+1000 tick()end end
local function limits(s)buttons["Edit limits"]() edit(s)end
local toggle=buttons["Auto pause on/off"]
local status=labels["Supplies off"]
local mode=labels["Alerts only"]
buttons["Start both"]()
run(1) assert(status.text=="Supplies off")
buttons["From watch list"]() assert(storage.supplies171.text:find("100,100,25,Diamond"))
limits("ammo,100,25,Ammo\ncap,75,20")
local saved=storage.supplies171.text
for _,bad in ipairs({"bad","0,2,1","100,20,20","100,5,6","ammo,3,1\nAMMO,5,3","123,4,1x","cap,3,-1"})do
 limits(bad) assert(storage.supplies171.text==saved,bad)
end
run(1) assert(status.text=="Supplies OK")
count=100 run(1) assert(status.text=="LOW Ammo 100")
count=25 run(4) assert(c and t and status.text=="CRIT Ammo 25")
toggle() run(2) buttons["Supply report"]() assert(c and report:find("CRIT"))
held=4 run(1) assert(status.text=="Supplies OK")
held=3 run(2) assert(c)
windows={pack} run(5) assert(c and mode.text=="Alerts only")
toggle() assert(mode.text=="Alerts only")
windows={pack,q} toggle() run(2) page=1 run(3) assert(c and mode.text=="Alerts only")
toggle() run(2) windows={q} run(1) assert(mode.text=="Alerts only" and c)
windows={pack,q} toggle() run(2) count=101 run(1)
count=0 monster=true run(4) assert(c and mode.text=="Waiting for clear")
monster=false run(1) assert(not c and not t and HuntPaused and mode.text=="Alerts only")
count=200 run(3) assert(not c and not t)
buttons["Target only"]() limits("cap,50,10") cap=0 toggle() run(2)
cap=nil run(1) assert(t and mode.text=="Alerts only")
cap=0 toggle() run(3) assert(not t)
buttons["Start both"]() limits("100,50,10") count=1 toggle() run(2)
me=nil run(2) assert(c and mode.text=="Alerts only")
limits("") run(1) assert(status.text=="Supplies off")
print("PASS: supply boundaries, validation, weapon switch, closure, combat delay, pause and recovery")
