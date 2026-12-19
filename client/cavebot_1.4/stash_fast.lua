-- Fast stash for open loot bags and a depot window.
if setDefaultTab then setDefaultTab("Main") end
local closeSection=HuntSection and HuntSection("Stash") or function()end
do
  UI.Separator()
  local chestID=28750
  local minGap,timeout=150,750 -- milliseconds
  local job
  function StashBusy172() return job~=nil end
  local label=UI.Label("Ready")
  local function stop(msg)
    job=nil
    label:setText(msg)
  end
  -- OT servers can remap IDs. Learned ammo and extra IDs always take precedence.
  local keep={}
  for _,id in ipairs({236,237,238,239,266,268,7876,7642,7643,23373,23374,23375,
    35901,35902,25757,25758}) do keep[id]=true end
  if UI.TextEdit then
    UI.Label("Extra keep IDs")
    UI.TextEdit(storage.stowKeep or "",function(_,s)
      stop("Ready")
      storage.stowKeep=s
    end)
  end
  local function eligible(it)
    local id=it:getId()
    if Bags172 and Bags172.protected(id) then return false end
    if keep[id] then return false end
    for _,set in pairs(storage.rpSets or {}) do
      if type(set)=="table" and tonumber(set.ammo)==id then return false end
    end
    for word in (storage.stowKeep or ""):gmatch("%d+") do
      if tonumber(word)==id then return false end
    end
    local empty=id==283 or id==284 or id==285
    for _,method in ipairs({"getName","getTooltip"}) do
      if it[method] then
        local name=(it[method](it) or ""):lower()
        if name:find("diamond arrow",1,true) or name:find("spectral bolt",1,true) then return false end
        if name:find("empty%s+potion%s+flask") or name:find("empty%s+potion%s+bottle") then
          empty=true
        elseif name:find("potion",1,true) and not empty then return false end
      end
    end
    return empty or it:isStackable()
  end
  local function destination(id)
    local found
    for _,c in pairs(g_game.getContainers()) do
      local name=c:getName():lower()
      if name:find("depot",1,true) or name:find("locker",1,true) then
        for _,it in ipairs(c:getItems()) do
          if it:getId()==id then
            if found then return nil,"Multiple chests" end
            found=it
          end
        end
      end
    end
    if not found then return nil,"Chest not found" end
    local p=found:getPosition()
    if not p or p.x~=65535 or p.y<64 then return nil,"Check chest slot" end
    return p
  end
  local function bag(c)
    if c.lootContainer then return false end
    local name=c:getName():lower()
    for _,word in ipairs({"quiver","depot","locker","inbox","corpse","dead ","stash","store "}) do
      if name:find(word,1,true) then return false end
    end
    local b,it=getBack(),c:getContainerItem()
    return name:find("backpack",1,true) or name:find("bag",1,true)
      or (b and it and b:getId()==it:getId())
  end
  local function start()
    if job then return stop("Stopped") end
    if Bags172 and Bags172.busy() then return stop("Sorting active") end
    if storage.bags172 and not Bags172 then return stop("Check organizer") end
    local id=chestID
    local dest,msg=destination(id)
    if not dest then return stop(msg) end
    local q={}
    for _,c in pairs(g_game.getContainers()) do
      if bag(c) then
        for i,it in ipairs(c:getItems()) do
          if it:getId()~=id and eligible(it) then
            q[#q+1]={c=c,i=i,id=it:getId(),n=it:getCount()}
          end
        end
      end
    end
    if #q==0 then return stop("No loot stacks") end
    job={id=id,d=dest,q=q,m=0,s=0}
    label:setText(#q.." stacks queued")
  end
  local function tick()
    local j=job
    if not j then return end
    if g_game.getAttackingCreature() then return stop("Combat stopped job") end
    local d,msg=destination(j.id)
    if not d then return stop(msg) end
    if d.y~=j.d.y or d.z~=j.d.z then return stop("Chest changed") end
    local a=j.pending
    if a then
      if now<j.wait then return end
      local live=false
      for _,c in pairs(g_game.getContainers()) do if c==a.c then live=true break end end
      if not live then return stop("Bag closed") end
      local total=0
      for _,it in ipairs(a.c:getItems()) do
        if it:getId()==a.id then total=total+it:getCount() end
      end
      if total>=a.before and now<j.deadline then return end
      if total<a.before then j.m=j.m+1 else j.s=j.s+1 end
      j.pending=nil
    end
    label:setText(j.m.." moved / "..j.s.." skipped")
    local v=table.remove(j.q)
    if not v then return stop("Done "..j.m.." / skip "..j.s) end
    local open=false
    for _,c in pairs(g_game.getContainers()) do if c==v.c then open=true end end
    if not open or not bag(v.c) then return stop("Bag closed") end
    local items=v.c:getItems()
    local it=items[v.i]
    if not it or it:getId()~=v.id or it:getCount()~=v.n or not eligible(it) then
      j.s=j.s+1
      return
    end
    v.before=0
    for _,x in ipairs(items) do
      if x:getId()==v.id then v.before=v.before+x:getCount() end
    end
    j.pending=v
    j.wait=now+minGap
    j.deadline=now+timeout
    g_game.move(it,d,it:isStackable() and v.n or 1)
  end
  local function safe(f)
    if not pcall then return f() end
    local ok,e=pcall(f)
    if not ok then stop("Stash error") print("Stash: "..tostring(e)) end
  end
  UI.Button("Stash All / Stop",function() safe(start) end)
  macro(50,function() if job then safe(tick) end end)
  UI.Separator()
end

closeSection()
