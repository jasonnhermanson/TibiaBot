-- Shared attack scheduling. HP helpers always retain their own independent timers.
setDefaultTab("Main")

local cfg=storage.combat15 or {slot=1,guard=true,rules={}}
storage.combat15=cfg
local roles={"Paladin","Knight","Druid","Sorcerer","Monk","Rookstayer"}
if not roles[cfg.slot] then cfg.slot=1 end
cfg.limits=cfg.limits or {}
local templates={
  Rookstayer={"See Rookstayer",0,""},
  Paladin={"Ranged + holy",30,[[exori gran con|55|8100|5|0|lloyd
exori con|25|2100|5|0|lloyd
exevo mas san|160|4100|3|2|*
exori gran con|55|8100|5|0|*
exori con|25|2100|5|0|*]]},
  Knight={"Melee + packs",30,[[exori gran|360|6100|1|2|*
exori|125|4100|1|2|*
exori ico|30|6100|1|0|*]]},
  Druid={"Ice + reserve",45,[[exori gran frigo|60|8100|3|0|*
exori frigo|20|2100|3|0|*]]},
  Sorcerer={"Energy strikes",30,[[exori gran vis|60|8100|3|0|*
exori vis|20|2100|3|0|*]]},
  Monk={"Adjacent strikes",35,[[exori pug|30|4100|1|0|*
exori infir pug|3|2100|1|0|*]]}
}
local function key() return roles[cfg.slot] end
local function limits()
  if not cfg.limits[key()] then
    cfg.limits[key()]={hp=80,mp=templates[key()][2],guard=cfg.guard~=false}
  end
  return cfg.limits[key()]
end
local deadline,healUntil,shockUntil,ammoUntil=0,0,0,0
local recent,ready={},{}
local C={}
Combat15=C
local role=UI.Label("")
local endClasses=HuntSection and HuntSection("Classes") or function() end
local hint=UI.Label("")
local selectedStatus=UI.Label("")
local guard,threshold,status
local custom
local function refresh()
  local v=limits()
  role:setText("Class: "..key())
  if HuntClassView then HuntClassView(key()) end
  if Knight and Knight.sync then Knight.sync() end
  hint:setText(templates[key()][1])
  if guard then
    guard:setText(v.guard and "Spike guard on" or "Spike guard off")
    threshold:setText("HP "..v.hp.."% / MP "..v.mp.."%")
  end
end
function C.guardOn() return limits().guard end
function C.hpFloor()return limits().hp end
function C.mpReserve()return limits().mp/100 end

