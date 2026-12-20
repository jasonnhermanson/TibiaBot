-- Per-profile backpack rules. Only an explicitly previewed batch can move.
setDefaultTab("Main")
local finish=HuntSection and HuntSection("Backpacks") or function()end
local cfg=storage.bags172 or {routes={},locked=""}
storage.bags172=cfg
local categories={"Potions","Ammo","Equipment","Products","Valuables"}
local routes,locked={},{}
local preview,job
local status=UI.Label("Preview first")
local function stop(text)
  job,preview=nil,nil
  status:setText(text)
end
local function ids(text)
  local seen,list={},{}
  if type(text)~="string" or #text>4096 or text:find("[^%d,%s]") then return end
  if text:find(",%s*,") or text:find("^%s*,") or text:find(",%s*$") then return end
  for token in text:gmatch("%d+") do
    local n=tonumber(token)
    if n<1 or n>65535 or seen[n] or #list>=256 then return end
    list[#list+1]=n
    seen[n]=true
  end
  return list
end
local function compile(settings)
  local map,dests,locks={},{},{}
  local list=ids(settings.locked)
  if not list then return nil,"Check lock IDs" end
  for _,id in ipairs(list) do locks[id]=true end
  for _,name in ipairs(categories) do
    local row=ids(settings.routes[name] or "")
    if not row or #row==1 then return nil,"Check "..name end
    if #row>0 then
      local dest=row[1]
      if dests[dest] then return nil,"Bag ID reused" end
      dests[dest]=true
      for i=2,#row do
        local id=row[i]
        if map[id] then return nil,"Item reused "..id end
        map[id]={bag=dest,name=name}
      end
    end
  end
  return map,locks
end
local valid
local function apply(settings)
  local map,locks=compile(settings)
  if not map then return false,locks end
  routes,locked,valid=map,locks,true
  cfg,storage.bags172=settings,settings
  return true
end
if not apply(cfg) then status:setText("Check saved IDs") end
local B={}
function B.busy()return job~=nil end
local function fixed(id)
  if not valid or locked[id] then return true end
  for _,set in pairs(storage.rpSets or {}) do
    if type(set)=="table" and tonumber(set.weapon)==id then return true end
  end
  return false
end
-- Shared exclusion for stash and future disposal actions. Explicit sorting
-- can organize assigned supplies, but never locked IDs or learned weapons.
function B.protected(id,stash)
  id=tonumber(id)
  if not id or fixed(id) then return true end
  if not stash and Collections18 and Collections18.protect(id) then return true end
  if routes[id] and routes[id].name~="Products" then return true end
  for _,set in pairs(storage.rpSets or {}) do
    if type(set)=="table" and tonumber(set.ammo)==id then return true end
  end
  for token in (storage.stowKeep or ""):gmatch("%d+") do
    if tonumber(token)==id then return true end
  end
  return false
end
local function edit(name,destination)
  if job then return status:setText("Stop sorting first") end
  local text=name and cfg.routes[name] or ""
  if not name then text=cfg.locked end
  if destination then
    local row=ids(text) or {}
    table.remove(row,1)
    text=table.concat(row,",")
  end
  UI.MultilineEditorWindow(text,{title=destination and (name.." to bag "..destination) or name or "Protected IDs",
    description=destination and "Item IDs only. Clear to remove this category." or name and "Destination bag ID first, then item IDs. Clear to remove." or
    "Item IDs to exclude from sorting and stash. Separate with commas or spaces."},function(value)
    if job then return end
    local nextCfg={routes={},locked=cfg.locked}
    for _,key in ipairs(categories) do nextCfg.routes[key]=cfg.routes[key] end
    if destination and value:find("%S") then value=destination..","..value end
    if name then nextCfg.routes[name]=value else nextCfg.locked=value end
    local ok,err=apply(nextCfg)
    stop(ok and "Saved" or err)
  end)
end
function B.editProtected() edit() end
local function windows()
  local list,seen={},{}
  for _,c in pairs(g_game.getContainers()) do
    local name=c:getName():lower()
    local skip=c.lootContainer
    for _,part in ipairs({"quiver","locker","depot","inbox","stash","corpse","dead ","slain ","store ","reward chest"}) do
      if name:find(part,1,true) then skip=true end
    end
    if not skip and not seen[c] and (name:find("bag",1,true) or name:find("backpack",1,true)) then
      local it=c:getContainerItem()
      if it then
        seen[c]=true
        list[#list+1]={c=c,id=it:getId(),page=c.getFirstIndex and c:getFirstIndex() or 0}
      end
    end
  end
  return list
end
local function describe(b)
  return b.c:getName().." ["..b.id.."]"
end
local function allowed()
  if Shop175 and Shop175.busy() then return "Trade active" end
  if not g_game.getLocalPlayer() then return "Offline" end
  if StashBusy172 and StashBusy172() then return "Stash active" end
  if g_game.getAttackingCreature() then return "Combat" end
  if (CaveBot and CaveBot.isOn()) or (TargetBot and TargetBot.isOn()) then return "Pause hunt first" end
end
local function contentsReport()
  local lines={}
  for _,b in ipairs(windows()) do
    lines[#lines+1]=describe(b)
    local seen={}
    for _,it in ipairs(b.c:getItems()) do
      local id=it:getId()
      if not seen[id] and not it:isContainer() then
        seen[id]=true
        local name=it.getName and it:getName() or ""
        local note=fixed(id) and " [locked]" or B.protected(id,true) and " [keep]" or ""
        lines[#lines+1]="  "..id.." "..name..note
      end
    end
  end
  if #lines==0 then return status:setText("Open bags first") end
  UI.MultilineEditorWindow(table.concat(lines,"\n"),{title="Open bag IDs and contents",
    description="Bag IDs in brackets. Locked blocks sorting and stash. Keep blocks stash."},function()end)
end
local function plan()
  if job then return status:setText("Sorting active") end
  stop("Preview first")
  if not valid then return stop("Check rules") end
  local bags=windows()
  local lines,q,space={}, {},{}
  for _,b in ipairs(bags) do
    space[b]=b.c:getCapacity()-b.c:getItemsCount()
    lines[#lines+1]=describe(b).."  free "..space[b]
  end
  if #bags==0 then return stop("Open bags first") end
  for _,b in ipairs(bags) do
    for _,it in ipairs(b.c:getItems()) do
      local id=it:getId()
      local r=routes[id]
      if r and b.id~=r.bag then
        local to,reason
        for _,other in ipairs(bags) do
          if other.id==r.bag then
            if to then reason="duplicate destination" end
            to=other
          end
        end
        if fixed(id) or it:isContainer() then reason="protected"
        elseif not to then reason="destination closed"
        elseif space[to]<=0 then reason="no free slot" end
        local n=it:isStackable() and it:getCount() or 1
        if not reason then
          if #q>=100 then return stop("Over 100 stacks") end
          q[#q+1]={src=b,dst=to,id=id,n=n,item=it}
          space[to]=space[to]-1
        end
        lines[#lines+1]=(reason and "Skip ("..reason..") " or "Move ")..n.." x "..id.."  "..describe(b).." -> "..r.name.." ["..r.bag.."]"
      end
    end
  end
  if #q>0 then preview={q=q,index=1,expires=now+60000} end
  status:setText(#q.." stacks ready")
  UI.MultilineEditorWindow(table.concat(lines,"\n"),{title="Preview • "..#q.." moves",
    description="Review open bags. Close, then use Sort / Stop within 60 seconds. Edits discarded."},function()end)
end
local function same(a,b)
  return a.c==b.c and a.id==b.id and a.page==b.page
end
local function verify(v)
  local src,dst,matches=false,false,0
  for _,b in ipairs(windows()) do
    if same(v.src,b) then src=true end
    if same(v.dst,b) then dst=true end
    if b.id==v.dst.id then matches=matches+1 end
  end
  return src and dst and matches==1
end
local function contents(b,v)
  local total,match=0,nil
  for _,it in ipairs(b.c:getItems()) do
    if it:getId()==v.id and not it:isContainer() then
      local n=it:isStackable() and it:getCount() or 1
      total=total+n
      if n==v.n and it==v.item then match=it end
    end
  end
  return total,match
end
local function tick()
  local why=allowed()
  if why then return stop(why) end
  local v=job.q[job.index]
  if not verify(v) or fixed(v.id) then return stop("Recheck bags") end
  local from,it=contents(v.src,v)
  local into=contents(v.dst,v)
  if v.deadline then
    if from==v.from-v.n and into==v.into+v.n then
      if job.index==#job.q then return stop("Moved "..job.index) end
      job.index=job.index+1
    elseif now>=v.deadline then return stop("Move unconfirmed") end
    return
  end
  if not it or it~=v.item then return stop("Stack changed") end
  local dest=v.dst.c
  local slot=dest:getItemsCount()
  if slot>=dest:getCapacity() then return stop("Bag full") end
  local pos=dest:getSlotPosition(slot)
  if not pos or pos.x~=65535 or pos.y<64 then return stop("Invalid bag slot") end
  v.from,v.into,v.deadline=from,into,now+2000
  status:setText(job.index.." / "..#job.q)
  g_game.move(it,pos,v.n)
end
local function start()
  if job then return stop("Stopped") end
  if not preview or now>=preview.expires then return stop("Preview first") end
  local why=allowed()
  if why then return stop(why) end
  job,preview=preview,nil
  status:setText("Sorting")
end
local function run(f)
  if not pcall(f) then stop("Check bag API") end
end
UI.Button("Bag IDs",function()run(contentsReport)end)
UI.Button("Preview bags",function()run(plan)end)
UI.Button("Sort / Stop",function()run(start)end)
UI.Button("Protected IDs",function()edit()end)
for _,category in ipairs(categories) do
  local name=category
  UI.Button(name.." bag",function()edit(name)end)
end
macro(200,function()
  if job then run(tick)
  elseif preview and now>=preview.expires then stop("Preview expired") end
end)
-- Dashboard picker stores an explicit type ID. Never silently switch after a bag closes.
local selected
local function snapshot()
  local byId,keys={},{}
  for _,b in ipairs(windows()) do
    if byId[b.id] then byId[b.id].duplicate=true
    else
      byId[b.id]=b
      keys[#keys+1]=b.id
    end
  end
  table.sort(keys)
  return byId,keys
end
local function describeChoice()
  local bags,keys=snapshot()
  if #keys==0 then return "Open bags first" end
  if not selected then return "Pick bag ("..#keys.." types)" end
  local b=bags[selected]
  if not b then return selected.." closed | Next" end
  if b.duplicate then return selected.." duplicate | Next" end
  return b.c:getName():sub(1,16).." ["..selected.."] "..(b.c:getCapacity()-b.c:getItemsCount()).." free"
end
function B.controls(add)
  add(function()return status:getText() end)
  add(function()
    local ok,label=pcall(describeChoice)
    return ok and label or "Bag API unavailable"
  end,function()
    local _,keys=snapshot()
    local i=1
    while keys[i] and selected and keys[i]<=selected do i=i+1 end
    selected=keys[i] or keys[1]
  end,"Click to cycle through open destination bags. Choose a category below to edit its item IDs.")
  for _,category in ipairs(categories) do
    local name=category
    add(function()
      local row=ids(cfg.routes[name] or "")
      if not row or #row==0 then return name.." | Unassigned" end
      return name.." > "..row[1].." ("..(#row-1).." IDs)"
    end,function()
      if not selected then return status:setText("Pick bag first") end
      local b=snapshot()[selected]
      if not b or b.duplicate then return status:setText(b and "Duplicate bag ID" or "Bag closed") end
      edit(name,selected)
    end,"Assign this category to the selected bag. Save item IDs only. Clear the list to remove the rule.")
  end
  add("Bag IDs and contents",function()run(contentsReport)end)
  add("Protected IDs",B.editProtected)
  add("Preview bags",function()run(plan)end)
  add(function()return job and "Stop sorting" or "Sort preview" end,function()run(start)end)
  add(function()
    if job then return "Stack "..job.index.." of "..#job.q end
    if preview then return #preview.q.." stacks | "..math.max(0,math.ceil((preview.expires-now)/1000)).."s left" end
    return "No active preview"
  end)
end
Bags172=B
finish()
