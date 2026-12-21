-- One evaluation per automatic inventory scan, never per UI click.
setDefaultTab("Main")
local status=UI.Label("Supplies off")
local finish=HuntSection and HuntSection("Supplies") or function()end
local S={}
Supply17=S
function S.dashboardStatus()return status:getText()end
local cfg=storage.supplies171 or {}
storage.supplies171=cfg
local mode=UI.Label("Alerts only")
local detail=UI.Label("Edit limits")
local message=UI.Label("")
local armed,baseline,streaks=false,nil,{}
function S.pauseArmed()return armed end
local report=""
local colors={["OK"]="#85db96",LOW="#ffce60",CRIT="#ff7272",CHECK="#bfbfbf"}
local function display(text,level)
  status:setText(text)
  if status.setColor then status:setColor(colors[level or "CHECK"]) end
end

-- key, warning, critical, optional short label
local function parse(text)
  if type(text)~="string" or #text>2048 then return nil,"Too long" end
  local rules,seen={},{}
  for line in text:gmatch("[^\r\n]+") do
    if line:find("%S") then
      local key,w,c,label=line:match("^%s*(%w+)%s*,%s*(%d+)%s*,%s*(%d+)%s*(.-)%s*$")
      if not key then return nil,"Check row "..(#rules+1) end
      key=key:lower()
      if key:match("^%d+$") then
        local id=tonumber(key)
        if id<1 or id>65535 then return nil,"ID 1 to 65535" end
        key=tostring(id)
      elseif key~="cap" and key~="ammo" then return nil,"ID, ammo or cap" end
      if label~="" then
        label=label:match("^,%s*([^,]+)$")
        if not label or #label>16 or not label:find("%S") then return nil,"Check label" end
      end
      w,c=tonumber(w),tonumber(c)
      if w>1000000 or c>=w then return nil,"Need low > crit" end
      if seen[key] or #rules>=24 then return nil,"Duplicate / >24" end
      seen[key]=true
      rules[#rules+1]={key=key,warn=w,crit=c,label=label~="" and label or key}
    end
  end
  return rules
end
local rules=parse(cfg.text or "") or {}
function S.low(id)
  for _,r in ipairs(rules) do if tonumber(r.key)==id then return r.warn end end
end
function S.tracked(id)
  for _,r in ipairs(rules) do if tonumber(r.key)==id then return true end end
  return false
end
local function disarm(reason)
  armed,baseline,streaks=false,nil,{}
  mode:setText("Alerts only")
  message:setText(reason or "")
end
local function reading(r,s)
  if not s then return nil,"Scan unavailable" end
  if r.key=="cap" then return s.freeCap,"Cap unavailable" end
  if s.bags==0 then return nil,"Open supply bags" end
  local id=tonumber(r.key)
  if not id then
    local held=getLeft and getLeft()
    for _,set in pairs(storage.rpSets or {}) do
      if held and type(set)=="table" and tonumber(set.weapon)==held:getId() then id=tonumber(set.ammo) end
    end
    if not id then return nil,"Learn gear first" end
  end
  for _,set in pairs(storage.rpSets or {}) do
    if type(set)=="table" and tonumber(set.ammo)==id and s.quiver==0 then return nil,"Open quiver" end
  end
  if not s.equipment then return nil,"Gear unavailable" end
  return Inventory17.count(id),nil,id
end
local function busy()
  if g_game.getAttackingCreature() or not getSpectators then return true end
  for _,c in ipairs(getSpectators()) do
    if c:isMonster() and c:getHealthPercent()>0 then return true end
  end
  return false
end
local function hunting()
  return not HuntPaused and CaveBot and TargetBot and (CaveBot.isOn() or TargetBot.isOn())
end
local function evaluate(s,tick)
  if #rules==0 then
    display("Supplies off")
    detail:setText("Edit limits")
    report="No limits configured."
    return
  end
  local lines,counts={}, {LOW=0,CRIT=0,CHECK=0}
  local first,problem,stop,tracksItems=nil,nil,nil,false
  local rank={OK=0,LOW=1,CHECK=2,CRIT=3}
  for _,r in ipairs(rules) do
    if r.key~="cap" then tracksItems=true end
    local n,why,id=reading(r,s)
    local level=not n and "CHECK" or n<=r.crit and "CRIT" or n<=r.warn and "LOW" or "OK"
    if not n then problem=why end
    if level~="OK" then counts[level]=counts[level]+1 end
    local value=n and tostring(math.floor(n)) or "?"
    local text=r.label.." "..value
    if not first or rank[level]>rank[first.level] then first={level=level,text=text} end
    lines[#lines+1]=level.."  "..text.."  ("..r.warn.." / "..r.crit..")"..(not n and "  "..why or "")
    if armed and tick then
      local a=streaks[r.key]
      if not a or a.id~=id or now-a.time>1800 then a={n=0,id=id} end
      a.n=level=="CRIT" and a.n+1 or 0
      a.time=now
      streaks[r.key]=a
      if a.n>=3 then stop=stop or r.label end
    end
  end
  report=table.concat(lines,"\n")
  display(first.level=="OK" and "Supplies OK" or first.level.." "..first.text,first.level)
  detail:setText(counts.CRIT.." crit / "..counts.LOW.." low / "..counts.CHECK.." ?")
  if not armed then return problem end
  if problem or not s or (tracksItems and s.revision~=baseline) then
    disarm(problem or "Bags changed")
    display("Pause disarmed","LOW")
    return
  end
  if not hunting() then streaks={} return end
  if stop then
    if busy() then mode:setText("Waiting for clear") return end
    PauseHunt17()
    disarm("Paused: "..stop)
    display("Hunt paused","CRIT")
  else mode:setText("Auto pause ON") end
end
function S.update(s) evaluate(s,true) end
local function check()
  Inventory17.refresh()
  return evaluate(Inventory17.snapshot(),false)
end
function S.edit()
  UI.MultilineEditorWindow(cfg.text or "",{title="Supply limits",
    description="ID,low,critical,label. Or cap or ammo instead of ID. Clear to disable."},function(text)
    local list,err=parse(text)
    if not list then return message:setText(err) end
    rules,cfg.text=list,text
    disarm("Limits saved")
    check()
  end)
end
UI.Button("Edit limits",S.edit)
UI.Button("From watch list",function()
  if #rules>0 then return message:setText("Clear limits first") end
  local rows={}
  for _,w in ipairs(Inventory17.watches()) do
    rows[#rows+1]=w.id..",100,25,"..w.label:gsub(","," ")
  end
  if #rows==0 then return message:setText("No watched items") end
  local text=table.concat(rows,"\n")
  local list,err=parse(text)
  if not list then return message:setText(err) end
  rules,cfg.text=list,text
  disarm("Review 100 / 25")
  check()
end)
UI.Button("Supply report",function()
  check()
  UI.MultilineEditorWindow(report,{title="Current supplies",description="Count (low / critical). Edits discarded."},function()end)
end)
UI.Button("Auto pause on/off",function()
  if armed then return disarm("Pause off") end
  if Shop175 and Shop175.armed() then return message:setText("Disarm restock") end
  if #rules==0 then return message:setText("Edit limits first") end
  if not PauseHunt17 then return message:setText("Update control.lua") end
  local why=check()
  if why then return message:setText(why) end
  armed,baseline,streaks=true,Inventory17.snapshot().revision,{}
  mode:setText("Auto pause ON")
  message:setText("Keep bags open")
end)
finish()
