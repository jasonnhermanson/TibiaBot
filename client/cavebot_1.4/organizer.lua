-- Manual batches require preview. Automatic batches require a confirmed session.
setDefaultTab("Main")
local finish=HuntSection and HuntSection("Backpacks") or function()end
local cfg=storage.bags172 or {routes={},locked=""}
storage.bags172=cfg
local categories={"Potions","Ammo","Equipment","Products","Valuables","Gold"}
local routes,locked={},{}
local preview,job,watch
local staged={}
local function identity()
  local me=g_game.getLocalPlayer()
  return me and me.getName and me:getName()
end
local status=UI.Label("Preview first")
local function stop(text)
  job,preview,watch=nil,nil,nil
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
      if dest==storage.rareBag27 then return nil,"Rare+ bag reserved" end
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
function B.busy()return job~=nil or watch~=nil end
local function tier(it)
  local loot=TargetBot and TargetBot.Looting
  if loot and loot.visibleTier then return loot.visibleTier(it) end
end
local function route(it)
  if storage.rareBag27 and (tier(it) or 0)>=2 then
    return {bag=storage.rareBag27,name="Rare+"}
  end
  return routes[it:getId()]
end
local function fixed(id)
  if not valid or locked[id] or (FieldKit and FieldKit.keep and FieldKit.keep(id)) then return true end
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
  if job or watch then return status:setText("Stop sorting first") end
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
    if job or watch then return end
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
function B.summary()
  local me=g_game.getLocalPlayer()
  if not me then return "Offline" end
  local free,low,n=0,0,0
  for _,b in ipairs(windows()) do
    local slots=math.max(0,b.c:getCapacity()-b.c:getItemsCount())
    n=n+1 free=free+slots
    if slots<=2 then low=low+1 end
  end
  local cap=me.getFreeCapacity and tonumber(me:getFreeCapacity())
  local text=n==0 and "No open bags" or free..(free==1 and " free slot" or " free slots")
  if low>0 then text=text.." / "..low.." nearly full" end
  if cap then text=text.." / "..(cap<100 and "LOW " or "")..math.floor(cap).." cap" end
  return text
end
function B.rare(it) return (tier(it) or 0)>=2 end
function B.immovable(it) return fixed(it:getId()) or B.rare(it) end
function B.routed(it) return routes[it:getId()]~=nil end
function B.toolLocked(it)
  return job or watch or preview or (Shop175 and Shop175.busy()) or fixed(it:getId()) or B.rare(it)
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
  if OpenCards1914 and OpenCards1914(10,{title="Bag contents",lines=lines}) then return end
  UI.MultilineEditorWindow(table.concat(lines,"\n"),{title="Open bag IDs and contents",
    description="Bag IDs in brackets. Locked blocks sorting and stash. Keep blocks stash."},function()end)
