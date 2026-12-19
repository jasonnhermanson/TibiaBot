-- Offline editable rules, never evaluated as Lua. Arming is session-only.
setDefaultTab("Main")
local finish=HuntSection("Actions")
local A={}
ClassActions=A
local armed,cursor,expiry=nil,1,{}
local books=storage.actions164 or {}
storage.actions164=books
local mode=UI.Label("Actions OFF")
local hint=UI.Label("Edit a list")
function A.spellStatus() return hint.getText and hint:getText() end
local function book()
  local name=Combat15.className()
  books[name]=books[name] or {text="",cycle=false}
  return books[name],name
end
local function disarm()
  armed=nil
  cursor=1
  mode:setText("Actions OFF")
end
A.disarm=disarm
function A.active()
  return armed~=nil and armed==Combat15.className()
end
local function trim(s)return s:match("^%s*(.-)%s*$")end
function A.parse(raw)
  if type(raw)~="string" or #raw>4096 then return nil,"Too long" end
  local list={}
  for line in raw:gmatch("[^\r\n]+") do
    line=trim(line)
    if line~="" and line:sub(1,1)~="#" then
      local simple,ms=line:match("^([^|,]+),%s*(%d+)$")
      if simple then line=trim(simple).."|0|"..ms.."|1|0|*" end
      local id=line:match("^item:(%d+)|")
      if id then line=line:gsub("^item:%d+|","item|") end
      local parsed=Combat15.parse(line)
      local r=parsed and parsed[1]
      if not r or #list>=24 or (id and (tonumber(id)<1 or tonumber(id)>65535 or r.mp~=0 or r.count~=0)) then
        return nil,"Check row "..(#list+1)
      end
      if id then r.item=tonumber(id) r.word="item:"..r.item end
      r.index=#list+1
      list[r.index]=r
    end
  end
  return list
end
local cached,rows
local function getRows(b)
  if cached~=b.text then rows=A.parse(b.text) or {} cached=b.text end
  return rows
end
local function nextAction()
  local b=book()
  local list=getRows(b)
  if #list==0 then return nil,"List empty" end
  local me=g_game.getLocalPlayer()
  if not me or HuntPaused or not TargetBot.isOn() then return nil,"TargetBot off" end
  local why=Combat15.reason()
  if why then return nil,why end
  if hppercent()<Combat15.hpFloor() then return nil,"Low HP" end
  if Rookstayer.active() and Rookstayer.blockAttack() then return nil,"Rook healing" end
  local mob=g_game.getAttackingCreature()
  if not mob or not mob:isMonster() or mob:getHealthPercent()<=0 then return nil,"No monster" end
  local rook=Rookstayer.active() and storage.rook16.book
  local choices={}
  local start=b.cycle and cursor or 1
  for offset=0,#list-1 do
    local r=list[(start+offset-1)%#list+1]
    if (not rook or me:getMana()-r.mp>=me:getMaxMana()*rook.reserve/100) and
       now>=(expiry[r.word] or 0) and (not r.item or (findItem and findItem(r.item))) then
      choices[#choices+1]=r
    end
  end
  local rule=Combat15.pick(choices,mob,me,getSpectators())
  if not rule then return nil,"No ready action" end
  return rule,mob
end
UI.Button("Edit actions",function()
  disarm()
  local b,name=book()
  UI.MultilineEditorWindow(b.text,{title=name.." actions",description="words, ms or item:ID, ms. Advanced: action|mana|ms|range|AoE min|monster"},function(raw)
    local list,err=A.parse(raw)
    if not list then return hint:setText(err) end
    disarm()
    b.text=raw
    hint:setText(#list.." saved / OFF")
  end)
end)
UI.Button("Import rotation",function()
  if A.active() then return hint:setText("Turn actions off") end
  local b,name=book()
  if b.text~="" then return hint:setText("List already saved") end
  local text=storage.combat15.rules[name]
  if Rookstayer.active() then
    local cfg=storage.rook16.book
    text=cfg.rotation
    if text then text=text:gsub("([^,|\r\n]+),%s*(%d+)",function(w,d)return trim(w).."|0|"..d.."|"..cfg.range.."|0|*" end) end
    if (not text or text=="") and cfg.attack and cfg.attack~="" then
      text=cfg.attack.."|0|"..cfg.attackDelay.."|"..cfg.range.."|0|*"
    end
  end
  local list=A.parse(text or "")
  if not list or #list==0 then return hint:setText("No rotation") end
  b.text=text
  hint:setText(#list.." imported")
end)
UI.Button("Priority / Cycle",function()
  local b=book()
  b.cycle=not b.cycle
  cursor=1
  hint:setText(b.cycle and "Cycle ready rows" or "Priority order")
end)
UI.Button("Preview next",function()
  local r,why=nextAction()
  hint:setText(r and ("#"..r.index.." "..r.word) or why)
end)
UI.Button("Actions on / off",function()
  if A.active() then disarm() return hint:setText("Normal attacks") end
  if WaveAim and WaveAim.listOn() then return hint:setText("Turn spell list off") end
  if Knight and Knight.active() then return hint:setText("Turn Knight off") end
  local b,name=book()
  if #getRows(b)==0 then return hint:setText("List empty") end
  armed=name
  cursor=1
  mode:setText(name.." ON")
  hint:setText(b.cycle and "Cycle ready rows" or "Priority order")
end)
macro(200,function()
  if not A.active() then return end
  local r,mob=nextAction()
  if not r then return hint:setText(mob) end
  expiry[r.word]=now+r.cd
  cursor=r.index+1
  Combat15.sent(2100)
  hint:setText("#"..r.index.." "..r.word)
  if r.item then useWith(r.item,mob) else say(r.word) end
end)
finish()
