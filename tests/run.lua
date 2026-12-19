local base="client/cavebot_1.4/"
local Feed=dofile("desktop/feed.lua")
local row={slot=1}
Feed.update(row,"TB1|1|1|89|67|1|0",0)
assert(row.state=="Waiting")
Feed.update(row,"TB1|1|2|88|67|1|0",1)
assert(row.state=="Live" and row.sample.hp==88)
Feed.update(row,"TB1|1|2|88|67|1|0",7)
assert(row.state=="Stale")
Feed.update(row,"TB1|2|2|88|67|1|0",8)
assert(row.state=="Invalid")
assert(not Feed.parse("TB1|1|2|188|67|1|0"))
local buttons,tick,edit={},nil,nil
function setDefaultTab()end
function macro(_,cb)tick=cb return {} end
storage={}
local function widget()
 return {setText=function() end,isOn=function() return false end}
end
UI={Label=widget,Button=function(k,cb) buttons[k]=cb end,Separator=function()end,
 TextEdit=function(_,f)edit=f end,Config=widget}
local c,t=false,false
CaveBot={isOn=function()return c end,setOn=function()c=true end,setOff=function()c=false end,resetWalking=function()end}
TargetBot={isOn=function()return t end,setOn=function()t=true end,setOff=function()t=false end,walkTo=function()end}
g_game={getLocalPlayer=function()return {}end,getAttackingCreature=function()end}
function hppercent()return 88 end
function manapercent()return 56 end
local wrote
g_resources={writeFileContents=function(path,data)wrote={path,data} return true end}
dofile(base.."control.lua")
buttons["Start both"]() tick() assert(c and t and not wrote)
buttons["Target only"]() assert(not c and t)
edit(nil,"3") buttons["Export on / off"]() tick()
assert(wrote[1]=="/tibiabot_3.status" and Feed.parse(wrote[2]).aim)
buttons["Pause hunt"]() tick() assert(not c and not t and HuntPaused)
g_resources=nil tick()
-- Exercise the real TargetBot polling loop with a crowded viewport.
local panel={listPanel={list={}},editor={debug=widget(),buttons={add={},edit={},remove={}}}}
for _,k in ipairs({"target","config","status","danger"}) do panel[k]={left=widget(),right=widget()} end
UI.createWidget=function()return panel end
Config={setup=function()return {}end}
local calls,attacks=0,0
TargetBot.Looting={setup=function()end,process=function()return false end,getStatus=function()return "" end}
TargetBot.Creature={caption=function(n)return n end,getConfigs=function(m)return m.valid and {1} or {} end,
 calculateParams=function(m)return {priority=3,creature=m,config={name="rat"},danger=1} end,
 attack=function(params)assert(params.creature.valid)attacks=attacks+1 end}
TargetBot.walk=function()end
function isInPz()return false end
now=1000
player={getPosition=function()return {x=1,y=1,z=7} end}
local all={}
for i=1,16 do all[i]={valid=i==16,isMonster=function()return true end,getHealthPercent=function()return 99 end,getPosition=function()return {x=6,y=1,z=7}end,getName=function()return "rat" end} end
g_map={getSpectatorsInRange=function(_,_,x,y)assert(x==6 and y==6)return all end}
function findPath()calls=calls+1 return {1,1,1,1,1} end
dofile(base.."targetbot/target.lua")
tick()
assert(calls==1 and attacks==1)
Collections18={skip=function(n)return n=="rat" end}
tick()
assert(calls==1 and attacks==1)
Collections18=nil
print("PASS: feed, controls, missing export API, crowded ranged targeting")
