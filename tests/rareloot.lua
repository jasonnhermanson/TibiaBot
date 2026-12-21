local message,cycle,move,look,closed
function onContainerOpen() end
function onCreatureDisappear() end
function onTextMessage(cb)message=cb end
local function widget()
 return {setText=function(s,v)s.text=v end,getText=function(s)return s.text end,
 setOn=function(s,v)s.on=v end,isOn=function(s)return s.on end,
 setItems=function(s,v)s.items=v end,getItems=function(s)return s.items end,
 setEnabled=function(s,v)s.enabled=v end}
end
local panel={items=widget(),containers=widget(),everyItem=widget(),minCapacityPanel={value=widget()},maxDangerPanel={value=widget()}}
UI={Label=widget,Button=function(t,f)cycle=f return widget()end,createWidget=function()return panel end,Container=function()end}
storage={} TargetBot={} now=10000
local function item(id,tier,stack)
 return {getId=function()return id end,getRarity=function()return tier end,isStackable=function()return stack end,
 getName=function()return 'scarf' end,getCount=function()return 1 end,isContainer=function()return false end}
end
local src={getContainerItem=function()return item(4)end,getItems=function(s)return s.items end}
local bag={getContainerItem=function()return item(1)end,getItemsCount=function()return 0 end,getCapacity=function()return 10 end,
getSlotPosition=function()return 'dest' end,getItems=function()return {} end}
player={getFreeCapacity=function()return 150 end}
g_game={getContainers=function()return {src,bag}end,look=function(i)look=i end,
move=function(i,pos,n)assert(pos=='dest' and n==1) move=i end,close=function()closed=true end}
dofile('client/cavebot_1.4/targetbot/looting.lua')
assert(TargetBot.Looting.visibleTier(item(5,'[Epic]'))==3)
assert(TargetBot.Looting.visibleTier(item(5,'Uncommon'))==1)
assert(TargetBot.Looting.visibleTier(item(5,999))==nil)
local L=TargetBot.Looting
L.setup()
local function setup(list)
 L.update({items=list or {},containers={{id=1}},everyItem=true})
end
local function start(i)
 now=now+2000
 src.items={i} src.lootContainer=true L.list={{}}
 move,look,closed=nil,nil,nil
end
local function run(i,expected)
 start(i)
 assert(L.process(0,0))
 assert((move==i)==expected and (expected or closed))
end
setup()
for _,v in ipairs({'Rare','[epic]','rarity: legendary','Mythic','mythical','divine'}) do run(item(2,v),true) end
for _,v in ipairs({'normal','common','uncommon'}) do run(item(2,v),false) end
run(item(2,'rare',true),false)
setup({{id=3}})
run(item(3,nil,true),true)
local i=item(7)
start(i)
assert(not L.process(0,11) and not look)
assert(L.process(0,0) and look==i and not move)
message(1,"You see a rare sword.")
now=now+100 L.process(0,0) assert(not move and not closed)
message(1,"15:03 You see a legendary scarf (Arm:1).")
now=now+100 L.process(0,0) assert(move==i)
start(item(8)) L.process(0,0) now=now+1200 L.process(0,0) assert(closed and not move)
cycle() run(item(3,'normal'),false) run(item(3,'epic'),true)
cycle() run(item(3,'epic'),false) run(item(3,'rare'),true)
cycle() run(item(3,'common'),true)
cycle() run(item(3,nil,true),true)
cycle() assert(panel.everyItem.enabled) run(item(2,nil),true)
cycle() assert(storage.rareLootMode==6 and not panel.everyItem.enabled)
start(item(2,'rare')) player.getFreeCapacity=function()return 50 end
assert(not L.process(0,0) and not move)
print('PASS: six modes, tiers, list, Look, timeout, danger, capacity')