end
local function plan(auto)
  if job or (watch and not auto) then return status:setText("Sorting active") end
  if not auto then stop("Preview first") end
  if not valid then return stop("Check rules") end
  if storage.rareBag27 and not (TargetBot and TargetBot.Looting and TargetBot.Looting.visibleTier) then
    return stop("Check Rare+ reader")
  end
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
      local r=route(it)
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
          q[#q+1]={src=b,dst=to,id=id,n=n,item=it,rule=r.name}
          space[to]=space[to]-1
        end
        if auto and reason and reason~="protected" then return stop("Stopped: "..reason) end
        lines[#lines+1]=(reason and "Skip ("..reason..") " or "Move ")..n.." x "..id.."  "..describe(b).." -> "..r.name.." ["..r.bag.."]"
      end
    end
  end
  if auto then
    if #q>0 then job={q=q,index=1,owner=watch.owner}
    else status:setText("Watching bags") end
    return
  end
  if #q>0 then preview={q=q,index=1,expires=now+60000,owner=identity()} end
  status:setText(#q.." stacks ready")
  if OpenCards1914 and OpenCards1914(10,{title="Bag preview / "..#q.." moves",lines=lines}) then return end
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
  if job.owner~=identity() then return stop("Character changed") end
  local v=job.q[job.index]
  if not verify(v) or fixed(v.id) then return stop("Recheck bags") end
  local from,it=contents(v.src,v)
  local into=contents(v.dst,v)
  if v.deadline then
    if from==v.from-v.n and into==v.into+v.n then
      if job.index==#job.q then
        if watch then status:setText("Sorted "..job.index) job=nil return end
        return stop("Moved "..job.index)
      end
      job.index=job.index+1
    elseif now>=v.deadline then return stop("Move unconfirmed") end
    return
  end
  if not it or it~=v.item then return stop("Stack changed") end
  local rule=route(it)
  if not rule or rule.name~=v.rule or rule.bag~=v.dst.id then return stop("Routing changed") end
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
  if job or watch then return stop("Stopped") end
  if not preview or now>=preview.expires then return stop("Preview first") end
  local why=allowed()
  if why then return stop(why) end
  job,preview=preview,nil
  status:setText("Sorting")
end
-- Session only. Never acquire newly opened bags or follow a changed page.
local function unchanged(approved)
  local current=windows()
  if #approved~=#current then return false end
  for _,a in ipairs(approved) do
    local ok=false
    for _,b in ipairs(current) do if same(a,b) then ok=true break end end
    if not ok then return false end
  end
  return true
end
local function arm(bags,owner)
  local why=allowed()
  if why then return stop(why) end
  if not owner or owner=="" or owner~=identity() or not unchanged(bags) then return stop("Recheck character and bags") end
  if #bags<2 or not valid or not (next(routes) or storage.rareBag27) then return stop("Need bags and rules") end
  local seen={}
  for _,b in ipairs(bags) do
    if seen[b.id] then return stop("Duplicate bag ID") end
    seen[b.id]=true
  end
  if storage.rareBag27 and not seen[storage.rareBag27] then return stop("Open Rare+ bag") end
  for _,r in pairs(routes) do if not seen[r.bag] then return stop("Open assigned bags") end end
  preview=nil
  watch={bags=bags,owner=owner,next=now}
  status:setText("Watching bags")
end
local indicator=UI.Label("Bag space")
local checkAt=0
local function monitor()
  if now>=checkAt then
    checkAt=now+2000
    local ok,line=pcall(B.summary)
    indicator:setText(ok and line or "Bag space unavailable")
    if indicator.setColor then
      indicator:setColor(ok and (line:find("nearly full") or line:find("LOW")) and "#ffae88" or "#8edac8")
    end
  end
  if watch then
    local why=allowed()
    if why then return stop(why) end
    if watch.owner~=identity() or not unchanged(watch.bags) then return stop("Bags or character changed") end
    if not job and now>=watch.next then
      watch.next=now+2000
      plan(true)
    end
  end
  if job then tick()
  elseif preview and now>=preview.expires then stop("Preview expired") end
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
UI.Button("Stop auto sort",function()stop("Stopped")end)
if UI.Container then
  pcall(function()
    UI.Label("Stage item IDs for rules")
    local tray=UI.Container(function(_,items)
      staged={}
      for _,it in ipairs(items or {}) do
        local id=tonumber(it.id)
        if id and id>=1 and id<=65535 then staged[id]=true end
      end
    end,true)
    tray:setHeight(35)
  end)
end
macro(200,function()run(monitor)end)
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
  add(function()return (job or watch) and "Stop sorting" or "Sort preview" end,function()run(start)end)
  add(function()
    if job then return "Stack "..job.index.." of "..#job.q end
    if preview then return #preview.q.." stacks | "..math.max(0,math.ceil((preview.expires-now)/1000)).."s left" end
    return "No active preview"
  end)
end
-- Explicit selection. Rules persist by type, so identical open bags are ambiguous.
local choice
function B.resetPicker()
  choice=nil
end
function B.browser(add,change,columns,keypad)
  local bags,order=snapshot()
  local function pick(nextChoice,msg)
    choice=nextChoice
    change(msg)
  end
  local function home()pick(nil)end
  local function commit(name,items,id)
    if job or watch then return change("Stop sorting first") end
    if id then
      local bag=snapshot()[id]
      if not bag or bag.duplicate then return pick(nil,"Bag closed or duplicate. Select again.") end
      if #items==0 then return change("Choose at least one item first.") end
    end
    local nextCfg={locked=cfg.locked,routes={}}
    for _,cat in ipairs(categories)do nextCfg.routes[cat]=cfg.routes[cat] end
    nextCfg.routes[name]=id and (id..","..table.concat(items,",")) or ""
    local ok,why=apply(nextCfg)
    if not ok then return change(why) end
    stop(id and "Rule saved" or "Rule removed")
    pick(nil,name..(id and " saved. Preview before sorting." or " removed."))
  end
  local function bagRows(category)
    if #order==0 then add("Open a backpack first") return end
    for _,key in ipairs(order)do
      local id=key
      local b=bags[id]
      local function selectBag()
        if b.duplicate then return change("Close all but one bag with ID "..id..".") end
        pick({id=id,category=category})
      end
      add(b.c:getName():sub(1,20).."  #"..id,selectBag,describe(b))
      local slots=b.c:getCapacity()-b.c:getItemsCount()
      add(b.duplicate and "Duplicate ID" or slots..(slots==1 and " free slot" or " free slots"))
      if columns==3 then add(b.duplicate and "Resolve duplicate" or "Select this bag",selectBag) end
    end
  end
  local function rareDestination(id)
    if job or watch then return change("Stop sorting first") end
    if id then
      local dest=snapshot()[id]
      if not dest or dest.duplicate then return pick(nil,"Select a unique bag.") end
      for _,r in pairs(routes) do if r.bag==id then return change("Bag ID reused") end end
      if not (TargetBot and TargetBot.Looting and TargetBot.Looting.visibleTier) then return change("Update TargetBot looting first.") end
    end
    storage.rareBag27=id
    stop("Saved")
    pick(nil,id and "Rare+ bag saved. Preview moves first." or "Rare+ rule cleared.")
  end
  local function categoryRows(id)
    for _,key in ipairs(categories)do
      local cat=key
      local data=ids(cfg.routes[cat] or "") or {}
      local function selectCat()pick({id=id,category=cat})end
      add(cat,selectCat)
      add(data[1] and ("Bag #"..data[1].." / "..(#data-1)..(#data==2 and " item" or " items")) or "Unassigned",selectCat)
      if columns==3 then
        if data[1] then add("Remove rule",function()pick({remove=cat})end)
        else add(id and "Assign here" or "Choose bag",selectCat) end
      end
    end
    add("Rare+",function()pick({category="Rare+",id=id})end)
    add(storage.rareBag27 and ("Bag #"..storage.rareBag27) or "Unassigned")
    if columns==3 then add(id and "Assign here" or "Choose bag",function()pick({category="Rare+",id=id})end) end
  end
  if not choice then
    add(function()return watch and "Auto sort ON" or "Auto sort OFF" end,function()
      if watch then stop("Stopped") return home() end
      if job or watch then return change("Stop sorting first") end
      pick({confirm=windows(),owner=identity(),rules=cfg,rare=storage.rareBag27})
    end,"Review the open bags and rules. Paused hunting only.")
    add("View items",function()pick({view=true})end)
    if columns==3 then add("  INVENTORY") end
    add("  OPEN BAGS  ("..#order..")")
    add("Refresh bags",home)
    if columns==3 then add(function()return status:getText()end)end
    bagRows()
    add("  SORT RULES")
    add("Preview moves",function()run(plan)end)
    if columns==3 then add(function()return (job or watch) and "Stop sorting" or "Sort preview" end,function()run(start)end)end
    categoryRows()
    if columns==2 then add(function()return (job or watch) and "Stop sorting" or "Sort preview" end,function()run(start)end) add(function()return status:getText()end)end
    add("Protected IDs",B.editProtected)
    add("Bag contents",function()run(contentsReport)end)
    if storage.rareBag27 then add("Remove Rare+",function()pick({category="Rare+",clear=true})end) end
    if columns==2 then
      for _,cat in ipairs(categories)do
        local name=cat
        if (cfg.routes[name] or "")~="" then add("Remove "..name,function()pick({remove=name})end)end
      end
    end
    return "Backpacks","Select an open bag, then a category. Open other bags separately and refresh."
  end
  local state=choice
  if state.confirm then
    add("Cancel",home)
    add("Start auto sort",function()
      if job or watch then return home() end
      if state.rules~=cfg or state.rare~=storage.rareBag27 then return pick(nil,"Rules changed. Review again.") end
      arm(state.confirm,state.owner)
      pick(nil,status:getText())
    end)
    if columns==3 then add("  SESSION ONLY") end
    for _,b in ipairs(state.confirm) do
      add(describe(b))
      add(b.c:getItemsCount().." / "..b.c:getCapacity().." slots")
      if columns==3 then add("Open bag") end
    end
    for _,cat in ipairs(categories) do
      local row=ids(cfg.routes[cat] or "") or {}
      if row[1] then
        add(cat) add("To #"..row[1],nil,cfg.routes[cat])
        if columns==3 then add((#row-1).." IDs",nil,cfg.routes[cat]) end
      end
    end
    if storage.rareBag27 then add("Rare+") add("To #"..storage.rareBag27) end
    return "Confirm your bags","All listed bags can supply items. Close ground or depot bags. Combat stops sorting."
  end
  if state.view then
    add("All bags",home) add("Refresh items",function()change(nil,true)end)
    if columns==3 then add("  CONTENTS") end
    for _,b in ipairs(windows()) do
      add(describe(b),nil,describe(b),b.id)
      add(b.c:getItemsCount().." / "..b.c:getCapacity().." slots")
      if columns==3 then add((b.c:getCapacity()-b.c:getItemsCount()).." free") end
      for _,it in ipairs(b.c:getItems()) do
        local id=it:getId()
        local count=it:isStackable() and it:getCount() or 1
        local r=route(it)
        local name=it.getName and it:getName() or ""
        local mark=it:isContainer() and "Container" or fixed(id) and "Locked" or r and (r.name.." > "..r.bag) or "Unassigned"
        add(count.." x #"..id,nil,name.." / "..mark,id)
        if columns==3 then add(name~="" and name or "Item #"..id) end
        add(mark)
      end
    end
    return "Visible items","Snapshot of open bags. Refresh after moving items. Locked IDs stay in place."
  end
  if state.category=="Rare+" and (state.id or state.clear) then
    add("Cancel",home)
    add(state.clear and "Confirm removal" or "Save Rare+ bag",function()rareDestination(state.id)end)
    return state.clear and "Remove Rare+?" or "Rare+ to #"..state.id,"Visible Rare or higher takes priority over ID rules. Locked items stay put."
  end
  if state.remove then
    add("Cancel",home)
    add("Confirm removal",function()commit(state.remove,{})end)
    return "Remove "..state.remove.."?", "This removes the rule only. No items will move."
  end
  local bag=bags[state.id]
  if state.id and (not bag or bag.duplicate) then
    add("Refresh bags",home)
    return "Bag unavailable","Select a unique open bag."
  end
  if not state.category then
    add("All bags",home) add("  CHOOSE CATEGORY")
    if columns==3 then add("#"..state.id)end
    categoryRows(state.id)
    return describe(bag),"Select which items belong in this bag."
  end
  if not bag then
    add("All bags",home) add("  DESTINATION")
    if columns==3 then add(state.category)end
    bagRows(state.category)
    return state.category,"Choose a destination. Duplicate IDs cannot be used."
  end
  local counts,names,all={},{},{}
  for _,b in ipairs(windows())do
    for _,item in ipairs(b.c:getItems())do
      if not item:isContainer() then
        local id=item:getId()
        counts[id]=(counts[id] or 0)+(item:isStackable() and item:getCount() or 1)
        names[id]=item.getName and item:getName() or ""
        all[id]=true
      end
    end
  end
  if not state.ids then
    state.ids={}
    local saved=ids(cfg.routes[state.category] or "") or {}
    for i=2,#saved do state.ids[saved[i]]=true end
  end
  local chosen,options={},{}
  for id in pairs(state.ids)do chosen[#chosen+1]=id all[id]=true end
  for id in pairs(all)do options[#options+1]=id end
  table.sort(options) table.sort(chosen)
  add("Cancel",home)
  add("Save rule ("..#chosen..")",function()commit(state.category,chosen,state.id)end)
  if columns==3 then add("  SELECT ITEMS") end
  local function manual()
    keypad("Item ID",function(value)
      local id=tonumber(value)
      if not id or id<1 or id>65535 then return change("Check the item ID.") end
      state.ids[id]=true change()
    end)
  end
  add("Add by ID",manual)
  if state.category=="Gold" then
    add("Add coin IDs",function()
      for _,id in ipairs({3031,3035,3043}) do state.ids[id]=true end
      change()
    end,"Gold, platinum and crystal coins. Check IDs before saving.")
  end
  if next(staged) then add("Add staged IDs",function()
    for id in pairs(staged) do state.ids[id]=true end
    change()
  end) end
  for _,key in ipairs(options)do
    local id=key
    local name=names[id] or ""
    add((state.ids[id] and "[x] " or "")..(name~="" and name:sub(1,15).." " or "").."#"..id,function()
      state.ids[id]=not state.ids[id] or nil
      change(nil,true)
    end,"Item "..id.." / "..(counts[id] or 0).." visible"..(fixed(id) and " / protected" or ""),id)
  end
  return state.category.."  >  "..describe(bag),"Check items from any open bag. Save rule keeps your choices. Preview before sorting."
end

Bags172=B
finish()
