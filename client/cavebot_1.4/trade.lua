-- Per-client shop orders. Automatic routes can only run buy plans.
setDefaultTab("Main")
local finish=HuntSection("NPC trade")
local cfg=storage.shop175 or {orders="",budget=0,npc=""}
storage.shop175=cfg
local T={}
Shop175=T
local status=UI.Label("No trade queued")
local limit=UI.Label("")
local preview,job,route
local log={"No trades yet"}
local arm
local lastFailure
local lastNote="Ready to configure"
local function note(s) lastNote=s status:setText(s) end
local function owner()
  local me=g_game.getLocalPlayer()
  return me and me.getName and me:getName()
end
function T.armed() return route~=nil end
function T.busy() return job~=nil or (route and (route.wait~=nil or route.visit~=nil)) end
local function paint()
  limit:setText("Budget "..(route and route.left or cfg.budget))
  if arm then
    arm:setText(route and "Restock ON" or "Restock OFF")
    if arm.setColor then arm:setColor(route and "#77ff99" or "#ff8585") end
  end
end
local function stop(reason)
  if job and job.pending then log[#log+1]="Unconfirmed request for "..job.pending.id end
  if job or route then log[#log+1]=reason end
  if route then
    lastFailure=reason
    if route.visit then Depot28.cancel() end
  end
  preview,job,route=nil,nil,nil
  paint()
  note(reason)
end
local function parse(text)
  if type(text)~="string" or #text>2048 then return nil,"Check orders" end
  local rows,seen={},{}
  for line in text:gmatch("[^\r\n]+") do
    if line:find("%S") then
      local side,id,n,price=line:lower():match("^%s*(%a+)%s*,%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*$")
      id,n,price=tonumber(id),tonumber(n),tonumber(price)
      if (side~="buy" and side~="sell") or id<1 or id>65535 or seen[id] or n>10000
         or (side=="buy" and n==0) or price<1 or price>100000000 or #rows>=24 then
        return nil,"Check row "..(#rows+1)
      end
      seen[id]=true
      rows[#rows+1]={side=side,id=id,n=n,price=price}
    end
  end
  return rows
end
-- Local order editor. The existing preview and confirmation own all transactions.
function T.cards(card,fields)
  local original=cfg.orders
  local rows,err=parse(original)
  local function locked()
    if job or route then return "Stop the trade or disarm first." end
    if original~=cfg.orders then return "Orders changed. Reopen the shop." end
  end
  local function update(side,id,quantity,price,previous)
    local problem=locked()
    if problem then return problem end
    local lines={}
    for _,r in ipairs(rows)do
      if r.id~=previous then lines[#lines+1]=table.concat({r.side,r.id,r.n,r.price},",") end
    end
    if side then
      for _,v in ipairs({id,quantity,price})do
        if not v:match("^%d+$") then return "Enter whole numbers in all three boxes." end
      end
      lines[#lines+1]=table.concat({side,id,quantity,price},",")
    end
    local value=table.concat(lines,"\n")
    local valid=parse(value)
    if not valid then return "Check ID, quantity and price. Only one order per ID." end
    preview=nil cfg.orders=value note(#valid..(#valid==1 and " order saved" or " orders saved"))
  end
  card("limits","Shop settings","Budget "..cfg.budget,"Edit limits",0,
    "Pause hunting and open carried bags. Zero budget disables buys. Use Inventory to preview and confirm orders.",
    fields("Spend limit",cfg.budget,"Merchant",cfg.npc),"Save",function(a)
      local problem=locked()
      if problem then return problem end
      if not a[1]:match("^%d+$") or tonumber(a[1])>1000000000 or #a[2]>64 or a[2]:find("%c") then return "Check budget and merchant." end
      cfg.budget=tonumber(a[1]) cfg.npc=a[2] preview=nil paint() note("Limits saved")
    end)
  if not rows then card("invalid","Check orders",err,"Read only",0,"Repair invalid orders in the original list editor.") return end
  local function order(side,r)
    local buy=side=="buy"
    local id=r and r.id
    local row=card(id or side,id and (side.." #"..id) or "New "..side,
      r and (r.n.." @ "..r.price) or "Create order",buy and "Buy" or "Sell",0,
      buy and "Buy up to the target quantity at or below the maximum unit price. Saving only updates the plan." or
      "Keep this many. Sell extra units at or above the minimum price. Saving only updates the plan.",
      fields("Item ID",id or "",buy and "Target" or "Keep",r and r.n or "",buy and "Max per item" or "Min per item",r and r.price or ""),
      "Save order",function(a)return update(side,a[1],a[2],a[3],id)end,
      id and "Remove" or nil,function()return update(nil,nil,nil,nil,id)end)
    row.itemId=id
  end
  order("buy") order("sell")
  for _,r in ipairs(rows)do order(r.side,r) end
  card("route","Restocking","Route guide","Manual setup",0,
    "TBHunt > hunt > restock check > jump TBHunt > TBShop > merchant > restock buy > return > jump TBHunt. Arm only after checking the route.")
end
local function snapshot(auto)
  if g_game.getAttackingCreature() then return nil,"In combat" end
  if auto then
    if HuntPaused or not CaveBot.isOn() then return nil,"Route stopped" end
  elseif CaveBot.isOn() or TargetBot.isOn() then return nil,"Pause hunt first" end
  if not Bags172 or not StashBusy172 or Bags172.busy() or StashBusy172() then return nil,"Check bags" end
  Inventory17.refresh()
  local s=Inventory17.snapshot()
  if not s or not s.equipment or s.bags==0 then return nil,"Open carried bags" end
  if s.skipped>0 then return nil,"Close extra windows" end
  return s
end
local function offers(side)
  if not NPC or not NPC.isTrading or not NPC.isTrading() then return nil,"Open NPC trade" end
  local read=side=="buy" and NPC.getBuyItems or nil
  if side=="sell" then read=NPC.getSellItems end
  if not read or not NPC[side] then return nil,"No "..side.." API" end
  local list={}
  for _,entry in ipairs(read()) do
    local id=tonumber(entry.id)
    if id then
      if list[id]~=nil then list[id]=false else list[id]=entry end
    end
  end
  return list
end
local function canSell(id,row,offer)
  if not row or row.equipped>0 or row.quiver>0 or not row.tradeStack then return false end
  if Bags172.protected(id) or not StashSaleAllowed or not StashSaleAllowed(id) then return false end
  if Supply17 and Supply17.tracked and Supply17.tracked(id) then return false end
  if not NPC.getSellQuantity or NPC.getSellQuantity(offer.item or id)~=row.bags then return false end
  return true
end
local function make(side,auto,budget)
  local rules,err=parse(cfg.orders)
  if not rules then return nil,err end
  local s,why=snapshot(auto)
  if not s then return nil,why end
  local list,msg=offers(side)
  if not list then return nil,msg end
  local p={side=side,auto=auto,revision=s.revision,queue={},index=1,total=0,lines={},expires=now+30000}
  local buy=side=="buy"
  for _,r in ipairs(rules) do
    if r.side==side then
      local row=s.items[r.id]
      local have=row and row.total or 0
      local n=buy and r.n-have or have-r.n
      if n>0 then
        local offer=list[r.id]
        local price=offer and tonumber(offer.price)
        local reason
        if not price or price<=0 or price~=math.floor(price) then reason="missing or ambiguous offer"
        elseif (buy and price>r.price) or (not buy and price<r.price) then reason="price limit"
        elseif not buy and not canSell(r.id,row,offer) then reason="protected or unverifiable" end
        if reason then
          if auto then return nil,"Check ID "..r.id end
          p.lines[#p.lines+1]="Skip "..r.id.." ("..reason..")"
        else
          p.total=p.total+n*price
          p.lines[#p.lines+1]=side.." "..n.." x "..r.id.." "..(offer.name or "").." @ "..price.." = "..n*price
          p.queue[#p.queue+1]={id=r.id,remaining=n,expected=have,price=price}
        end
      end
    end
  end
  p.lines[#p.lines+1]="Total "..p.total
  if buy and p.total>budget then return nil,"Over budget" end
  return p
end
local function show(title,lines)
  if OpenCards1914 and #lines>0 then
    local copy={}
    for i,line in ipairs(lines)do copy[i]=line end
    if title:match("^Preview ") and copy[#copy]:match("^Total ") then
      local total=table.remove(copy)
      table.insert(copy,1,total)
    end
    if OpenCards1914(10,{title=title,lines=copy,shop=true}) then return end
  end
  UI.MultilineEditorWindow(table.concat(lines,"\n"),{title=title,description="Review only. Edits discarded."},function()end)
end
local function review(side)
  if job or route then return note("Stop or disarm") end
  preview=nil
  local p,err=make(side,false,cfg.budget)
  if not p then return note(err) end
  if #p.queue>0 then preview=p end
  note(preview and (side.." "..p.total) or "Nothing to trade")
  show("Preview "..side,p.lines)
end
local function begin(p)
  job,preview=p,nil
  log=p.lines
  note("Checking offers")
end
local layout
local function tick()
  local j=job
  if not j then return end
  if j.auto and (not route or not T.near()) then return stop("Check merchant") end
  if j.auto and owner()~=route.owner then return stop("Character changed") end
  if j.auto and layout()~=route.path then return stop("Route changed") end
  local s,err=snapshot(j.auto)
  if not s or s.revision~=j.revision then return stop(err or "Bags changed") end
  local v=j.queue[j.index]
  local row=s.items[v.id]
  local have=row and row.total or 0
  local buy=j.side=="buy"
  if j.pending then
    local change=(have-v.expected)*(buy and 1 or -1)
    if change==0 and now<j.deadline then return end
    if change~=v.batch then return stop("Check inventory") end
    log[#log+1]="Observed "..change.." x "..v.id
    v.expected,v.remaining=have,v.remaining-change
    j.pending=nil
    if v.remaining==0 then j.index=j.index+1 end
    if j.index>#j.queue then
      job=nil
      note("Trade complete")
      log[#log+1]="Inventory changes confirmed"
      if j.auto then route.done=true end
    end
    return
  end
  if have~=v.expected then return stop("Count changed") end
  local list,why=offers(j.side)
  if not list then return stop(why) end
  local offer=list[v.id]
  if not offer or tonumber(offer.price)~=v.price then return stop("Offer changed") end
  if not buy and not canSell(v.id,row,offer) then return stop("Sale blocked") end
  v.batch=math.min(100,v.remaining)
  j.pending,j.deadline=v,now+3000
  note(j.side.." "..v.batch.." x "..v.id)
  if buy then
    if j.auto then route.left=route.left-v.batch*v.price paint() end
    NPC.buy(v.id,v.batch,false,false)
  else NPC.sell(v.id,v.batch,true) end
end
local function safe(f)
  local ok=pcall(f)
  if not ok then stop("Check trade API") end
end
local function edit(title,initial,desc,save)
  if job or route then return note("Stop or disarm") end
  preview=nil
  UI.MultilineEditorWindow(initial,{title=title,description=desc},function(text)
    if job or route then return end
    preview=nil
    save(text)
  end)
end
UI.Button("Shop orders",function()
  if OpenCards1914 and parse(cfg.orders) and OpenCards1914(9) then return end
  edit("One order per item ID",cfg.orders,"buy,ID,target,max price or sell,ID,keep,min price",function(text)
    local rows,err=parse(text)
    if not rows then return note(err) end
    cfg.orders=text
    note(#rows..(#rows==1 and " order saved" or " orders saved"))
  end)
end)
UI.Button("Spend limit",function()
  if OpenCards1914 and parse(cfg.orders) and OpenCards1914(9) then return end
  edit("Maximum spend",tostring(cfg.budget),"Manual batch or entire armed route session. Zero disables buying.",function(text)
    local v=tonumber(text:match("^%s*(%d+)%s*$"))
    if not v or v>1000000000 then return note("Check budget") end
    cfg.budget=v paint() note("Limit saved")
  end)
end)
UI.Button("Shop prices",function()safe(function()
  local lines={}
  for _,side in ipairs({"buy","sell"}) do
    local list,err=offers(side)
    if not list then lines[#lines+1]=err else
      for id,o in pairs(list) do
        if o then lines[#lines+1]=side.." "..id.." "..(o.name or "").." @ "..tostring(o.price) end
      end
    end
  end
  table.sort(lines)
  show("NPC unit prices",lines)
end)end)
UI.Button("Preview buy",function()safe(function()review("buy")end)end)
UI.Button("Preview sell",function()safe(function()review("sell")end)end)
UI.Button("Confirm / Stop",function()
  if job or route then return stop("Stopped") end
  if not preview or now>=preview.expires then return stop("Preview first") end
  begin(preview)
end)
UI.Button("Trade report",function()show("Last trade",log)end)

-- Route work is armed only for the current session. Never auto-sell.
layout=function()
  local signature,idx={},{}
  for i,w in ipairs(CaveBot.actionList:getChildren()) do
    local a,v=w.action,w.value:lower()
    signature[i]=a..":"..v
    local key
    if a=="label" and (v=="tbhunt" or v=="tbshop") then key=v end
    if a=="restock" then
      if v~="check" and v~="depot" and v~="buy" then return end
      key=v
    end
    if key then
      if idx[key] then return end
      idx[key]=i
    end
  end
  if not (idx.tbhunt and idx.check and idx.tbshop and idx.buy and idx.tbhunt<idx.check
    and idx.check<idx.tbshop and idx.tbshop<idx.buy and signature[idx.check+1]=="gotolabel:tbhunt"
    and signature[#signature]=="gotolabel:tbhunt") then return end
  if idx.depot and (idx.depot<=idx.tbshop or idx.depot>=idx.buy) then return end
  return table.concat(signature,"\n"),idx.depot~=nil
end
function T.near()
  local me=g_game.getLocalPlayer()
  local p=me and me:getPosition()
  if not p then return false end
  local found=0
  for _,c in ipairs(getSpectators()) do
    if c:isNpc() then
      local q=c:getPosition()
      if q and q.z==p.z and math.max(math.abs(q.x-p.x),math.abs(q.y-p.y))<=3 then
        if c:getName():lower()~=cfg.npc:lower() then return false end
        found=found+1
      end
    end
  end
  return found==1
end
local function needed(s)
  local any,low=false,false
  for _,r in ipairs(parse(cfg.orders)) do
    if r.side=="buy" then
      any=true
      local trigger=Supply17.low(r.id) or math.floor(r.n/4)
      if trigger>=r.n then return nil,"Low >= target" end
      local row=s.items[r.id]
      if (row and row.total or 0)<=trigger then low=true end
    end
  end
  if not any then return nil,"Add buy orders" end
  return low
end
local function armRoute()
  if route then
    stop("Restock off")
    if CaveBot.isOn() and CaveBot.setOff then CaveBot.setOff() end
    return
  end
  if job then return note("Stop trade first") end
  preview=nil
  if cfg.npc=="" or cfg.budget<=0 then return note("Set NPC & budget") end
  if Supply17.pauseArmed() then return note("Disable auto pause") end
  if not NPC or not NPC.say or not NPC.getBuyItems or not NPC.isTrading or not NPC.buy or not NPC.closeTrade then
    return note("No shop API")
  end
  if NPC.isTrading() then return note("Close trade first") end
  local s,err=snapshot(false)
  if not s then return note(err) end
  local low,why=needed(s)
  if low==nil then return note(why) end
  local path,withDepot=layout()
  if not path then return note("Check route") end
  lastFailure=nil
  local depot
  if withDepot then
    if not owner() or owner()=="" then return note("Check character") end
    if not Depot28 then return note("Update stash module") end
    local msg
    depot,msg=Depot28.prepare(parse(cfg.orders))
    if not depot then return note(msg) end
  elseif (cfg.cap28 or 0)>0 then return note("Add depot waypoint") end
  route={revision=s.revision,left=cfg.budget,path=path,depot=depot,owner=owner()}
  paint()
  note("Ready for route")
end
local function fail(reason)
  stop(reason)
  return "pause"
end
local function action(kind)
  if not route then return fail(lastFailure or "Arm restock") end
  if layout()~=route.path then return fail("Route changed") end
  if owner()~=route.owner then return fail("Character changed") end
  if kind=="depot" then
    if not route.depot or not route.trip or route.unloaded then return fail("Unexpected depot") end
    if HuntPaused or not CaveBot.isOn() or g_game.getAttackingCreature() or Bags172.busy() or NPC.isTrading() then
      return fail("Depot interrupted")
    end
    Inventory17.refresh()
    local s=Inventory17.snapshot()
    if not s or not s.equipment or route.revision~=s.revision then return fail("Bags changed") end
    route.visit=route.visit or {}
    local done,msg=Depot28.step(route.depot,route.visit,s)
    if done==nil then return fail(msg) end
    note(msg)
    if not done then CaveBot.delay(200) return "retry" end
    route.depotStatus=route.visit.batch.units.." out / "..route.visit.units.." in"
    route.visit=nil route.unloaded=true
    return true
  end
  local s,why=snapshot(true)
  if not s or route.revision~=s.revision then return fail(why or "Bags changed") end
  if kind=="check" then
    if route.trip then return fail("Incomplete town trip") end
    local low,msg=needed(s)
    if low==nil then return fail(msg) end
    if (cfg.cap28 or 0)>0 then
      if not s.freeCap then return fail("Capacity unavailable") end
      if s.freeCap<=cfg.cap28 then low=true end
    end
    if not low then note("Stock OK") return true end
    if route.left<=0 and not route.depot then return fail("Budget used") end
    if not CaveBot.gotoLabel("TBShop") then return fail("Missing TBShop") end
    route.trip=true
    note(route.depot and "Going to depot" or "Going to shop")
    return true
  end
  if kind~="buy" or not route.trip then return fail("Check route first") end
  if route.depot and not route.unloaded then return fail("Depot not visited") end
  if (cfg.cap28 or 0)>0 and (not s.freeCap or s.freeCap<=cfg.cap28) and not job and not route.wait then
    return fail("Still low capacity")
  end
  if route.depot and not job and not route.wait then
    local stocked=true
    for _,o in ipairs(route.depot.orders) do
      if o.side=="buy" and (s.items[o.id] and s.items[o.id].total or 0)<o.n then stocked=false end
    end
    if stocked then route.done=true end
  end
  if route.done then
    if NPC.isTrading() then NPC.closeTrade() end
    if (cfg.cap28 or 0)>0 and (not s.freeCap or s.freeCap<=cfg.cap28) then return fail("Still low capacity") end
    for _,o in ipairs(parse(cfg.orders)) do
      if o.side=="buy" and (s.items[o.id] and s.items[o.id].total or 0)<o.n then return fail("Stock below target") end
    end
    route.done,route.wait,route.trip,route.unloaded=nil,nil,nil,nil
    note("Return to hunt")
    return true
  end
  if not T.near() then return fail("Check NPC range") end
  if job then CaveBot.delay(250) return "retry" end
  if not route.wait then
    if NPC.isTrading() then return fail("Close old trade") end
    route.wait=now
    NPC.say("hi")
    CaveBot.delay(700)
    return "retry"
  end
  if now-route.wait>10000 then return fail("Shop timed out") end
  if not NPC.isTrading() then
    if not route.asked then NPC.say("trade") route.asked=true end
    CaveBot.delay(400)
    return "retry"
  end
  route.asked=nil
  local p,err=make("buy",true,route.left)
  if not p then return fail(err) end
  if #p.queue==0 then route.done=true else begin(p) end
  CaveBot.delay(250)
  return "retry"
end
function T.waypoint(kind)
  local ok,result=pcall(action,kind:lower())
  if not ok then return fail("Route API error") end
  return result
end
UI.Button("Merchant name",function()
  if OpenCards1914 and parse(cfg.orders) and OpenCards1914(9) then return end
  edit("Restock merchant",cfg.npc,"Exact NPC name. Only one NPC may be within three tiles.",function(text)
    local name=text:match("^%s*(.-)%s*$")
    if #name>64 or name:find("%c") then return note("Check NPC name") end
    cfg.npc=name note("Merchant saved")
  end)
end)
UI.Button("Check route",function()safe(function()
  local lines={layout() and "Waypoint order OK" or "Check waypoints in Shop guide",
    "Merchant  "..(cfg.npc~="" and cfg.npc or "missing"),"Budget  "..cfg.budget}
  local list,err=parse(cfg.orders)
  if not list then return note(err) end
  local count=0
  for _,r in ipairs(list) do
    if r.side=="buy" then
      count=count+1
      local low=Supply17.low(r.id) or math.floor(r.n/4)
      lines[#lines+1]=r.id.."  low "..low.." / goal "..r.n.." / max "..r.price..(low>=r.n and " INVALID" or "")
    end
  end
  if count==0 then lines[#lines+1]="No buy orders" end
  lines[#lines+1]="Walking paths and NPC access need a live check."
  show("Restock settings",lines)
end)end)
local function checkRoute()
  local path,withDepot=layout()
  if not path then return note("Check waypoint order") end
  local orders,err=parse(cfg.orders)
  if not orders then return note(err) end
  if cfg.npc=="" or cfg.budget<=0 then return note("Set NPC & budget") end
  local _,why=needed({items={}})
  if why then return note(why) end
  if not withDepot and (cfg.cap28 or 0)>0 then return note("Add depot waypoint") end
  if withDepot then
    local a,msg=Depot28.prepare(orders)
    if not a then return note(msg) end
  end
  note(withDepot and "Depot route valid" or "Shop route valid")
end
local function limits()
  edit("Return at low capacity",tostring(cfg.cap28 or 0),"Free capacity at hunt exit. 0 disables. Requires a depot waypoint.",function(t)
    local n=tonumber(t:match("^%s*(%d+)%s*$"))
    if not n or n>1000000 then return note("Check capacity") end
    cfg.cap28=n note("Capacity saved")
  end)
end
local function bank()
    local me=g_game.getLocalPlayer()
    local ok,value=pcall(function()return me and me.getBankBalance and me:getBankBalance()end)
    return ok and type(value)=="number" and ("Bank  "..value) or "Bank unavailable"
  end
function T.summary()
  return lastNote.."     |     "..(route and route.depotStatus or "Listed items only").."     |     "..bank()
end
function T.panel(add,wide)
  local function unlocked(fn)
    return function()
      if route or job then return note("Disarm first") end
      if not fn then return note("Module unavailable") end
      fn()
    end
  end
  add("  ROUTE") add("  DEPOT") add("  MERCHANT")
  add(function()return route and "Restock ON" or "Restock OFF" end,function()safe(armRoute)end,
      "Arm this session while paused. Click again to stop route automation.")
  add("Depot stop",unlocked(Depot28 and Depot28.edit))
  add("Orders and prices",function()OpenCards1914(9)end)
  add("Check route",function()safe(checkRoute)end)
  add("Deposit rules",unlocked(Depot28 and Depot28.editRules))
  add(function()return cfg.npc~="" and cfg.npc or "Set merchant" end,function()OpenCards1914(9)end)
  add("Supply limits",unlocked(Supply17 and Supply17.edit))
  add(function()return "Return cap  "..((cfg.cap28 or 0)>0 and cfg.cap28 or "OFF") end,limits)
  add(function()return "Budget  "..(route and route.left or cfg.budget).." gp" end,function()OpenCards1914(9)end)
  if not wide then
    add(function()return lastNote end)
    add(function()return route and route.depotStatus or "Listed items only" end)
    add(bank)
  end
  add("  SUPPLY") add("  HAVE  /  TARGET") add("  LOW  /  MAX PRICE")
  local orders=parse(cfg.orders) or {}
  local count=0
  for _,o in ipairs(orders) do
    if o.side=="buy" then
      count=count+1
      local id,goal,price=o.id,o.n,o.price
      local function row()
        local s=Inventory17 and Inventory17.snapshot()
        return s and s.items[id],s
      end
      add(function()
        local r=row()
        return r and r.name and r.name~="" and r.name:sub(1,20) or "Item #"..id
      end,nil,"Item #"..id)
      add(function()
        local r,s=row()
        local n=r and r.total or 0
        if not s then return "? / "..goal end
        return n.." / "..goal..(n<=(Supply17 and Supply17.low and Supply17.low(id) or math.floor(goal/4)) and "  LOW" or "")
      end)
      add(function()return (Supply17 and Supply17.low and Supply17.low(id) or math.floor(goal/4)).." / "..price.." gp" end)
    end
  end
  if count==0 then add("Add a buy order",function()OpenCards1914(9)end) end
end
UI.Button("Resupply dashboard",function()OpenCards1914(14)end)
arm=UI.Button("Restock OFF",function()safe(armRoute)end)
UI.Button("Shop guide",function()
  if OpenCards1914 and parse(cfg.orders) and OpenCards1914(9) then return end
  show("NPC trade",{
    "Open carried bags and pause the hunt. Close loot and depot windows.",
    "Manual trade uses the current shop. Review prices, set a budget and preview one side.",
    "buy,ID,target,max unit price",
    "sell,ID,keep,min unit price",
    "Confirm within 30 seconds. Sales are manual and limited to eligible stacks.",
    "Routes use buy orders only. Set a merchant, close trade and arm before starting.",
    "Route order: TBHunt label, hunt path, restock check, jump TBHunt, TBShop label, town path, restock buy, return path, jump TBHunt.",
    "Check triggers at the Supplies low level or 25% of target. Disable supply auto-pause to reach town."
  })
end)
paint()
macro(250,function()
  safe(function()
    if preview and (now>=preview.expires or not NPC.isTrading()) then preview=nil note("Preview expired") end
    if route and owner()~=route.owner then
      stop("Character changed")
      if CaveBot.setOff then CaveBot.setOff() end
      return
    end
    if route and route.visit and (g_game.getAttackingCreature() or now>(route.visit.untilTime or now)) then
      stop("Depot interrupted")
      if CaveBot.setOff then CaveBot.setOff() end
      return
    end
    if route and CaveBot.isOn() then route.started=true end
    if route and (route.trip or route.started) and (HuntPaused or not CaveBot.isOn()) then return stop("Route stopped") end
    if job then tick() end
  end)
end)
finish()
