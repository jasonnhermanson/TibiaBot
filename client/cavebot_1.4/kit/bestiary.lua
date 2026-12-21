local F=FieldKit
local title,detail="Bestiary planner","Creature goal"
local function locations(d)
  local map={}
  local function put(n,area)
    n=d.clean(n)
    map[n]=map[n] or {}
    map[n][area]=true
  end
  for area,raw in pairs(CollectionRegions18 or {}) do
    for n in raw:gmatch("[^,]+") do put(n,area) end
  end
  for area,r in pairs(d.p.spots) do for _,n in ipairs(r.names) do put(n,area) end end
  for n in pairs(d.p.book) do map[n]=map[n] or {} end
  return map
end
function F.bestRows(d,query,all)
  local out={}
  for n,set in pairs(locations(d)) do
    local places=F.keys(set)
    local r=d.p.book[n]
    local left=r and math.max(0,r.goal-r.done)
    if (all or (left and left>0)) and (n.." "..table.concat(places," ")):lower():find(query:lower(),1,true) then
      out[#out+1]={name=n,places=places,left=left,seen=r and r.seen or 0}
    end
  end
  table.sort(out,function(a,b)
    local x,y=a.left or math.huge,b.left or math.huge
    if x==0 then x=math.huge end
    if y==0 then y=math.huge end
    if x~=y then return x<y end
    return a.name<b.name
  end)
  return out
end
local function confirm(d,n)
  local r=d.p.book[n]
  F.edit(detail,"Confirm "..n,"Actual kills,goal from your game tracker. Observations will reset.",r and (r.done..","..r.goal) or "0,",function(s)
    local a,b=s:match("^(%d+),(%d+)$")
    local done,goal=F.int(a,0,10000000),F.int(b,1,10000000)
    if not goal or not done or done>goal then return "Check counts" end
    d.p.book[n]={done=done,goal=goal,seen=0}
    d.commit()
  end)
end
F.register(detail,"Observed loot lines never change confirmed progress.",function(add,lines,state)
  local d=Collections18.library()
  local n=state.beast
  add("All creatures",function()F.open(title)end)
  if not n then return end
  add(n)
  add("Confirm kills",function()confirm(d,n)end)
  local r=d.p.book[n]
  if r then
    add(r.done.." / "..r.goal)
    add("Observed +"..r.seen)
    add("Remaining "..math.max(0,r.goal-r.done))
    add(Collections18.skip(n) and "Skipped" or "Eligible")
  end
  add("Observed this run "..(d.session[n] or 0))
  local places=locations(d)[n] or {}
  for _,place in ipairs(F.keys(places)) do
    local area=place
    add(area,function() state.beastFind=area state.allBeasts=true F.open(title) end)
  end
end)
table.remove(F.list)
F.register(title,"Nearest confirmed goals first. Search by creature, region or personal spot.",function(add,lines,state)
  local d=Collections18.library()
  add("Search",function()
    F.edit(title,"Filter","Name or region. Clear for all.",state.beastFind,function(s)
      state.beastFind=s state.allBeasts=true
    end)
  end)
  add(state.allBeasts and "All creatures" or "Open goals",function()state.allBeasts=not state.allBeasts F.open(title)end)
  add("Clear search",function()state.beastFind="" F.open(title)end)
  add(d.skip and "Skip done ON" or "Skip done OFF",function()d.toggle() F.open(title)end)
  add("New goal",function()
    F.edit(detail,"Creature","Enter a monster name, then Confirm kills.","",function(s)
      local n=d.clean(s)
      if not d.valid(n) then state.beast=nil return "Invalid name" end
      state.beast=n
    end)
  end)
  local list=F.bestRows(d,state.beastFind or "",state.allBeasts)
  add(#list.." matches")
  for _,row in ipairs(list) do
    local n=row.name
    local prefix=row.left==0 and "[x] " or row.left and (row.left.." left  ") or ""
    add(prefix..n,function()state.beast=n F.open(detail)end,n.." / "..table.concat(row.places,", "))
  end
end)
