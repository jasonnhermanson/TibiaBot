local F=FieldKit
local title="Boss and daily timers"
local function list(lib,state)
  local rows={}
  for name,r in pairs(lib.p.bosses) do
    if r.minutes>0 then
      rows[#rows+1]={kind="Boss",label=name,minutes=r.minutes,due=lib.p.timers[name]}
    end
  end
  for name,r in pairs(state.daily or {})do
    rows[#rows+1]={kind="Daily",label=name,minutes=r.minutes,due=r.due}
  end
  table.sort(rows,function(a,b)
    if a.due==b.due then return a.label<b.label end
    return (a.due or math.huge)<(b.due or math.huge)
  end)
  return rows
end
function F.dueText(due,clock)
  if not clock then return "Clock unavailable" end
  if not due then return "Unscheduled" end
  if due<=clock then return "Ready" end
  local m=math.ceil((due-clock)/60)
  return math.floor(m/60).."h "..(m%60).."m left"
end
local notified={}
function F.remind()
  if not F.owner() or not Collections18 then return end
  local state=F.data()
  if not state.alerts then return end
  local lib=Collections18.library()
  local stamp=lib.clock()
  if not stamp then return end
  local ready={}
  for _,r in ipairs(list(lib,state)) do
    local k=F.owner().."|"..r.kind.."|"..r.label
    if r.due and r.due<=stamp and notified[k]~=r.due then
      notified[k]=r.due ready[#ready+1]=r.label
    end
  end
  if #ready>0 then F.note("Ready: "..table.concat(ready,", "):sub(1,65)) end
end
macro(10000,function()pcall(F.remind)end)
F.register(title,"Log a daily after collecting it. Rolling intervals use your clock. Boss loot observations come from Collections.",function(add,lines,state)
  local d=Collections18.library()
  state.daily=state.daily or {}
  add("New daily",function()
    F.edit(title,"Daily reminder","Name,minutes after completion. Example Reward,1440","",function(s)
      local name,m=s:match("^([^,]+),(%d+)$")
      m=F.int(m,1,525600)
      if not name or not d.valid(name) or not m or state.daily[name] then return "Check name, interval or duplicate." end
      state.daily[name]={minutes=m}
    end)
  end)
  add("Manage bosses",function()OpenCards1914(3)end)
  add(state.alerts and "Reminders ON" or "Reminders OFF",function()state.alerts=not state.alerts F.open(title)end)
  for _,v in ipairs(list(d,state)) do
    local r=v
    add(r.kind.." / "..r.label,nil,r.label.." every "..r.minutes.." minutes")
    add(function()return F.dueText(r.due,d.clock())end)
    local function mark()
      local nowAt=d.clock()
      if not nowAt then return F.open(title,"Clock unavailable") end
      if r.kind=="Boss" then
        if d.p.timers[r.label]~=r.due then return F.open(title,"Boss timer changed. Review it first.") end
        d.p.timers[r.label]=nowAt+r.minutes*60 d.commit()
      else state.daily[r.label].due=nowAt+r.minutes*60 end
      F.open(title)
    end
    add(r.kind=="Boss" and "Start cooldown" or "Log completion",mark)
    if r.kind=="Daily" then
      add("Remove "..r.label,function()
        F.edit(title,"Remove reminder","Type DELETE to remove "..r.label,"",function(value)
          if value~="DELETE" then return "Kept" end
          state.daily[r.label]=nil
        end)
      end)
    end
  end
end)