local function trim(s) return s:match("^%s*(.-)%s*$") end
-- Data only. Never evaluate user input as Lua.
function C.parse(text)
  local rows={}
  if type(text)~="string" or #text>4096 then return nil,"Too long" end
  for line in text:gmatch("[^\r\n]+") do
    line=trim(line)
    if line~="" and line:sub(1,1)~="#" then
      local word,mp,cd,range,count,name=line:match("^([^|]+)|(%d+)|(%d+)|(%d+)|(%d+)|([^|]+)$")
      mp,cd,range,count=tonumber(mp),tonumber(cd),tonumber(range),tonumber(count)
      if not word or not trim(word):match("^[a-zA-Z][a-zA-Z ]+$") or #word>48 or
         mp>100000 or cd<1000 or cd>600000 or range<1 or range>9 or count>20 or
         trim(name)=="" or #rows>=24 then return nil,"Check rule "..(#rows+1) end
      rows[#rows+1]={word=trim(word):lower(),mp=mp,cd=cd,range=range,count=count,name=trim(name):lower()}
    end
  end
  return rows
end
local function rules() return cfg.rules[key()] or "" end
local rotation=C.parse(rules()) or {}
function C.knightStarter() return templates.Knight[3] end
function C.castRule(r)
  ready[r.word]=now+r.cd
  C.sent(2100)
  say(r.word)
end
function C.className() return key() end
function C.otherController() return (cfg.slot~=6 and WaveAim and WaveAim.listOn()) or (ClassActions and ClassActions.active()) or cfg.slot~=6 and custom and custom:isOn() end
function C.isCustom()return C.otherController() or (FieldKit and FieldKit.running and FieldKit.running()) or false end
function C.paladin() return cfg.slot==1 end
function C.heal() healUntil=now+650 end
function C.reserve(t) ammoUntil=math.max(t,ammoUntil) end
function C.sent(ms) deadline=math.max(deadline,now+ms) end
-- Shared attack lock only. Individual spells may have longer cooldowns.
function C.lockRemaining() return math.max(0,deadline-now) end
function C.reason(ammo)
  if HuntPaused and not ammo then return "Hunt paused" end
  if limits().guard and now<shockUntil then return "HP spike" end
  if now<healUntil then return "Healing" end
  if not ammo and now<ammoUntil then return "Ammo first" end
  if now<deadline then return "Cooldown" end
end
function C.sample(hp)
  while recent[1] and now-recent[1].time>1000 do table.remove(recent,1) end
  if limits().guard then
    for _,sample in ipairs(recent) do
      if sample.hp-hp>=12 then
        shockUntil=now+2500
        recent={}
        break
      end
    end
  end
  recent[#recent+1]={hp=hp,time=now}
end
macro(100,function()
  if g_game.getLocalPlayer() then C.sample(hppercent()) else recent={} end
end)
for i,name in ipairs(roles) do
  local slot=i
  UI.Button(name,function()
    if FieldKit and FieldKit.disarm then FieldKit.disarm() end
    if ClassActions and ClassActions.active() then return selectedStatus:setText("Turn actions off") end
    if custom and custom:isOn() then return selectedStatus:setText("Turn rotation off") end
    if cfg.slot~=slot and Rookstayer and Rookstayer.active() then Rookstayer.stopChase() end
    if WaveAim and cfg.slot~=slot then WaveAim.disarm() end
    cfg.slot=slot
    rotation=C.parse(rules()) or {}
    ammoUntil=0
    refresh()
    selectedStatus:setText(slot==6 and "See Rookstayer" or #rotation.." saved rules")
    status:setText(key())
  end)
end
endClasses()
local closeSection=HuntSection and HuntSection("Combat") or function()end
guard=UI.Label("")
threshold=UI.Label("")
status=UI.Label("Idle")
function C.spellStatus() if custom and custom:isOn() then return status:getText() end end
refresh()
function C.toggleGuard()
  local v=limits()
  v.guard=not v.guard
  recent={} shockUntil=0 refresh()
end
UI.Button("Spike guard on/off",C.toggleGuard)
function C.editLimits(feedback)
  local v=limits()
  UI.MultilineEditorWindow(v.hp..","..v.mp,{title=key().." attack limits",
    description="Minimum HP %, mana to keep %. Example 80,30"},function(text)
    local hp,mp=text:match("^%s*(%d+)%s*,%s*(%d+)%s*$")
    hp,mp=tonumber(hp),tonumber(mp)
    if not hp or hp<1 or hp>100 or mp>100 then return (feedback or status):setText("Use HP,MP") end
    v.hp,v.mp=hp,mp
    refresh()
  end)
end
UI.Button("Attack limits",function()C.editLimits()end)
UI.Button("Edit rotation",function()
  if cfg.slot==6 then return status:setText("See Rookstayer") end
  if C.isCustom() then return status:setText("Turn rotation off") end
  local selected=key()
  UI.MultilineEditorWindow(rules(),{title=selected.." rotation",
    description="words|mana|cooldown ms|range|AoE minimum (0 = single)|monster or *"},function(text)
    local list,msg=C.parse(text)
    if not list then return status:setText(msg) end
    cfg.rules[selected]=text
    if selected==key() then rotation=list selectedStatus:setText(#list.." saved rules") end
    status:setText(#list.." saved")
  end)
end)
function C.pick(list,mob,me,specs)
  local p=me:getPosition()
  local function distance(c)
    local q=c:getPosition()
    if not q or p.z~=q.z then return 999 end
    return math.max(math.abs(p.x-q.x),math.abs(p.y-q.y))
  end
  local visible,unsafe=false,false
  local nearby={}
  for _,c in ipairs(specs) do
    if c:isPlayer() and c:getId()~=me:getId() then unsafe=true end
    if c:isMonster() and c:getHealthPercent()>0 then
      if c:getId()==mob:getId() then visible=true end
      nearby[c:getId()]=distance(c)
    end
  end
  if not visible then return end
  local name=mob:getName():lower()
  local budget=me:getMana()-me:getMaxMana()*C.mpReserve()
  for _,target in ipairs({name,"*"}) do
    for _,r in ipairs(list) do
      if r.name==target and now>=(ready[r.word] or 0) and budget>=r.mp and distance(mob)<=r.range then
        if r.count==0 then return r end
        if not unsafe then
          local count=0
          for _,d in pairs(nearby) do if d<=r.range then count=count+1 end end
          if count>=r.count then return r end
        end
      end
    end
  end
end
UI.Button("Load starter",function()
  if cfg.slot==6 then return status:setText("See Rookstayer") end
  if C.isCustom() then return status:setText("Turn rotation off") end
  if rules()~="" then return status:setText("Rules already saved") end
  local text=templates[key()][3]
  cfg.rules[key()]=text
  rotation=C.parse(text)
  selectedStatus:setText(slot==6 and "See Rookstayer" or #rotation.." saved rules")
  status:setText(key().." ready")
end)
function C.stopOverrides()
  if FieldKit and FieldKit.disarm then FieldKit.disarm() end
  if WaveAim then WaveAim.disarm() end
  if ClassActions and ClassActions.active() then ClassActions.disarm() end
  if custom and custom:isOn() and custom.setOff then custom.setOff() end
  return not C.isCustom()
end
custom=macro(200,"Custom rotation",function()
  if FieldKit and FieldKit.running and FieldKit.running() then FieldKit.disarm() end
  if Knight and Knight.active() then
    if custom.setOff then custom.setOff() end
    return status:setText("Knight controls")
  end
  if WaveAim and WaveAim.listOn() then return status:setText("Wave aim active") end
  if ClassActions and ClassActions.active() then return end
  if cfg.slot==6 then return status:setText("See Rookstayer") end
  local me=g_game.getLocalPlayer()
  if not me then return end
  local hold=C.reason()
  if hold then return status:setText(hold) end
  if #rotation==0 then return status:setText("Edit rotation") end
  if hppercent()<C.hpFloor() then return status:setText("Low HP") end
  local mob=g_game.getAttackingCreature()
  if not mob or not mob:isMonster() or mob:getHealthPercent()<=0 then return status:setText("No monster") end
  local r=C.pick(rotation,mob,me,getSpectators())
  if not r then return status:setText("No ready rule") end
  status:setText(r.word)
  C.castRule(r)
end)

closeSection()
