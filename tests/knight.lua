local root="client/cavebot_1.4/"
storage={combat15={slot=2,guard=true,rules={}}}
now=10000
local buttons,output={},{}
local hp,mana,custom,online=100,1000,false,true
local tick,input
function setDefaultTab()end
function HuntSection()return function()end end
function macro(ms,name,f)
  if ms==200 and not f then tick=name end
  return {isOn=function()return custom end}
end
UI={Label=function()return {setText=function()end}end,Button=function(s,f)buttons[s]=f end,
  MultilineEditorWindow=function(_,_,f)f(input)end}
function hppercent()return hp end
function say(word)output[#output+1]=word end
local function entity(id,x,z,isPlayer)
  return {getId=function()return id end,getPosition=function()return {x=x,y=0,z=z} end,
    getHealthPercent=function()return 100 end,getName=function()return "rat" end,
    isPlayer=function()return isPlayer end,isMonster=function()return not isPlayer end}
end
player=entity(1,0,7,true)
player.isWalking=function()return false end
player.getMana=function()return mana end
player.getMaxMana=function()return 1000 end
local a,b,c=entity(2,1,7),entity(3,-1,7),entity(4,1,7)
local far=entity(5,3,7)
local selected=a
local group={player,a,a,entity(6,1,8)}
function getSpectators()return group end
g_game={getLocalPlayer=function()return player end,getAttackingCreature=function()return selected end}
local walked=false
TargetBot={Creature={},isOn=function()return online end,walkTo=function(q,limit,opt)
  assert(limit==4 and opt.precision==1) walked=true end}
dofile(root.."combat.lua")
dofile(root.."classes/knight.lua")
dofile(root.."targetbot/creature_attack.lua")
dofile(root.."targetbot/creature_priority.lua")
local function step(expected,delta)
  now=now+(delta or 2200)
  local n=#output
  tick()
  assert(#output==n+(expected and 1 or 0) and output[n+1]==expected,
    "expected "..tostring(expected)..", got "..tostring(output[n+1]))
end
step()
buttons["Knight on/off"]()
assert(Knight.active() and Knight.range()==1)
step("exori ico")
step(nil,100)
group={player,a,b,c}
step("exori gran")
step("exori")
buttons["Toggle Taunt"]()
step("exeta res")
step("exori gran")
group[5]=entity(7,2,7,true)
step("exori ico",4000)
step(nil,2500)
group[5]=nil
input="wrong" buttons["Edit Defense"]()
assert(storage.knight166.guard=="")
input="test guard|50|10000|60" buttons["Edit Defense"]()
buttons["Toggle Defense"]()
hp=55
Combat15.heal()
step(nil,100)
step("test guard")
step()
hp=100 mana=300 step()
mana=1000 custom=true step()
custom=false online=false step()
online=true HuntPaused=true step()
HuntPaused=false selected=far step()
local cfg={priority=2,maxDistance=6}
local function rating()return TargetBot.Creature.calculatePriority(far,cfg,{1,1,1})end
assert(rating()==0)
buttons["Knight chase"]()
assert(rating()>0)
local function attack(loot)TargetBot.Creature.attack({creature=far,config=cfg},1,loot)end
attack(true) assert(not walked)
attack(false) assert(walked)
hp=50 assert(rating()==0)
hp=100 selected=a
input="new strike|25|3000|1|0|rat" buttons["Knight rotation"]()
input="oops" buttons["Knight rotation"]()
buttons["Toggle Taunt"]()
step("new strike")
buttons["Paladin"]()
step()
assert(not Knight.active())
print("PASS: Knight targeting, chase, support, priority, cooldowns, class switch and guards")
