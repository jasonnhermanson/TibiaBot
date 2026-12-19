local base='client/cavebot_1.4/'
local function instance(slot)
  local e=setmetatable({storage={combat15={slot=slot}},now=0},{__index=_G})
  local function loadmodule(path)
    local fn
    if setfenv then fn=setfenv(assert(loadfile(base..path)),e)
    else fn=assert(loadfile(base..path,'t',e)) end
    fn()
  end
  e.hp=100 e.buttons={}
  local noop=function()end
  e.setDefaultTab=noop e.HuntSection=function()return noop end
  e.macro=noop e.fields={} e.UI={TextEdit=function(_,cb)table.insert(e.fields,cb)end,Label=function()return {setText=noop}end,Button=function(k,f)e.buttons[k]=f end}
  e.UI.MultilineEditorWindow=function(_,_,cb)e.save=cb end
  e.player={isWalking=function()return false end,getPosition=function()return {x=1,y=1,z=7}end}
  e.g_game={getAttackingCreature=noop,attack=function()e.attacked=true end}
  e.hppercent=function()return e.hp end
  e.TargetBot={Creature={},walkTo=function()e.walk=true end}
  loadmodule('classes/rookstayer.lua')
  loadmodule('targetbot/creature_priority.lua')
  loadmodule('targetbot/creature_attack.lua')
  return e
end
local r,p=instance(6),instance(1)
local mob={getHealthPercent=function()return 100 end,getPosition=function()return {x=4,y=1,z=7}end}
local cfg={priority=1,maxDistance=5,useSpellAttack=true}
local function rating(e)return e.TargetBot.Creature.calculatePriority(mob,cfg,{1,1,1}) end
assert(rating(r)==0 and rating(p)>0)
r.buttons["Chase OFF"]()
r.buttons["Targets: Battle list"]()
assert(not r.Rookstayer.battle() and rating(r)>0)
r.buttons["Chase OFF"]()
assert(rating(r)==0)
r.buttons["Targets: Battle list"]()
r.buttons["Chase OFF"]()
assert(r.Rookstayer.battle() and not p.Rookstayer.battle())
r.TargetBot.Creature.attack({creature=mob,config=cfg},1,false)
assert(r.attacked and r.walk)
r.hp=40 assert(r.Rookstayer.hold() and rating(r)==0 and not p.Rookstayer.hold())
r.hp=69 assert(r.Rookstayer.hold())
r.hp=70 assert(not r.Rookstayer.hold())
r.buttons["Rest at 40%"]() r.save("55%, 85%")
r.hp=56 assert(not r.Rookstayer.hold())
r.hp=55 assert(r.Rookstayer.hold())
r.hp=84 assert(r.Rookstayer.hold())
r.hp=85 assert(not r.Rookstayer.hold())
for _,v in ipairs({"0,90","70,70","80,79","10,101","56.5","abc",""}) do
  r.buttons["Rest at 40%"]() r.save(v)
  assert(r.storage.rook16.restAt==55 and r.storage.rook16.resumeAt==85)
end
r.hp=50 assert(r.Rookstayer.hold())
r.buttons["HP rest ON"]() assert(not r.Rookstayer.hold())
r.buttons["HP rest ON"]() assert(r.Rookstayer.hold())
r.hp=65 r.buttons["Resume at 70%"]() r.save("65")
assert(not r.Rookstayer.hold() and p.storage.rook16.resumeAt==70)
r.storage.combat15.slot=1
assert(not r.Rookstayer.active())
print('PASS: independent sessions, melee, chase, weapon only, rest and resume')
