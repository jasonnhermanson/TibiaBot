local base="client/cavebot_1.4/"
local hp,tick,current,blocked,looting,pz=100
local buttons,steps={},{}
local function actor(id,x,z)
  return {id=id,pos={x=x,y=0,z=z or 7},getPosition=function(self)return self.pos end,
    isWalking=function()return false end,getHealthPercent=function(self)return self.hp or 100 end,
    isMonster=function(self)return not self.person end,getId=function()return id end,getName=function()return "rat" end}
end
player=actor(1,0)
local rat=actor(2,8)
local other=actor(3,1)
other.person=true
local dead=actor(4,1)
dead.hp=0
function getSpectators()return {other,dead,actor(5,1,8),rat} end
function findPath(p,q,max,options)
  assert(options.ignoreLastCreature and not options.ignoreNonPathable and q==rat.pos)
  if blocked then return end
  local path={}
  for i=1,math.abs(q.x-p.x) do path[i]=q.x>p.x and 1 or 3 end
  assert(#path<=max)
  return path
end
function walk(dir)steps[#steps+1]=dir end
function hppercent()return hp end
function isInPz()return pz end
function setDefaultTab()end
function HuntSection()return function()end end
function macro(ms,f)if ms==100 then tick=f end end
local function widget()return {setText=function()end,isOn=function()return false end}end
local panel={listPanel={list={getChildren=function()return {}end}},editor={debug=widget(),buttons={add={},edit={},remove={}}}}
for _,k in ipairs({"target","config","status","danger"})do panel[k]={left=widget(),right=widget()}end
UI={Button=function(k,f)buttons[k]=f end,Label=widget,Config=widget,createWidget=function()return panel end}
Config={setup=function()return {}end}
now=5000
g_game={getLocalPlayer=function()return player end,getAttackingCreature=function()return current end,
  attack=function(c)assert(c==rat) current=c end}
storage={combat15={slot=6},rook16={chase=false,rest=true,restAt=50,resumeAt=85,
  book={waveOn=true,wave="test wave",waveRange=3,hp=75,healDelay=1100,attackDelay=2100}}}
TargetBot={Looting={setup=function()end,process=function()return looting end,getStatus=function()return ""end}}
for _,path in ipairs({"classes/aim","classes/rookstayer","targetbot/creature","targetbot/creature_priority",
  "targetbot/creature_attack","targetbot/walking","targetbot/target"}) do dofile(base..path..".lua") end
tick()
assert(not current and #steps==0 and not Rookstayer.chasing())
assert(TargetBot.waitReason=="Chase OFF | Target beyond melee")
buttons["Move to aim OFF"]()
assert(not WaveAim.track(rat,false))
buttons["Rook chase OFF"]()
buttons["Move to aim OFF"]()
tick()
assert(current==rat and steps[1]==1)
rat.pos.x=3 tick() assert(steps[2]==1 and not WaveAim.keep(rat))
rat.pos.x=-3 tick() assert(steps[3]==3)
hp=50 tick() hp=84 tick() assert(#steps==3)
hp=85 tick() assert(#steps==4)
rat.pos.x=1 tick() assert(#steps==4 and WaveAim.keep(rat))
rat.pos.x=3 looting=true tick() looting=false
blocked=true tick() assert(TargetBot.waitReason=="No path within target range") blocked=false
pz=true tick() pz=false
Collections18={skip=function()return true end} tick() Collections18=nil
assert(#steps==4)
buttons["Targets: Battle list"]() tick() assert(#steps==4)
TargetBot.Creature.getConfigs=function()return {{strictRange=true,maxDistance=1,priority=1,danger=1,name="rat"}}end
tick() assert(#steps==4)
buttons["Chase OFF"]() tick() assert(#steps==4)
buttons["Targets: Battle list"]() tick() assert(#steps==4)
buttons["Chase OFF"]() tick() assert(#steps==5)
rat.pos.x=1 tick() assert(not WaveAim.keep(rat))
buttons["Move to aim OFF"]() tick() assert(WaveAim.keep(rat))
buttons["Rook chase OFF"]() assert(not WaveAim.keep(rat))
rat.pos.x=6 tick() assert(#steps==5)
print("PASS: visible Rook targets, wave movement handoff, rest, resume, profile, loot and blocked paths")
getPath=function() return {1} end
TargetBot.walkTo(rat.pos,20,{precision=1})
TargetBot.walk()
assert(#steps==5)
buttons["Rook chase OFF"]()
TargetBot.walkTo(rat.pos,20,{precision=1})
TargetBot.walk()
assert(#steps==6)
buttons["Rook chase OFF"]()
buttons["Rook chase OFF"]()
TargetBot.walk()
assert(#steps==6)
print("PASS: chase off blocks loot walking and clears pending steps")
