local buttons,ticks={},{}
local function widget(text)
  return {text=text,setText=function(self,s)self.text=s end}
end
UI={Label=widget,Separator=function()end,Button=function(k,f)buttons[k]=f return widget(k)end,
  MultilineEditorWindow=function(_,_,f)f(input)end}
function macro(_,name,f) if f then ticks[name]=f end return {isOn=function()return false end} end
now=0
storage={rpSets={["1"]={weapon=10,ammo=11},["2"]={weapon=20,ammo=21}}}
local hp,role,d,name=100,true,1,"Lloyd"
Combat15={paladin=function()return role end,hpFloor=function()return 80 end}
function hppercent()return hp end
function pos()return {x=0,y=0,z=7}end
player={isWalking=function()return false end,getPosition=pos}
local m={getPosition=function()return {x=d,y=0,z=7}end,getName=function()return name end,
 getId=function()return 1 end,isMonster=function()return true end,getHealthPercent=function()return 100 end}
function getSpectators()return {m} end
function getLeft()return {getId=function()return 10 end}end
function getRight()end
function getBack()end
g_game={getAttackingCreature=function()return m end,getContainers=function()return {}end}
local dest,blocked
TargetBot={walkTo=function(p)dest=p end}
g_map={getTile=function()return {isWalkable=function()return not blocked end}end}
function getPath()return {1}end
dofile("client/cavebot_1.4/classes/paladin.lua")
local function run(n)
 for i=1,n do now=now+250 ticks["Gear + Ammo"]() end
end
input="300,100" buttons["Ammo goals"]()
input="0,501" buttons["Ammo goals"]()
assert(storage.paladin165.arrows==300 and storage.paladin165.bolts==100)
input=" lLoYd \nSoul Scourge" buttons["Edit boss names"]()
buttons["Boss swap OFF"]()
run(4) assert(storage.rpMode==1)
name="Lloyd Replica" run(8) assert(storage.rpMode==1)
name="Lloyd" run(5) assert(storage.rpMode==2)
name="rat" run(16) assert(storage.rpMode==2)
run(1) assert(storage.rpMode==1)
buttons["Hunt / Boss"]() assert(not storage.paladin165.auto)
assert(not Paladin.position(m,false))
local cycle=buttons["Range: profile"]
cycle() assert(Paladin.position(m,false) and not dest)
cycle() assert(Paladin.position(m,true) and not dest)
hp=50 assert(Paladin.position(m,false) and not dest)
hp=100 assert(Paladin.position(m,false) and dest.x==-1)
dest=nil d=5 now=now+500 blocked=true
assert(Paladin.position(m,false) and not dest)
blocked=false now=now+500 assert(Paladin.position(m,false) and dest.x==1)
dest=nil now=now+500 d=3 assert(Paladin.position(m,false) and not dest)
role=false assert(not Paladin.position(m,false))
print("PASS: Paladin range, goals and boss switching")
