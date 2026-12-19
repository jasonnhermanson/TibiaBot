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
r.buttons['Toggle short chase']()
assert(rating(r)>0 and not p.storage.rook16.chase)
r.TargetBot.Creature.attack({creature=mob,config=cfg},1,false)
assert(r.attacked and r.walk)
r.hp=40 assert(r.Rookstayer.hold() and rating(r)==0 and not p.Rookstayer.hold())
r.hp=69 assert(r.Rookstayer.hold())
r.hp=70 assert(not r.Rookstayer.hold())
r.storage.combat15.slot=1
assert(not r.Rookstayer.active())
print('PASS: independent sessions, melee, chase, weapon only, rest and resume')
