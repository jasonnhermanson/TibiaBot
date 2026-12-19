-- Shared attack scheduling. HP helpers always retain their own independent timers.
setDefaultTab("Main")
local closeSection=HuntSection and HuntSection("Combat") or function()end
local cfg=storage.combat15 or {slot=1,guard=true,rules={}}
storage.combat15=cfg
local roles={"Paladin","Knight","Druid","Sorcerer"}
local deadline,healUntil,shockUntil,ammoUntil=0,0,0,0
local recent,ready={},{}
local C={}
Combat15=C
local role=UI.Label("")
local guard=UI.Label("")
local status=UI.Label("Idle")
local function refresh()
  role:setText(roles[cfg.slot])
  guard:setText(cfg.guard and "Spike guard on" or "Spike guard off")
end
refresh()
local custom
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
local function key() return roles[cfg.slot] end
local function rules() return cfg.rules[key()] or "" end
local rotation=C.parse(rules()) or {}
function C.isCustom() return custom and custom:isOn() end
function C.paladin() return cfg.slot==1 end
function C.heal() healUntil=now+650 end
function C.reserve(t) ammoUntil=math.max(t,ammoUntil) end
function C.sent(ms) deadline=math.max(deadline,now+ms) end
function C.reason(ammo)
  if HuntPaused and not ammo then return "Hunt paused" end
  if cfg.guard and now<shockUntil then return "HP spike" end
  if now<healUntil then return "Healing" end
  if not ammo and now<ammoUntil then return "Ammo first" end
  if now<deadline then return "Cooldown" end
end
function C.sample(hp)
  while recent[1] and now-recent[1].time>1000 do table.remove(recent,1) end
  if cfg.guard then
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
UI.Button("Spike guard on/off",function()
  cfg.guard=not cfg.guard
  recent={} shockUntil=0 refresh()
end)
UI.Button("Next vocation",function()
  if C.isCustom() then return status:setText("Turn rotation off") end
  cfg.slot=cfg.slot%#roles+1
  rotation=C.parse(rules()) or {}
  refresh() status:setText(#rotation.." rules")
end)
UI.Button("Edit rotation",function()
  if C.isCustom() then return status:setText("Turn rotation off") end
  local selected=key()
  UI.MultilineEditorWindow(rules(),{title=selected.." rotation",
    description="words|mana|cooldown ms|range|AoE minimum (0 = single)|monster or *"},function(text)
    local list,msg=C.parse(text)
    if not list then return status:setText(msg) end
    cfg.rules[selected]=text
    if selected==key() then rotation=list end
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
  local budget=me:getMana()-me:getMaxMana()*0.30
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
UI.Button("Paladin example",function()
  if not C.paladin() or C.isCustom() then return status:setText("Select idle Paladin") end
  if rules()~="" then return status:setText("Rules already saved") end
  local text="exori gran con|55|8100|5|0|lloyd\nexori con|25|2100|5|0|lloyd\nexevo mas san|160|4100|3|2|*\nexori gran con|55|8100|5|0|*\nexori con|25|2100|5|0|*"
  cfg.rules[key()]=text
  rotation=C.parse(text)
  status:setText("5 rules saved")
end)
custom=macro(200,"Custom rotation",function()
  local me=g_game.getLocalPlayer()
  if not me then return end
  local hold=C.reason()
  if hold then return status:setText(hold) end
  if #rotation==0 then return status:setText("Edit rotation") end
  if hppercent()<80 then return status:setText("HP below 80%") end
  local mob=g_game.getAttackingCreature()
  if not mob or not mob:isMonster() or mob:getHealthPercent()<=0 then return status:setText("No monster") end
  local r=C.pick(rotation,mob,me,getSpectators())
  if not r then return status:setText("No ready rule") end
  ready[r.word]=now+r.cd
  C.sent(2100)
  status:setText(r.word)
  say(r.word)
end)

closeSection()
