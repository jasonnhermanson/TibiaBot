local root="client/cavebot_1.4/"
storage={combat15={slot=2,guard=true,rules={}}}
now=10000
local buttons,output={},{}
local hp,mana,custom,online=100,1000,false,true
local tick,input
local widgets={}
function setDefaultTab()end
function HuntSection()return function()end end
function macro(ms,name,f)
  if ms==200 and not f then tick=name end
  return {isOn=function()return custom end,setOff=function()custom=false end}
end
UI={Label=function()return {setText=function()end}end,Button=function(s,f)
    buttons[s]=f
    local w={setText=function(self,v)self.text=v end,setColor=function(self,c)self.color=c end,
      setTooltip=function(self,t)self.tip=t end}
    widgets[s]=w
    return w
  end,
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
buttons.Knight()
custom=true
buttons["Knight on/off"]()
assert(not custom and Knight.active() and widgets["Knight on/off"].text=="Knight ON")
assert(widgets["Knight on/off"].color=="#77ff99" and widgets["Combat mode"].tip)
buttons["Chase range"]() assert(Knight.range()==5)
buttons["Spike guard"]() assert(not Combat15.guardOn())
input="61,22" buttons["Attack HP / MP"]()
assert(Combat15.hpFloor()==61 and Combat15.mpReserve()==.22)
input="area strike|10|2100|1|2|*\nsingle strike|5|2100|1|0|*"
buttons["Knight rotation"]()
buttons["Combat mode"]() step("single strike")
buttons["Combat mode"]() step("area strike")
buttons["Combat mode"]() step()
buttons["Combat mode"]() step("area strike")
local hpMacros={}
function macro(ms,f)
  if ms==20 and type(f)=="function" then hpMacros[#hpMacros+1]=f end
  return {setOn=function()end}
end
local noop=function()end
UI.DualScrollPanel=noop UI.DualScrollItemPanel=noop UI.TwoItemsAndSlotPanel=noop
UI.Container=function()return {setHeight=noop,setItems=noop}end
UI.TextEdit=noop UI.Separator=noop
g_game.getClientVersion=function()return 1200 end
player.getHealthPercent=hppercent
local potions=0
TargetBot.useItem=function()potions=potions+1 end
TargetBot.saySpell=function(word)say(word) Combat15.heal() return true end
dofile(root.."hp.lua")
input="strong heal|100|4000|50\nsmall heal|5|1100|85"
buttons["Edit heals"]()
buttons["Toggle heals"]()
assert(Knight.healing())
local saved=storage.knight166.heals
input="bad" buttons["Edit heals"]()
assert(Knight.healing() and storage.knight166.heals==saved)
hp=40 HuntPaused=true
step("strong heal")
local n=#output
hpMacros[2]() hpMacros[4]()
assert(#output==n and potions==1)
step(nil,500) step("small heal",600)
buttons["Knight on/off"]()
assert(not Knight.healing() and widgets["Knight on/off"].color=="#ff8585")
hpMacros[2]() assert(output[#output]=="exura vita")
print("PASS: mode cycling, UI state, shared limits, priority healing, HP spell handoff and potions")
