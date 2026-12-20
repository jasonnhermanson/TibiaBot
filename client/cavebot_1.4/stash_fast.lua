-- Fast stash for open loot bags and a depot window.
if setDefaultTab then setDefaultTab("Main") end
local closeSection=HuntSection and HuntSection("Stash") or function()end
do
  UI.Separator()
  local chestID=28750
  local minGap,timeout=150,750 -- milliseconds
  local cfg=storage.deposits173 or {text="",listed=false}
  storage.deposits173=cfg
  local function parse(text)
    if type(text)~="string" or #text>4096 then return nil,"Check rules" end
    local rules,n={},0
    for line in text:gmatch("[^\r\n]+") do
      if line:find("%S") then
        n=n+1
        local id,reserve,to=line:match("^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%w+)%s*$")
        id,reserve=tonumber(id),tonumber(reserve)
        if not id or id<1 or id>65535 or id==chestID or reserve>1000000 or rules[id] or n>128 then
          return nil,"Check rule "..n
        end
        local box
        if to:lower()~="stash" then
          box=to:match("^%d+$") and tonumber(to)
          if not box or box<1 or box>65535 or box==chestID then return nil,"Check box "..n end
        end
        rules[id]={reserve=reserve,box=box}
      end
    end
    return rules
  end
  local rules=parse(cfg.text)
  local report={"No deposits yet"}
  local job
  function StashBusy172() return job~=nil end
  local label=UI.Label("Ready")
  local function stop(msg)
    if job then
      if job.pending then report[#report+1]="Unconfirmed ID "..job.pending.id end
      report[#report+1]=msg.." | "..job.units.." units observed, "..#job.q.." remaining"
    end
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
  local function eligible(it,box,stash)
    local id=it:getId()
    if id==chestID or (it.isContainer and it:isContainer()) then return false end
    if Bags172 and Bags172.protected(id,stash) then return false end
    if keep[id] then return false end
    for _,set in pairs(storage.rpSets or {}) do
      if type(set)=="table" and (tonumber(set.ammo)==id or tonumber(set.weapon)==id) then return false end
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
    return box or empty or it:isStackable()
  end
  function StashSaleAllowed(id)
    if not rules or (rules[id] and rules[id].reserve>0) then return false end
    for _,c in pairs(g_game.getContainers()) do
      for _,it in ipairs(c:getItems()) do
        if it:getId()==id and not eligible(it) then return false end
      end
    end
    return true
  end
  local function destination(id)
    local found,owner
    for _,c in pairs(g_game.getContainers()) do
      local name=c:getName():lower()
      if name:find("depot",1,true) or name:find("locker",1,true) then
        for _,it in ipairs(c:getItems()) do
          if it:getId()==id then
            if found then return nil,"Multiple chests" end
            found,owner=it,c
          end
        end
      end
    end
    if not found then return nil,"Chest not found" end
    local p=found:getPosition()
    if not p or p.x~=65535 or p.y<64 then return nil,"Check chest slot" end
    return p,nil,owner
  end
  local function bag(c)
    if c.lootContainer then return false end
    local name=c:getName():lower()
    for _,word in ipairs({"quiver","depot","locker","inbox","corpse","dead ","slain ","reward chest","stash","store "}) do
      if name:find(word,1,true) then return false end
    end
    local b,it=getBack(),c:getContainerItem()
    return name:find("backpack",1,true) or name:find("bag",1,true)
      or (b and it and b:getId()==it:getId())
  end
  local function quantity(it)
    return it:isStackable() and it:getCount() or 1
  end
  local function total(c,id)
    local n=0
    for _,it in ipairs(c:getItems()) do
      if it:getId()==id then n=n+quantity(it) end
    end
    return n
  end
  local function page(c) return c.getFirstIndex and c:getFirstIndex() or 0 end
  local function boxId(c)
    local name=c:getName():lower()
    if c.lootContainer or not name:find("depot",1,true) or name:find("locker",1,true) then return end
    local it=c:getContainerItem()
    if it and it:getId()~=chestID then return it:getId() end
  end
  local function locate(id)
    local found
    for _,c in pairs(g_game.getContainers()) do
      if boxId(c)==id then
        if found then return nil,"Duplicate box" end
        found=c
      end
    end
    if not found then return nil,"Open box "..id end
    return found
  end
  local function describe(v)
    return v.n.." x "..v.id.." -> "..(v.box or "stash")
  end
  local function plan()
    if Shop175 and Shop175.busy() then return nil,"Trade active" end
    if not rules then return nil,"Invalid rules" end
    if Bags172 and Bags172.busy() then return nil,"Sorting active" end
    if storage.bags172 and not Bags172 then return nil,"Check organizer" end
    local tracker=Collections18 and Collections18.stashOwner and Collections18
    local owner=tracker and tracker.stashOwner()
    if tracker and not owner then return nil,"Character unavailable" end
    local j={q={},sources={},m=0,s=0,units=0,tracker=tracker,character=owner}
    local lines,remaining,slots={}, {},{}
    local chestError
    j.d,chestError,j.owner=destination(chestID)
    for _,c in pairs(g_game.getContainers()) do
      local bid=boxId(c)
      if bid then lines[#lines+1]=c:getName().." ID "..bid end
      if bag(c) and not j.sources[c] then
        j.sources[c]=page(c)
        for i,it in ipairs(c:getItems()) do
          local id=it:getId()
          local rule=rules[id]
          if (rule or not cfg.listed) and eligible(it,rule and rule.box,owner and not (rule and rule.box)) then
            local n=quantity(it)
            local hold=math.min(n,remaining[id] or (rule and rule.reserve or 0))
            remaining[id]=(remaining[id] or (rule and rule.reserve or 0))-hold
            if hold>0 then lines[#lines+1]="Keep "..hold.." x "..id end
            if n>hold then
              local v={c=c,i=i,item=it,id=id,n=n-hold,original=n,box=rule and rule.box,reserve=rule and rule.reserve or 0}
              local reason
              if v.box then
                v.dest,reason=locate(v.box)
                if v.dest then
                  local b=v.dest
                  slots[b]=slots[b] or (b:getCapacity()-b:getItemsCount())
                  if slots[b]<=0 then reason="Box full" else slots[b]=slots[b]-1 end
                  v.page=page(b)
                end
              else
                reason=chestError
              end
              if reason then
                j.s=j.s+1
                j.error=reason
                lines[#lines+1]="Skip "..describe(v).." ("..reason..")"
              else
                j.q[#j.q+1]=v
                lines[#lines+1]="Plan "..describe(v)
              end
            end
          elseif rule then lines[#lines+1]="Protected or ineligible "..id end
        end
      end
    end
    return j,nil,lines
  end
  local function start()
    if job then return stop("Stopped") end
    local j,msg,lines=plan()
    if not j then return stop(msg) end
    report=lines
    if #j.q==0 then
      report[#report+1]=j.error or "No loot stacks"
      return stop(j.error or "No loot stacks")
    end
    job=j
    label:setText(#j.q.." stacks queued")
  end
  local function skip(j,v,why)
    j.s=j.s+1
    report[#report+1]="Skipped "..describe(v).." ("..why..")"
  end
  local function tick()
    local j=job
    if j.tracker and j.tracker.stashOwner()~=j.character then return stop("Character changed") end
    if g_game.getAttackingCreature() then return stop("Combat stopped job") end
    if j.pending and now<j.wait then return end
    local live={}
    for _,c in pairs(g_game.getContainers()) do live[c]=true end
    for c,p in pairs(j.sources) do
      if not live[c] or not bag(c) or page(c)~=p then return stop("Bag changed") end
    end
    local a=j.pending
    if a then
      if a.box and (locate(a.box)~=a.dest or page(a.dest)~=a.page) then return stop("Box changed") end
      local delta=a.before-total(a.c,a.id)
      local gain=a.box and total(a.dest,a.id)-a.into or 0
      if delta==a.n and (not a.box or gain==a.n) then
        if not a.box and j.tracker then
          local d,_,locker=destination(chestID)
          if not d or locker~=j.owner or d.y~=j.d.y or d.z~=j.d.z then return stop("Chest changed") end
          local left=a.visible
          for c in pairs(j.sources) do left=left-total(c,a.id) end
          if left~=a.n then return stop("Bag totals changed") end
          if not j.tracker.recordDeposit(j.character,a.id,a.n) then return stop("Check stash counts") end
          report[#report+1]="Stash estimate +"..a.n.." for ID "..a.id
        end
        j.m=j.m+1
        j.units=j.units+a.n
        report[#report+1]=(a.box and "Verified " or "Left bag ")..describe(a)
      elseif now<j.deadline then return
      elseif delta==0 and gain==0 then skip(j,a,"unconfirmed")
      else return stop("Count mismatch") end
      j.pending=nil
    end
    label:setText(j.m.." moved / "..j.s.." skipped")
    -- Reverse slot order avoids shifting indices when stacks disappear.
    local v=table.remove(j.q)
    if not v then return stop("Done "..j.m.." / skip "..j.s) end
    local it=v.c:getItems()[v.i]
    if not it or (v.box and it~=v.item) or it:getId()~=v.id or quantity(it)~=v.original or not eligible(it,v.box,j.character and not v.box) then
      return skip(j,v,"changed or locked")
    end
    if v.reserve>0 or (j.tracker and not v.box) then
      local visible=0
      for c in pairs(j.sources) do visible=visible+total(c,v.id) end
      v.visible=visible
      if visible-v.n<v.reserve then return skip(j,v,"reserve") end
    end
    local pos
    if v.box then
      local dest=locate(v.box)
      if dest~=v.dest or page(dest)~=v.page then return stop("Box changed") end
      local slot=dest:getItemsCount()
      if slot>=dest:getCapacity() then return skip(j,v,"full") end
      pos=dest:getSlotPosition(slot)
      v.into=total(dest,v.id)
    else
      local d,msg,owner=destination(chestID)
      if not d then return stop(msg) end
      if owner~=j.owner or d.y~=j.d.y or d.z~=j.d.z then return stop("Chest changed") end
      pos=d
    end
    if not pos or pos.x~=65535 or pos.y<64 then return stop("Invalid slot") end
    v.before=total(v.c,v.id)
    j.pending=v
    j.wait=now+minGap
    j.deadline=now+timeout
    g_game.move(it,pos,v.n)
  end
  local function safe(f)
    local ok,e=pcall(f)
    if not ok then stop("Stash error") print("Stash: "..tostring(e)) end
  end
  local mode=UI.Label("")
  local function refresh() mode:setText(cfg.listed and "Listed IDs only" or "All eligible") end
  refresh()
  UI.Button("Deposit mode",function()
    if job then return label:setText("Stop stash first") end
    cfg.listed=not cfg.listed
    refresh()
  end)
  UI.Button("Deposit rules",function()
    UI.MultilineEditorWindow(cfg.text,{title="Deposit rules",description="Item ID,keep,stash or depot box ID. One per line."},function(text)
      if job then return label:setText("Stop stash first") end
      local parsed,msg=parse(text)
      if not parsed then return label:setText(msg) end
      rules,cfg.text=parsed,text
      label:setText("Rules saved")
    end)
  end)
  local function show(title,lines)
    UI.MultilineEditorWindow(table.concat(lines,"\n"),{title=title,description="Snapshot only. Edits discarded."},function()end)
  end
  UI.Button("Preview deposits",function()safe(function()
    if job then return label:setText("Stop stash first") end
    local j,msg,lines=plan()
    if not j then return stop(msg) end
    show("Preview: "..#j.q.." stacks",lines)
  end)end)
  UI.Button("Deposit report",function()show("Last run",report)end)
  UI.Button("Stash All / Stop",function() safe(start) end)
  macro(50,function() if job then safe(tick) end end)
  UI.Separator()
end
closeSection()
