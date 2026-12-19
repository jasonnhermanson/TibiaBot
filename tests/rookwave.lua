local path="client/cavebot_1.4/"
local hp,mana,facing,walk,clear,alive,enabled=100,100,0,false,true,true,true
local pos={x=3,y=0,z=7}
local turns,casts,buttons,save={}, {}, {}
local function actor(id,isPlayer)
  return {getId=function()return id end,getHealthPercent=function()return alive and 100 or 0 end,
    getPosition=function()if id==1 then return {x=0,y=0,z=7} end return pos end,
    isPlayer=function()return isPlayer end,isMonster=function()return not isPlayer end,
    getDirection=function()return facing end,isWalking=function()return walk end,
    getMana=function()return mana end,getMaxMana=function()return 100 end}
end
local me,mob,other=actor(1,true),actor(2,false),actor(3,true)
local target,specs=mob,{me,mob}
g_game={getLocalPlayer=function()return me end,getAttackingCreature=function()return target end}
g_map={isSightClear=function()return clear end}
function turn(dir)turns[#turns+1]=dir end
function getSpectators()return specs end
function hppercent()return hp end
function setDefaultTab()end
function HuntSection()return function()end end
function macro()end
local function widget()return {setText=function(self,v)self.label=v end}end
UI={Label=widget,Button=function(k,f)buttons[k]=f return widget()end,
  MultilineEditorWindow=function(_,_,f)save=f end}
storage={combat15={slot=6}}
now=10000
local hold=0
Combat15={className=function()return "Rookstayer" end,parse=function()return {}end,reason=function()if hold>now then return "Healing" end end}
TargetBot={isOn=function()return enabled end,
 saySpell=function(s)casts[#casts+1]=s hold=now+650 return true end,
 sayAttackSpell=function(s)casts[#casts+1]=s return true end}
dofile(path.."classes/aim.lua")
dofile(path.."classes/rookstayer.lua")
local R,b=Rookstayer,storage.rook16.book
local function tick(t)now=now+t R.cast() end
buttons["Auto Fire Wave"]() assert(not b.waveOn)
buttons["Edit Fire Wave"]() save("test wave")
buttons["Auto Fire Wave"]()
buttons["Edit heal spell"]() save("test heal")
buttons["Auto heal"]()
buttons["Always heal"]()
assert(b.always and b.waveOn and b.healOn)
tick(0) tick(600)
assert(#casts==1 and casts[1]=="test heal" and #turns==0)
tick(200)
assert(turns[1]==1 and #casts==1)
facing=1 tick(200)
assert(casts[2]=="test wave")
tick(200) assert(casts[3]=="test heal")
hp=40 tick(1200) tick(800)
assert(#casts==4 and casts[4]=="test heal")
hp=100 buttons["Always heal"]()
tick(200) assert(casts[5]=="test wave")
tick(2000) assert(#casts==5)
tick(200) assert(casts[6]=="test wave")
pos.x,pos.y=0,-2 tick(2200) assert(turns[2]==0)
target=nil facing=0 tick(600) assert(#casts==6)
target=mob
pos.x,pos.y=-2,0 tick(600) assert(turns[3]==3)
pos.x,pos.y=0,1 tick(600) assert(turns[4]==2)
facing=2 tick(200) assert(casts[7]=="test wave")
pos.x=1 tick(2400)
pos.x=0 pos.y=4 tick(200)
pos.y=2 pos.z=8 tick(200)
pos.z=7 clear=false tick(200)
clear=true walk=true tick(200)
walk=false specs={me} tick(200)
specs={me,mob,other} tick(200)
specs={me,mob} enabled=false tick(200)
enabled=true alive=false tick(200)
alive=true mana=15 tick(200)
mana=100 HuntPaused=true tick(200)
assert(#casts==7)
hp=60 tick(200) assert(casts[8]=="test heal")
buttons["Edit Fire Wave"]() save("!invalid")
assert(b.wave=="test wave" and b.waveOn)
buttons["Edit Fire Wave"]() save("new wave")
assert(b.wave=="new wave" and not b.waveOn)
buttons["Heal interval 1100 ms"]() save("100") assert(b.healDelay==1100)
buttons["Heal interval 1100 ms"]() save("1300") assert(b.healDelay==1300)
buttons["Auto Fire Wave"]()
buttons["Edit basic attack"]() save("test strike")
buttons["Auto attack"]() assert(not b.waveOn and b.attackOn)
buttons["Auto Fire Wave"]() assert(b.waveOn and not b.attackOn)
local function threshold(v)
  buttons["Heal at 75% or less"]()
  save(v)
end
threshold("1") assert(b.hp==1)
threshold("100%") assert(b.hp==100)
threshold(" 87 % ") assert(b.hp==87)
for _,v in ipairs({"","0","101","-1","80.5","abc","20%%"}) do threshold(v) assert(b.hp==87) end
local before=#casts
hp=88 tick(4000) assert(#casts==before)
hp=87 tick(200) assert(#casts==before+1 and casts[#casts]=="test heal")
hp=88 tick(2000) assert(#casts==before+1)
HuntPaused=false
b.hp=95
hp=90 tick(3000) assert(casts[#casts]=="test heal")
tick(800) assert(casts[#casts]=="new wave")
b.hp=75 storage.rook16.resumeAt=85
hp=40 tick(3000) assert(R.hold())
hp=82 local n=#casts tick(1500) assert(#casts==n+1 and casts[#casts]=="test heal" and R.hold())
hp=85 tick(1500) assert(not R.hold() and casts[#casts]=="new wave")
print("PASS: repeated heals and waves, all four directions, turn confirmation, target loss, player and cooldown guards")
