local F=FieldKit
local title="Hunt analytics"
local metrics={{"xp","XP/h"},{"net","Profit/h"},{"kills","Kills/h"},{"taken","HP lost/h"}}
local function complete(s,k)
  return s.ms and s.ms>0 and type(s[k])=="number" and not
    ((k=="net" and s.partial) or (k=="xp" and s.xpGap))
end
local function rate(v,ms)
  if ms>0 then return math.floor(v*3600000/ms+.5) end
end
function F.rank(history,metric,minutes)
  local groups,rows={},{}
  local key=metrics[metric][1]
  for _,s in ipairs(history) do
    local id=s.label:lower()
    local g=groups[id] or {name=s.label,n=0,used=0,sum=0,ms=0}
    groups[id]=g g.n=g.n+1
    if complete(s,key) then
      g.used=g.used+1 g.sum=g.sum+s[key] g.ms=g.ms+s.ms
    end
  end
  for _,g in pairs(groups) do
    g.rate=rate(g.sum,g.ms)
    if g.ms>=minutes*60000 then rows[#rows+1]=g end
  end
  table.sort(rows,function(a,b)
    if a.rate==b.rate then return a.name<b.name end
    if not a.rate or not b.rate then return a.rate~=nil end
    if key=="taken" then return a.rate<b.rate end
    return a.rate>b.rate
  end)
  return rows
end
function F.csv(history)
  local lines={"Hunt,Active seconds,XP per hour,Net gp per hour,Kills per hour,HP lost per hour"}
  for _,s in ipairs(history) do
    local name=s.label:gsub("%c"," "):gsub('"','""')
    if name:match("^%s*[=+%-@]") then name="'"..name end
    local row={'"'..name..'"',math.floor((s.ms or 0)/1000)}
    for _,v in ipairs(metrics)do row[#row+1]=complete(s,v[1]) and rate(s[v[1]],s.ms) or "" end
    lines[#lines+1]=table.concat(row,",")
  end
  return table.concat(lines,"\n")
end
F.register(title,"Group finished sessions by hunt name. Rates use measured active time. Unknown values are excluded.",function(add,lines,state)
  local history,live,running=SessionStats38()
  if not history then add("Sign in") return end
  local i=state.metric or 1
  local minutes=state.minTime or 0
  local sorted=F.rank(history,i,minutes)
  add(metrics[i][2],function()
    state.metric=i%#metrics+1 F.open(title)
  end,"Click to cycle XP, profit, kills and HP loss")
  add("Minimum "..minutes.." min",function()
    F.edit(title,"Time filter","Minimum measured minutes per location, 0 to 10000",minutes,function(s)
      local m=F.int(s,0,10000)
      if not m then return "Check duration" end
      state.minTime=m
    end)
  end)
  add("Export CSV",function()
    UI.MultilineEditorWindow(F.csv(history),{title="Hunt history",description="Copy the CSV. Empty cells indicate incomplete data. Edits are discarded."},function()end)
  end)
  if live then
    add(running and "  LIVE" or "  PAUSED")
    add(live.label)
    local k=metrics[i][1]
    add(complete(live,k) and tostring(rate(live[k],live.ms)) or "Incomplete")
  end
  if #sorted==0 then add("No matching sessions") end
  for _,row in ipairs(sorted) do
    local g=row
    local function detail()
      local report={g.name,"Rates by measured time"}
      local selected={}
      for _,s in ipairs(history) do if s.label:lower()==g.name:lower() then selected[#selected+1]=s end end
      for j,v in ipairs(metrics) do
        local info=F.rank(selected,j,0)[1]
        report[#report+1]=v[2].." "..(info.rate or "?").." ("..info.used.."/"..info.n.." runs)"
      end
      UI.MultilineEditorWindow(table.concat(report,"\n"),{title="Location summary",description="Includes only complete measurements per metric."},function()end)
    end
    add(g.name,detail,g.name)
    add(g.rate and tostring(g.rate).." "..metrics[i][2] or "No complete data",detail)
    add(g.used.."/"..g.n.." runs  "..math.floor(g.ms/60000).." min",detail)
  end
end)
