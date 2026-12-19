dofile('tests/run.lua')
now=10000
HuntPaused=false
storage={}
local buttons,edit,enabled,cast,output={},nil,false,nil,{}
UI.Button=function(name,cb)buttons[name]=cb end
UI.MultilineEditorWindow=function(_,_,cb)edit=cb end
function macro(_,n,f)
  if f then cast=f end
  return {isOn=function()return enabled end}
end
function say(word) output[#output+1]=word end
local function entity(id,name,player)
  return {getName=function()return name end,getPosition=function()return {x=1,y=1,z=7}end,
    getId=function()return id end,isMonster=function()return not player end,
    isPlayer=function()return player end,getHealthPercent=function()return 100 end}
end
local me=entity(1,'user',true)
function me:getMaxMana()return 1000 end
local mana=1000
function me:getMana()return mana end
local boss=entity(2,'Lloyd')
local a,b=entity(3,'iron servant'),entity(4,'golden servant')
local spectators={me,a,b,boss}
local target=boss
function getSpectators()return spectators end
g_game.getLocalPlayer=function()return me end
g_game.getAttackingCreature=function()return target end
g_game.getProtocolVersion=function()return 1200 end
dofile("client/cavebot_1.4/combat.lua")
local C=Combat15
assert(not C.parse("invalid"))
assert(not C.parse("exori|0|1|3|2|*"))
assert(not C.parse("say('hi')|0|2000|3|2|*"))
buttons["Load starter"]()
enabled=true
cast() assert(output[1]=="exori gran con")
assert(not TargetBot.sayAttackSpell("exori con"))
assert(TargetBot.saySpell("exura") and output[2]=="exura")
now=12100 cast() assert(output[3]=="exori con")
target=a now=14200 cast() assert(output[4]=="exevo mas san")
now=19000 spectators[5]=entity(5,"other",true)
cast() assert(output[5]=="exori gran con")
now=22000 C.sample(100) now=22600 C.sample(87)
cast() assert(#output==5 and C.reason()=="HP spike")
buttons["Spike guard on/off"]() assert(not C.reason())
C.reserve(now+500) cast() assert(#output==5 and not C.reason(true))
now=23500 enabled=false
assert(TargetBot.sayAttackSpell("exori con"))
enabled=true cast() assert(#output==6)
now=26000 assert(TargetBot.saySpell("exura")) cast() assert(#output==7)
now=27000 mana=310 cast() assert(#output==7)
enabled=false buttons["Knight"]() buttons["Edit rotation"]()
edit("exori|115|4000|1|1|*")
assert(storage.combat15.rules.Knight and storage.combat15.rules.Paladin)
edit('garbage') assert(storage.combat15.rules.Knight=="exori|115|4000|1|1|*")
mana=1000 spectators[5]=nil enabled=true cast() assert(output[8]=="exori")
now=32000 HuntPaused=true cast() assert(#output==8)
print("PASS: rotation, heal interlock, HP spike, player proximity, role isolation, ammo, pause")
enabled=false HuntPaused=false
buttons["Load starter"]()
assert(storage.combat15.rules.Knight=="exori|115|4000|1|1|*")
buttons["Attack limits"]() edit("73,42")
assert(C.hpFloor()==73 and C.mpReserve()==.42)
buttons["Attack limits"]() edit("invalid")
assert(C.hpFloor()==73)
for _,r in ipairs({{"Druid","exori gran frigo",.45},{"Sorcerer","exori gran vis",.30},{"Monk","exori pug",.35}}) do
 buttons[r[1]]() buttons["Load starter"]()
 assert(C.hpFloor()==80 and C.mpReserve()==r[3])
 now=now+3000 enabled=true cast()
 assert(output[#output]==r[2])
 buttons["Paladin"]() assert(not C.paladin())
 enabled=false
end
buttons["Knight"]() assert(C.hpFloor()==73 and C.mpReserve()==.42)
storage.combat15.rules.Knight=nil
buttons["Load starter"]()
now=now+3000 enabled=true cast() assert(output[#output]=="exori gran")
enabled=false buttons["Paladin"]() assert(C.paladin() and C.hpFloor()==80)
print("PASS: five class presets, class locks, limits and saved rotation protection")
buttons["Rookstayer"]()
assert(storage.combat15.slot==6 and not C.paladin())
buttons["Load starter"]()
assert(not storage.combat15.rules.Rookstayer)
local previous=#output
HuntPaused=false enabled=true now=now+3000 cast()
assert(not C.isCustom() and #output==previous)
print("PASS: Rookstayer bypasses vocation rotation")
local entries={}
UI.TextEdit=function(_,cb) entries[#entries+1]=cb end
function HuntSection()return function()end end
function TargetBot.isOn()return true end
dofile("client/cavebot_1.4/classes/rookstayer.lua")
local R=Rookstayer
local hp=100
function hppercent()return hp end
enabled=false
now=50000
buttons["Edit heal spell"]() edit("test heal")
buttons["Edit basic attack"]() edit("test strike")
buttons["Auto heal"]()
buttons["Auto attack"]()
R.cast() assert(output[#output]=="test strike")
hp=60 HuntPaused=true now=50400 R.cast() assert(output[#output]=="test heal")
local n=#output
hp=100 now=55000 R.cast() assert(#output==n)
HuntPaused=false
buttons["Edit Rook rotation"]()
edit("test high, 8100\ntest low|5|2100|1|0|*")
R.cast() assert(#output==n)
buttons["Auto attack"]()
R.cast() assert(output[#output]=="test high")
now=57200 R.cast() assert(output[#output]=="test low")
now=60000 mana=203 R.cast() assert(#output==n+2)
mana=1000 now=65000 R.cast() assert(output[#output]=="test high")
buttons["Edit Rook rotation"]() edit("invalid")
assert(storage.rook16.book.rotation:find("test high"))
buttons["Paladin"]() now=70000 R.cast() assert(#output==n+3)
print("PASS: Rook spells, heal priority, pause, cooldown fallback, mana, class lock")
local actionTick
function macro(_,cb)actionTick=cb end
local have=true
function findItem(id)return have and id==1234 end
function useWith(id,mob)assert(id==1234 and mob==target)output[#output+1]="rune"end
dofile('client/cavebot_1.4/classes/actions.lua')
local A=ClassActions
assert(not A.active())
assert(not A.parse('item:0, 2000'))
assert(not A.parse('!logout, 2000'))
buttons['Edit actions']()
edit('test first, 8100\nitem:1234, 2100\ntest last, 2100')
local size=#output
buttons['Preview next']()
assert(#output==size)
buttons['Actions on / off']()
assert(A.active() and C.isCustom())
buttons['Knight']() assert(C.paladin())
actionTick() assert(output[#output]=='test first')
now=now+2200 actionTick() assert(output[#output]=='rune')
now=now+2200 have=false actionTick() assert(output[#output]=='test last')
buttons["Edit actions"]()
edit("invalid") assert(not A.active() and storage.actions164.Paladin.text:find('test first'))
buttons["Edit actions"]()
edit("one, 2100\ntwo, 2100")
buttons["Priority / Cycle"]()
buttons["Actions on / off"]()
for _,word in ipairs({'one','two','one'}) do now=now+2200 actionTick() assert(output[#output]==word) end
buttons["Actions on / off"]()
buttons["Rookstayer"]()
buttons["Import rotation"]()
assert(storage.actions164.Rookstayer.text:find('test high'))
buttons["Actions on / off"]()
now=now+9000 hp=70 size=#output actionTick() assert(#output==size)
hp=100 actionTick() assert(output[#output]=="test high")
print("PASS: action priorities, cycle, preview, item fallback, isolated import and HP hold")
buttons["Actions on / off"]()
g_game.getProtocolVersion=function()return 1050 end
hp=90
local b=storage.rook16.book
b.hp=95 b.rotation="" b.attackOn=true b.healOn=true b.attack="test strike"
now=now+5000
local before=#output
R.cast() assert(output[before+1]=="test heal")
now=now+800
R.cast() assert(output[before+2]=="test strike")
print("PASS: Rook attack between heals on legacy protocol")
