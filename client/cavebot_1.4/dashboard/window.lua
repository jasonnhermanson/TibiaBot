-- Use the same floating-window path as the native TargetBot editor.
-- The sidebar owns the widgets and remains usable even if no window can be built.
local cfg=storage.dashboard191 or {}
storage.dashboard191=cfg
local window,style,nav,cells,items,tooltips
local page,tab,rows=1,1,8
local columns=2
local role,message,stage,active
local journal,launchJournal,journalError,reader,legacy
local titles={"Overview","Combat","Equipment","Targeting","Navigation","Inventory","Collections","Analytics","Settings","Backpacks","Game Interface"}
local hints={
  "Start both uses the selected Cave and Target profiles. Pause leaves HP and Tools alone.",
  "Use one rotation at a time. Edit healing in HP. More controls are on Next.",
  "Check weapon and ammo IDs in Inventory before learning a set.",
  "Select a profile or highlight a rule in Target before editing it.",
  "Recording appends to the selected route. Edit waypoints and tool IDs in Cave.",
  "Open your bags first. Use previews before moving or selling items.",
  "Confirm Bestiary entries before enabling Skip done.",
  "Set supply prices before starting. Pause the session before shopping.",
  "Select a class here. The original sidebar remains available.",
  "Pick an open bag, assign item IDs, then preview before sorting.",
  "Open the original game controls. Numbers follow the grid below Store."
}
local artRoot="/bot/cavebot_1.4/dashboard/art/"
local editing=false
local function railWidth(width)
  return cfg.fold26 and 56 or math.min(205,math.max(126,math.floor(width*.27)))
end
local summary
local status
local function text(w,s)
  if not w.getText or w:getText()~=s then w:setText(s) end
end
local function tell(s)
  message=s
  if status then text(status,s) end
end
local function dimensions()
  if g_ui and g_ui.getRootWidget then
    local root=g_ui.getRootWidget()
    if root and root.getWidth and root.getHeight then return root:getWidth(),root:getHeight() end
  end
  return 800,600
end
local function pos()
  if window and window.getPosition then
    local p=window:getPosition()
    if p and p.x and p.y then cfg.x,cfg.y=p.x,p.y end
  end
end
local function hide()
  if journal then journal.close() end
  active=false
  if window then pcall(pos) window:hide() end
  tell("Dashboard closed")
end
local function fallback()
  journal,reader,legacy=nil,nil,nil
  active=false
  if window then
    pcall(function()window:hide()end)
    pcall(function()window:destroy()end)
  end
  window=nil
  if DashboardIsCompact191() then DashboardCompact191(false) end
  tell("UI: "..stage)
end
local function resize()
  local w,h=dimensions()
  local large=cfg.large~=false
  local width=math.min(w-16,large and 906 or 700)
  local height=math.min(h-16,750)
  if width<540 or height<430 then stage="screen small" assert(false,stage) end
  window:setWidth(width)
  window:setHeight(height)
  assert(window:getWidth()>=540 and window:getHeight()>=430,"Window too small")
  columns=width>=790 and 3 or 2
  local colWidth=math.floor((width-railWidth(width)-70)/columns)
  window.body.colA:setWidth(colWidth)
  window.body.colC:setWidth(columns==3 and colWidth or 0)
  local full=height>=600
  window.menuTitle:setWidth(railWidth(width))
  text(window.menuTitle,cfg.fold26 and ">>" or "Sections     <<")
  window.healthFrame:setHeight(full and 113 or 0)
  for _,key in ipairs({"healthFrame","crest","xpCaption","xpTrack","xpFill","xpValue","healthTitle","hpCaption","hpTrack","hpFill","hpValue","mpCaption","mpTrack","mpFill","mpValue",
    "sessionFrame","sessionTitle","sessionTime","sessionXp","sessionGold"}) do
    if full and not (cfg.fold26 and key:match("^session")) then window[key]:show() else window[key]:hide() end
  end
  if window.panorama and window.panorama.setImageSource then
    pcall(function()
      window.panorama:setImageSource("/bot/cavebot_1.4/dashboard/skyline.png")
      window.panorama:setVisible(full)
      for _,bar in ipairs({window.hpTrack,window.mpTrack,window.xpTrack}) do
        bar:setMarginRight(math.floor(width*(width<690 and .17 or .26)))
      end
    end)
  end
  local space=height-198-(full and 113 or 0)
  rows=math.min(8,math.floor(space/29))
  for _,n in ipairs(nav) do n:setHeight(math.floor((height-164-(full and 116 or 0))/#titles)-2) end
  for _,c in ipairs(cells) do c:setHeight(math.min(42,math.floor(space/rows)-3)) end
  if window.setPosition then
    local x=math.max(0,math.min(tonumber(cfg.x) or math.floor((w-width)/2),w-width))
    local y=math.max(0,math.min(tonumber(cfg.y) or math.floor((h-height)/2),h-height))
    pcall(function()window:setPosition({x=x,y=y})end)
  end
end
local function flag(on)return on and " ON" or " OFF" end
local function commands()
  assert(HuntCommands191,"Load control.lua")
  return HuntCommands191
end
local function add(caption,run,tip,icon)
  items[#items+1]={caption=caption,run=run,tip=tip,icon=icon}
end
local function mirror(w)
  local styleName=w.getStyleName and w:getStyleName() or ""
  if w.getClassName and w:getClassName()=="UITextEdit" then return end
  if not w.getText or styleName:find("Edit") or styleName:find("Separator") then return end
  local click
  if type(w.onClick)=="function" then
    click=function()
      if w.isExplicitlyEnabled and not w:isExplicitlyEnabled() then return end
      w:onClick()
    end
  elseif (w:getText() or "")=="" then return end
  local tip=w.getTooltip and w:getTooltip() or nil
  add(function()
    local label=w:getText() or ""
    if styleName:find("Switch") and w.isOn then label=label..flag(w:isOn()) end
    return label
  end,click,tip)
end
-- Dashboard reads engine state only. Never call cast, pathfinding or route actions here.
local function spellState()
  if FieldKit and FieldKit.running and FieldKit.running() then return FieldKit.status() end
  local actions=ClassActions and ClassActions.active()
  local rook=Rookstayer and Rookstayer.active()
  local reason=actions and ClassActions.spellStatus() or (rook and Rookstayer.spellStatus())
  if not reason and Combat15 then
    reason=Combat15.reason()
    if not reason then
      if WaveAim and WaveAim.listOn() then reason=WaveAim.spellStatus()
      elseif Knight and Knight.active() then reason=Knight.spellStatus()
      elseif Combat15.spellStatus then reason=Combat15.spellStatus() end
    end
  end
  return reason
end
local function liveStatus()
  local warn,ok,off="#ffcf78","#87e7d9","#ff9999"
  if not g_game.getLocalPlayer() then return "Offline",off end
  if CaveBot.Recorder and CaveBot.Recorder.isOn() then return "Recording waypoints | Finish recording to hunt",warn end
  if HuntPaused then return "Hunt paused | Start both or Target only to resume",off end
  local cave,target=CaveBot.isOn(),TargetBot.isOn()
  if not cave and not target then return "Hunt off | Select Start both or Target only",off end
  local rook=Rookstayer and Rookstayer.active()
  local cfg=rook and storage.rook16
  local hp,mp=math.floor(hppercent()),math.floor(manapercent())
  if rook and Rookstayer.resting() then
    return "HP rest "..hp.."% | Resume at "..cfg.resumeAt.."% | "..(cfg.book.healOn and "Auto heal ON" or "Auto heal OFF"),warn
  end
  local route="Route off"
  if cave then
    route="Route on"
    if CaveBot.actionList and CaveBot.actionList:getChildCount()==0 then route="No waypoints"
    elseif TargetBot.isActive and TargetBot.isActive() and not TargetBot.isCaveBotActionAllowed() then
      route="Route waits for combat/loot"
    end
  end
  if not target then return route.." | Targeting off",warn end
  if isInPz and isInPz() then return route.." | Targeting in protection zone",warn end
  local state=TargetBot.readStatus and TargetBot.readStatus() or "Targeting on"
  if state=="Check list" then return route.." | Check target profile",off end
  local reason=spellState()
  if reason=="Mana reserve" or reason=="No mana" then
    return route.." | Spells waiting for MP "..mp.."%"..(reason=="Mana reserve" and (" | Need above "..cfg.book.reserve.."%") or ""),warn
  end
  if reason=="Low HP" and Combat15 then reason="HP "..hp.."% needs "..Combat15.hpFloor().."%" end
  if state=="Waiting" or reason=="No monster" then
    local wait=rook and not Rookstayer.chasing() and "Chase OFF | Waiting for adjacent mob" or "Waiting for eligible target"
    if TargetBot.waitReason then wait=TargetBot.waitReason end
    return route.." | "..wait,warn
  end
  if reason and reason~="" and reason~="Actions in control" then
    return route.." | "..state.." | Spells: "..reason,warn
  end
  return route.." | "..state,ok
end
-- Optional shortcuts. Add only to verified spare cells in the five-column Store grid.
-- Never rebind game buttons or click them to discover their function.
local dock={}
local open
local function removeDock()
  for _,w in ipairs(dock) do pcall(function()w:destroy()end) end
  dock={}
end
local function grid(readOnly)
  local store,grids,visited=nil,{},0
  local function scan(w,depth)
    if not w:isVisible() then return end
    visited=visited+1
    assert(depth<=24 and visited<=4000)
    if w.getText and (w:getText() or ""):match("^%s*[Ss]tore%s*$") then
      assert(not store) store=w:getPosition()
    end
    local children=w:getChildren() or {}
    if #children>=7 and #children<=48 and (readOnly or (#children%5>=1 and #children%5<=3)) then
      grids[#grids+1]={parent=w,children=children}
    end
    for _,child in ipairs(children) do scan(child,depth+1) end
  end
  scan(g_ui.getRootWidget(),0)
  assert(store)
  local match
  for _,g in ipairs(grids) do
    if readOnly then
      local sorted={}
      for i,child in ipairs(g.children) do sorted[i]=child end
      table.sort(sorted,function(a,b)
        local p,q=a:getPosition(),b:getPosition()
        if p.y~=q.y then return p.y<q.y end
        return p.x<q.x
      end)
      g.children=sorted
    end
    local first=g.children[1]
    local p=first:getPosition()
    local dx=g.children[2]:getPosition().x-p.x
    local dy=g.children[6]:getPosition().y-p.y
    if math.abs(p.x-store.x)<36 and p.y>store.y and p.y-store.y<=55 and
       dx>=17 and dx<=36 and dy>=17 and dy<=36 then
      local valid=true
      for i,w in ipairs(g.children) do
        local pt=w:getPosition()
        if not w:isVisible() or pt.x~=p.x+((i-1)%5)*dx or pt.y~=p.y+math.floor((i-1)/5)*dy
          or w:getWidth()>dx or w:getHeight()>dy then valid=false end
      end
      if valid then
        assert(not match)
        g.x=p.x+(#g.children%5)*dx
        g.y=p.y+math.floor(#g.children/5)*dy
        g.dx=dx
        match=g
      end
    end
  end
  return assert(match)
end
local function toggleDock()
  if #dock>0 then removeDock() message="Shortcuts removed." return end
  local ok=pcall(function()
    local g=grid()
    for i,key in ipairs({"D","B"}) do
      local w=assert(UI.createWidget("Button",g.parent))
      dock[i]=w
      local dest=i==1 and 1 or 10
      w:setText(key)
      w:setTooltip(i==1 and "TibiaBot dashboard" or "Backpack organizer")
      w.onClick=function()if not pcall(open,dest) then fallback() end end
      local pos=w:getPosition()
      assert(pos.x==g.x+(i-1)*g.dx and pos.y==g.y and w:getWidth()<=g.dx and w:getHeight()<=g.children[1]:getHeight())
    end
  end)
  if ok then message="D opens Dashboard. B opens Backpacks."
  else removeDock() message="No compatible Store grid. Use Main or the dashboard." end
end
-- Use live game labels and callbacks. A screenshot cannot establish button identities.
local function field(w,key)
  local ok,value=pcall(function()return w[key](w)end)
  if ok and type(value)=="string" then return value:match("^%s*(.-)%s*$") end
  return ""
end
local function details(w)
  local tip=field(w,"getTooltip")
  local id=field(w,"getId")
  local label=tip:match("^[^\r\n]+") or field(w,"getText")
  if label=="" and id:find("%a") and not id:match("^widget%d+$") then
    label=id:gsub("Button$",""):gsub("(%l)(%u)","%1 %2")
  end
  return label,tip,id
end
local function available(w)
  return type(w.onClick)=="function" and w:isVisible()
    and (not w.isEnabled or w:isEnabled())
    and (not w.isExplicitlyEnabled or w:isExplicitlyEnabled())
end
local function gameControls()
  local ok,g=pcall(grid,true)
  if not ok then
    add("Show the grid below Store")
    add("Retry scan",function()open(11)end)
    message="No unique game grid visible. Expand the original panel and retry."
    return
  end
  local count,linked=0,0
  for i,w in ipairs(g.children) do
    local index=i
    local label,tip,id=details(w)
    if not (tip=="TibiaBot dashboard" or tip=="Backpack organizer" or
      (#dock>0 and index>#g.children-#dock and (label=="D" or label=="B"))) then
      count=count+1
      local run
      local where="Row "..math.ceil(index/5)..", column "..((index-1)%5+1)
      if label~="" and available(w) then
        linked=linked+1
        run=function()
          local found,current=pcall(grid,true)
          local button=found and current.children[index]
          if not button then message="Panel changed. Select Game Interface again." return end
          local name,_,key=details(button)
          if name~=label or id~=key or not available(button) then
            message="Button changed or disabled. Select Game Interface again."
            return
          end
          -- Close the floating window so it cannot obscure the native dialog.
          hide()
          if not pcall(function()button:onClick()end) then
            tell("Use game button "..index)
          end
        end
      end
      local caption=label~="" and label or where
      add(index..". "..caption..(run and "" or " [native]"),run,
          where.." | "..(tip~="" and tip or caption)..(run and "" or " | Use the original game button."))
    end
  end
  hints[11]=linked.." of "..count.." linked | Left to right by row. Select Game Interface to refresh."
  message=hints[11]
end
-- Reuse the original dashboard cells when custom styles are unsupported.
local sheet,renderSheet,classic,readNative
local function sheetPage(title,hint,content)
  sheet.grid,sheet.turn,sheet.pin,sheet.focus,sheet.sketch=nil,nil,nil,nil,nil
  sheet.title,sheet.hint,sheet.content=title,hint,content
  page,message=1,nil
  items={}
  content()
end
local function rowText(line)
  for part in tostring(line):gmatch("[^\r\n]+")do
    while #part>31 do
      local chunk=part:sub(1,31)
      chunk=chunk:match("^(.*) ") or chunk
      if chunk=="" then chunk=part:sub(1,31) end
      add(chunk,nil,line)
      part=part:sub(#chunk+1):gsub("^ +","")
    end
    if part~="" then add(part,nil,line) end
  end
end
local function editAmount(label,initial,accept,cancel)
  local value=tostring(initial or "")
  local fresh=true
  sheetPage(label,"Select digits, then Apply. The first digit replaces the current value.",function()
    add(function()return label.."  "..(value~="" and value or "-")end)
    for _,digit in ipairs({"1","2","3","4","5","6","7","8","9","0"})do
      local n=digit
      add(n,function()
        if fresh then fresh=false value="" end
        if #value<10 then value=value..n end
      end)
    end
    add("Erase",function()fresh=false value=value:sub(1,-2)end)
    add("Clear",function()fresh=false value=""end)
    add("Apply",function()accept(value)end)
    add("Cancel",cancel)
  end)
end
local function shopList()
  local function entry(key,name,count,state,progress,info,fields,action,run,second,alt)
    local function detail()
      sheetPage(name,info,function()
        add("All orders",shopList)
        if fields then
          for i=1,#fields,2 do
            local k=i
            local label=fields[k]
            local function set(value)fields[k+1]=value detail()end
            add(label.."  "..tostring(fields[k+1]),function()
              if label=="Merchant" then
                sheetPage("Merchant","Choose a visible NPC or cancel.",function()
                  add("Cancel",detail)
                  add("Clear merchant",function()set("")end)
                  for _,mob in ipairs(getSpectators and getSpectators() or {})do
                    if mob:isNpc() then local n=mob:getName() add(n,function()set(n)end) end
                  end
                end)
              else editAmount(label,fields[k+1],set,detail) end
            end)
          end
        end
        local function submit(fn)
          local problem=fn({tostring(fields[2]),tostring(fields[4]),tostring(fields[6])})
          if problem then message=problem else shopList() message="Plan updated. No trade sent." end
        end
        if action then add(action,function()submit(run)end) end
        if second then add(second,function()submit(alt)end) end
        rowText(info)
      end)
    end
    add(name.."   "..count,detail,info)
    return items[#items]
  end
  sheetPage("NPC orders","Select an order or create one. Inventory has Preview and Confirm.",function()
    if Shop175.panel then add("Resupply and depot",function()OpenCards1914(14)end) end
    add("How to trade",function()
      sheetPage("Trading steps","Orders are local. Only Confirm / Stop or an armed route can trade.",function()
        add("All orders",shopList)
        for _,step in ipairs({"1. Pause hunting","2. Open carried bags","3. Close depot and loot","4. Open the NPC shop","5. Review shop prices","6. Set your budget","7. Add buy or sell orders","8. Inventory > Preview","9. Confirm within 30 sec"})do add(step) end
      end)
    end)
    Shop175.cards(entry,function(...)return {...}end)
  end)
end
local function padRow()
  while #items%columns~=0 do add(" ") end
end
local function pinRows()
  padRow()
  sheet.grid=true sheet.pin=#items
end
local function bagPage(reason,keep)
  local original=page
  sheetPage("Backpacks","Choose an open bag.",function()
    sheet.grid=true
    sheet.title,sheet.hint=Bags172.browser(add,bagPage,columns,function(label,accept)
      editAmount(label,"",accept,function()bagPage()end)
    end)
  end)
  if keep then page=original end
  message=reason
end
local function outfitPage(name,missing,part)
  local d=Collections18.library()
  local p=d.p
  local stock=d.allocated()
  local catalog=d.guide.outfits
  local order=d.keys(catalog)
  local pos=1
  for i,n in ipairs(order)do if name==n then pos=i end end
  local function move(delta)
    local n=order[pos+delta]
    if n then outfitPage(n,missing,delta<0 and 999 or 1) end
  end
  sheetPage(name or "Outfit materials",name and "Choose an item to update its count. Next shows more materials." or "Choose an outfit. The numbers show ready materials and total materials.",function()
    sheet.grid=true
    if name then
      sheet.turn=move
      add("All outfits",function()outfitPage()end)
      add(missing and "Show all" or "Missing only",function()outfitPage(name,not missing)end)
      add(p.finished[name] and "Reopen outfit" or "Mark outfit done",function()
        p.finished[name]=not p.finished[name] d.commit() outfitPage(name,missing,page)
      end)
      add("Previous outfit",function()if pos>1 then outfitPage(order[pos-1],missing)end end)
      add("NPC / access",function()sheetPage(name,"Verify requirements in Origins.",function()
        add("Materials",function()outfitPage(name,missing)end)
        rowText(catalog[name][1])
      end)end)
      add("Next outfit",function()move(1)end)
      pinRows()
    end
    for _,key in ipairs(d.keys(catalog))do
      local n=key
      if not name or name==n then
        local info=catalog[n]
        local ready,total,shown=0,0,0
        for i=2,#info do
          local group=d.split(info[i],"|")
          local groupShown=false
          for j=2,#group do
            local qty,item=group[j]:match("^(%d+) (.+)$")
            local label=d.clean(n.." "..group[1].." "..item)
            local r=stock[label] or p.manual[label] or {have=0,goal=tonumber(qty)}
            total=total+1
            if r.have>=r.goal then ready=ready+1 end
            if name and (not missing or r.have<r.goal) then
              if not groupShown then padRow() groupShown=true end
              shown=shown+1
              local function edit()
                local returnPage=page
                local prev,link
                for k,v in pairs(p.items)do
                  if v.label==label then
                    if prev then message="Duplicate material links" return end
                    prev,link=k,v
                  end
                end
                local have=link and link.banked or r.have
                local id=link and link.id
                local goal=r.goal
                local function save(count,need,itemId)
                  if not count or count<0 or count>10000000 or not need or need<1 or need>10000000 or
                    (itemId and (itemId<1 or itemId>65535)) then message="Check the amount or item ID." return end
                  d.material(label,item,count,need,itemId,prev)
                  d.commit() outfitPage(name,missing,returnPage)
                  message=item.." saved"
                end
                sheetPage(item,"Set aside excludes linked bags and stash. Changes save on this character.",function()
                  add("Back to "..name,function()outfitPage(name,missing,returnPage)end)
                  add("Have  "..r.have.." / "..goal)
                  add("Set aside  "..have,function()
                    editAmount("Set aside",have,function(v)save(tonumber(v),goal,id)end,edit)
                  end)
                  for _,delta in ipairs({1,10,50,-1,-10})do
                    local change=delta
                    add((change>0 and "+" or "")..change,function()save(math.max(0,have+change),goal,id)end)
                  end
                  if not id then add("Fill to goal",function()save(goal,goal)end) end
                  add("Need  "..goal,function()editAmount("Need",goal,function(v)save(have,tonumber(v),id)end,edit)end)
                  add("Item ID  "..(id or "optional"),function()
                    editAmount("Item ID",id,function(v)save(have,goal,tonumber(v))end,edit)
                  end)
                  add("Clear manual count",function()save(0,goal,id)end)
                end)
              end
              add(group[1]:upper(),nil,label)
              add((r.have>=r.goal and "[x] " or "")..item.."  "..r.have.."/"..r.goal,edit,label)
              if columns==3 then add(r.have>=r.goal and "[x] Ready" or (r.goal-r.have).." remaining",edit,label) end
            end
          end
        end
        if name then
          sheet.title=n.."   /   "..ready.." of "..total.." ready    /    Outfit "..pos.." of "..#order
          sheet.hint="Select a material to update it. Back and Next continue through all outfits."
        end
        if not name then
          add((p.finished[n] and "[x] " or "")..n.."  "..(total==0 and "NPC" or ready.."/"..total),function()outfitPage(n)end,info[1])
        elseif total==0 then rowText(info[1])
        elseif shown==0 then add("All items ready") end
      end
    end
  end)
  if part then page=part end
end
local function activityPage(kind,group)
  local d=Collections18.library()
  local p=d.p
  p.once16=p.once16 or {tasks={},bosses={}}
  local history=p.once16[kind]
  local boss=kind=="bosses"
  local specs=boss and d.guide.bossInfo or d.guide.tasks
  if not boss then group=group or d.guide.groups[1][1] end
  local function recorded(n)
    local r=p[kind][n]
    return history[n] or (boss and r and r.done>0)
  end
  local function detail(n)
    local spec=specs[n]
    local level=boss and (spec and spec[1] or "Unknown") or spec.level
    local r=p[kind][n]
    local goal=r and r.goal or (boss and 1 or spec[1])
    local function change(done)
      local result=r or {seen=0,goal=goal}
      if boss then result.minutes=result.minutes or 0
      else result.names=result.names or d.split(spec[3] or n,",") end
      result.done=done result.seen=0
      p[kind][n]=result
      if boss and done>0 then history[n]=true end
      d.commit() detail(n)
    end
    sheetPage(n,"History is local. Confirm game progress before marking a task or boss done.",function()
      add("Back to list",function()activityPage(kind,group)end)
      add("Level  "..level)
      add(boss and ("Tier  "..(OriginBossTiers[n] or "?")) or spec.points.." task points")
      add(recorded(n) and "[x] Done once" or "Mark done once",function()
        if boss and r and r.done>0 then message="Confirmed boss kills already recorded." return end
        if history[n] then history[n]=nil else history[n]=true end
        d.commit() detail(n)
      end)
      add(function()
        return "Progress  "..(r and (r.seen>0 and "~" or "")..(r.done+r.seen) or 0).."/"..goal
      end)
      if not r then add("Start tracking",function()change(0)end) end
      add("Confirm count",function()
        editAmount("Count",r and r.done+r.seen or 0,function(v)
          local count=d.number(v)
          if not count then message="Enter a count" return end
          change(count)
        end,function()detail(n)end)
      end)
      if r and not boss and n~="demon" then
        add("New round",function()
          sheetPage("Reset current count?","Your Done once marker is kept.",function()
            add("Reset to zero",function()change(0)end)
            add("Cancel",function()detail(n)end)
          end)
        end)
      end
      if boss then
        add(spec and "Access: "..spec[2] or "No verified task link")
        add("Observed: "..(p.kills[n] or 0))
        add(function()return d.timer(n)end)
      else
        add("Boss: "..(spec[2] or "None"))
        if n=="demon" then add("Elite Hunter / 100 points") end
        for _,mob in ipairs(d.split(spec[3] or n,","))do add(mob) end
      end
    end)
  end
  sheetPage(boss and "Bosses" or "Grizzly Adams","Standard task levels. [x] means done once. A blank means no confirmed record.",function()
    sheet.grid=true
    local groups={}
    if not group or not boss then
      for _,g in ipairs(d.guide.groups)do
        local range=g[1]
        groups[#groups+1]=range
        add("Level "..range,function()activityPage(kind,range)end)
      end
      if boss then
        add("Special bosses",function()activityPage(kind,"special")end)
        local tiers={}
        for _,t in pairs(OriginBossTiers)do tiers[t]=true end
        for _,t in ipairs(d.keys(tiers))do
          local tier=t
          add("Origins tier "..tier,function()activityPage(kind,tier)end)
        end
      end
      add("All",function()activityPage(kind,"all")end)
      add("Done once",function()activityPage(kind,"done")end)
      if boss then return end
      pinRows()
      groups[#groups+1]="all" groups[#groups+1]="done"
      sheet.title="Grizzly Adams   /   "..(group=="all" and "All tasks" or group=="done" and "Done once" or "Level "..group)
      sheet.focus=group=="all" and "All" or group=="done" and "Done once" or "Level "..group
      sheet.turn=function(delta)
        for i,v in ipairs(groups)do
          if v==group and groups[i+delta] then activityPage(kind,groups[i+delta]) if delta<0 then page=999 end return end
        end
      end
    else add("All groups",function()activityPage(kind)end) end
    local list={}
    for k in pairs(specs)do list[k]=true end
    if boss then for k in pairs(OriginBossTiers)do list[k]=true end end
    for _,k in ipairs(d.keys(list))do
      local n=k
      local spec=specs[n]
      local range=spec and (boss and spec[1] or spec.level)
      if group=="all" or group=="done" and recorded(n) or group==range or
        boss and (OriginBossTiers[n]==group or group=="special" and spec and spec[2]=="Trophy Hunter") then
        local function selectTask()detail(n)end
        add((recorded(n) and "[x] " or "")..n..(boss and "" or "  "..spec[1]),selectTask)
        if not boss then
          local r=p.tasks[n]
          add((r and ((r.seen>0 and "~" or "")..(r.done+r.seen).."/"..r.goal) or "Not tracked").."  |  "..spec.points.." pts",selectTask)
          if columns==3 then add(spec[2] or "No boss",selectTask) end
        end
      end
    end
    if #items==(sheet.pin or 1) then add("No confirmed records") end
  end)
end
local function questPage(filter)
  local d=Collections18.library()
  local p=d.p
  local function nextStep(n,r)
    for i,v in ipairs(QuestWalk18[n])do
      if not r["walk_"..v[1]] then return i end
    end
  end
  local function book(title,back,origins)
    local id=QuestBooks24[title]
    if not id then return end
    if not QuestBook24 or QuestBook24.id~=id then
      dofile("/collection/books/"..id..".lua")
    end
    local chapters=QuestBook24
    local overview,read
    local function marked(i)
      return p.guideChecks24 and p.guideChecks24[title] and p.guideChecks24[title][chapters[i][1]]
    end
    read=function(i)
      local ch=chapters[i]
      sheetPage(title,"Read across each row. Next turns pages. Section checks are local and do not complete quests.",function()
        if QuestIndex1912[title] and QuestIndex1912[title][5] then
          sheet.hint=i==1 and "Origins rules. Read across each row. Next continues. Mark read only tracks reading." or "Standard reference or earlier reward notes. Check Origins route before following these steps."
        end
        sheet.title=i.."/"..#chapters.."  "..ch[2]
        add("Contents",overview)
        add(marked(i) and "[x] Read" or "[ ] Mark read",function()
          local live=Collections18.library() if not live or live.p~=p then return end
          p.guideChecks24=p.guideChecks24 or {}
          local m=p.guideChecks24[title] or {}
          p.guideChecks24[title]=m
          m[ch[1]]=not m[ch[1]] or nil
          d.commit()
          if m[ch[1]] and i<#chapters then read(i+1) else overview() end
        end)
        if columns==3 then add(i<#chapters and "Next section" or "Back to quest",function()
          if i<#chapters then read(i+1) else back() end
        end) end
        pinRows()
        for j=3,#ch do
          local line=ch[j]
          local words=tostring(j-2).."."
          local function flush()
            add(words,nil,line)
            words=""
          end
          for word in line:gmatch("%S+") do
            if #words>0 and #words+#word>25 then flush() end
            while #word>26 do words=word:sub(1,26) flush() word=word:sub(27) end
            words=words=="" and word or words.." "..word
          end
          if words~="" then flush() end
          padRow()
        end
        if i<#chapters then add("Next section",function()read(i+1)end) end
        add("Back to quest",back)
      end)
    end
    overview=function()
      sheetPage(title,QuestIndex1912[title] and "Standard routes. Check Origins notes first. Read markers are independent of quest credit." or "Standard Tibia reference. Availability on Origins is unverified.",function()
        add("Back to quest",back)
        local first
        for i=1,#chapters do if not marked(i) then first=i break end end
        add(first and "Resume section "..first or "Read again",function()read(first or 1)end)
        pinRows()
        for i,ch in ipairs(chapters) do
          local index=i
          local label=(marked(i) and "[x] " or "")..i..". "..ch[2]
          add(#label>28 and label:sub(1,25).."..." or label,function()read(index)end,ch[2])
        end
      end)
    end
    if origins then read(1) else overview() end
  end
  local function moreBooks()
    sheetPage("Other Tibia guides","Extra references only. Check availability in Origins before using these routes.",function()
      add("Groups",function()questPage()end)
      pinRows()
      for _,name in ipairs(QuestExtras24)do
        local selected=name
        add(name,function()book(selected,moreBooks)end,name)
      end
    end)
  end
  local function gaps()
    local titles,reason=Collections18.reviewTitles24()
    sheetPage("Visible log review",reason or "Unmatched text may be a title, alias or window label. Scroll the Quest Log and rescan.",function()
      add("Groups",function()questPage()end)
      add("Scan again",gaps)
      pinRows()
      for _,name in ipairs(titles or {})do add(name,nil,name) end
      if titles and #titles==0 then add("No unmatched labels") end
    end)
  end
  local function detail(n,mode)
    local r=p.routes1912[n] or {}
    -- A log scan can finish a quest while the user is reading its checklist.
    local function refreshRecord()
      r=p.routes1912[n] or r
    end
    local access=false
    for _,entry in ipairs(QuestAccess21)do if entry[1]==n then access=true break end end
    local spec=QuestIndex1912[n]
    local wiki=QuestWiki17[n]
    local steps=QuestWalk18[n]
    local kind=QuestGuide22[n]
    local guideHint=kind and "Route summary. See JOURNAL.md for maps and puzzle details. Check credit in game."
    if kind=="Events" or kind=="World changes" then
      guideHint="Check the current server stage first. Timings and availability can differ on Origins."
    elseif kind=="Quest groups" then
      guideHint="Group overview. Track individual quests separately and verify completion in the game log."
    elseif kind=="Reference" then
      guideHint="Partial notes only. Check availability and progress in the game before marking complete."
    elseif kind and spec[5] then
      guideHint="Origins notes included. Check server steps in Wiki guide and confirm your reward in game."
    end
    local function progress()
      local count=0
      for _,v in ipairs(steps)do if r["walk_"..v[1]] then count=count+1 end end
      return count.."/"..#steps
    end
    local chapters
    local function walk(target)
      local area=QuestWalkArea19(n)
      local first=nextStep(n,r) or #steps+1
      sheetPage(n,"Standard Tibia. Check steps locally. Confirm the reward before marking Complete.",function()
        if guideHint then sheet.hint=guideHint end
        sheet.title=(kind or area).." / "..n.."   "..progress().." checked"
        if access then
          sheet.hint="Origins opens travel and doors. Check encounter rules and reward requirements."
          if n=="In Service Of Yalahar" then sheet.hint="Choose P (Palimuth) or A (Azerus) per mission. Follow only that side of each row." end
        end
        if area=="Legacy" then sheet.hint="Historical route only. Check availability on Origins before starting." end
        add("Checklist",function()detail(n)end)
        if columns==3 then
          if chapters then add("Chapters",chapters)
          else add("Walkthroughs",function()questPage("Walkthroughs")end) end
        end
        if first<=#steps then
          add("Jump to step "..first,function()
            page=1+math.floor((first-1)/(rows-1))
          end)
        else add("[x] Steps checked") end
        pinRows()
        for i,v in ipairs(steps)do
          local key="walk_"..v[1]
          local line=v[2].." "..v[3]
          local function check()
            refreshRecord()
            local last=page
            r[key]=not r[key]
            if not r.finished then r.started=true end
            p.routes1912[n]=r
            d.commit() walk() page=last
          end
          local label=(r[key] and "[x] " or "[ ] ")..i
          if columns==3 then
            local title=label.."   "..(v[4] or "Step")
            if i==target then sheet.focus=title end
            add(title,check,line)
            add(v[2],check,line)
          else
            local title=label.." "..v[2]
            if i==target then sheet.focus=title end
            add(title,check,line)
          end
          add(v[3],check,line)
        end
      end)
      if target then page=1+math.floor((target-1)/(rows-1)) end
    end
    if steps and steps[1][4] then
      chapters=function()
        sheetPage(n.." / Chapters","Select a chapter to view its first step. Your progress stays unchanged.",function()
          add("Checklist",function()detail(n)end)
          add("Walkthrough",walk)
          pinRows()
          for i,v in ipairs(steps)do
            if v[4] then
              local target=i
              add(i..". "..v[4],function()walk(target)end)
            end
          end
        end)
      end
    end
    local function save()
      local last=page
      p.routes1912[n]=r d.commit() detail(n) page=last
    end
    local function guide()
      sheetPage(n,"Standard references may differ on Origins. Use Next for additional details.",function()
        sheet.grid=true
        add("Checklist",function()detail(n)end)
        add("All quests",function()questPage(filter)end)
        padRow()
        local function field(caption,value)
          if value and value~="" then
            add("  "..caption)
            rowText(value)
            padRow()
          end
        end
        field("ORIGINS","Access routes are open. Level checks, encounter rules and reward conditions can still apply.")
        if spec[5] then add("Origins route",function()book(n,function()detail(n)end,true)end) padRow() end
        field("NOTES",wiki[5])
        field("PLACES",wiki[3])
        field("REWARD HIGHLIGHTS",wiki[4])
        field("SUPPLIES / ACCESS",spec[2]:gsub("|"," / "))
        if not spec[5] then field("MISSIONS",spec[3]:gsub("|"," / ")) end
      end)
    end
    local function linkPage(label,url,back)
      sheetPage(n.." / "..label,"External reference. If the client blocks links, use the corresponding source in JOURNAL.md.",function()
        sheet.grid=true
        add("Return",back)
        add("Open in browser",function()
          local openUrl=g_platform and g_platform.openUrl
          local ok,result=pcall(openUrl,url)
          message=ok and result~=false and "Requested external browser" or "Browser API unavailable. See JOURNAL.md."
        end)
        add("Copy link",function()
          local ok,result=pcall(g_window and g_window.setClipboardText,url)
          message=ok and result~=false and "Link copied" or "Copy unavailable. See JOURNAL.md."
        end)
        padRow()
        rowText(url)
      end)
    end
    local facts=QuestField23[n]
    local function landmarks()
      sheetPage(n.." / Landmarks","Standard map. Direction is a straight bearing. Click a coordinate for a map link. No movement.",function()
        add("Checklist",function()detail(n)end)
        add("Your position",function()
          local me=g_game.getLocalPlayer()
          local at=me and me.getPosition and me:getPosition()
          message=at and ("You are at "..at.x..", "..at.y..", "..at.z) or "Position unavailable"
        end)
        pinRows()
        for _,point in ipairs(facts.pins)do
          local label,x,y,z=point[1],point[2],point[3],point[4]
          local xyz=x..","..y..","..z
          local function map() linkPage("Map", "https://tibiamaps.io/map#"..xyz..":2",landmarks) end
          local function bearing()
            local me=g_game.getLocalPlayer()
            local at=me and me.getPosition and me:getPosition()
            if not at or not at.x or not at.y or not at.z then return label end
            local dx,dy,dz=x-at.x,y-at.y,z-at.z
            local function delta(v,a,b) return v==0 and "" or " "..math.abs(v)..(v<0 and a or b) end
            return dx==0 and dy==0 and dz==0 and "Here" or delta(dx,"W","E")..delta(dy,"N","S")..delta(dz," up"," down")
          end
          add(label,map)
          add(columns==3 and xyz or function()return xyz.." / "..bearing()end,map)
          if columns==3 then add(bearing,map) end
        end
      end)
    end
    local function dossier()
      sheetPage(n.." / Field notes","Standard NPC topics, not a script. Check Origins rules before committing to a faction or trade.",function()
        add("Checklist",function()detail(n)end)
        add("Wiki guide",guide)
        pinRows()
        for _,npc in ipairs(facts.people or {})do
          add("  "..npc[1])
          if npc[2]~="" then rowText(npc[2]) end
          padRow()
        end
        for _,pair in ipairs({{"BOSSES",facts.boss},{"ENCOUNTERS",facts.foes}})do
          if pair[2] then
            add("  "..pair[1])
            for _,name in ipairs(pair[2])do add(name) end
            padRow()
          end
        end
      end)
    end
    local sketches=QuestSketch23[n]
    local function puzzle(j)
      local entry=sketches[j]
      sheetPage(entry[2],entry[3],function()
        add("Checklist",function()detail(n)end)
        add("Directions",function()
          sheetPage(entry[2],entry[3],function()
            sheet.grid=true
            add("Diagram",function()puzzle(j)end)
            add("Checklist",function()detail(n)end)
            pinRows()
            rowText(entry[3])
          end)
        end)
        if #sketches>1 then add("Diagram "..j.."/"..#sketches.." >",function()puzzle(j%#sketches+1)end) end
        sheet.grid=true
        sheet.sketch=entry[1]
      end)
    end
    if mode=="chapters" then chapters() return end
    if mode=="resume" then walk(nextStep(n,r) or 1) return end
    local help=access and "Origins opens travel and doors. Level, fight and reward rules still apply." or
      "Wiki guide opens locations and rewards. Checklist edits are local."
    sheetPage(n,guideHint or help,function()
      sheet.grid=true
      add("All quests",function()questPage(filter)end)
      if not r.finished then add(r.started and "Pause" or "Start",function()refreshRecord() if not r.finished then r.started=not r.started end save()end) end
      local reopen=r.finished
      add(reopen and "Reopen" or "Complete",function()refreshRecord() r.finished=not reopen r.started=true save()end)
      if steps then
        add((kind and "Steps " or "Walkthrough ")..progress(),walk)
        if kind and nextStep(n,r) then add("Resume step "..nextStep(n,r),function()walk(nextStep(n,r))end) end
        if chapters then add("Chapters",chapters) else add("  "..(kind or QuestWalkArea19(n)):upper(),walk) end
      end
      if spec[5] then add("Origins route",function()book(n,function()detail(n)end,true)end) end
      add("Detailed guide",function()book(n,function()detail(n)end)end)
      add("Wiki guide",guide)
      if sketches then add("Puzzle diagrams",function()puzzle(1)end) end
      if facts.pins then add("Landmarks ("..#facts.pins..")",landmarks) end
      if facts.people or facts.boss or facts.foes then add("Field notes",dossier) end
      if facts.url then add("Guide link",function()linkPage("Guide",facts.url,function()detail(n)end)end) end
      if QuestMission23[n] then
        add("Log missions",function()
          sheetPage(n.." / Log missions","Enable Auto log and select the quest in the game log. Matches leave manual steps alone.",function()
            add("Checklist",function()detail(n)end)
            add("Wiki guide",guide)
            pinRows()
            for _,m in ipairs(QuestMission23[n])do
              local key=n.."#"..m[1]
              add(m[1]..". "..m[2],nil,m[2])
              add(function()
                if p.missionLog23 and p.missionLog23[key] then return "Seen complete" end
                return Collections18.logStatus(key)=="listed" and "Listed" or "Unconfirmed"
              end)
              padRow()
            end
          end)
        end)
      end
      if p.autoLog23 then add(function()return Collections18.logStatus(n) or "No visible match" end) end
      if spec[1]>0 then add("Level "..spec[1]) elseif wiki[1]~="" and wiki[1]~="0" then add("Level "..wiki[1]) end
      if wiki[2]~="" then add("Suggested "..wiki[2]) end
      if wiki[3]~="" then add("Where: "..wiki[3]:match("^[^,]+"),guide,wiki[3]) end
      if wiki[4]~="" then add("Reward: "..wiki[4]:match("^[^,]+"),guide,wiki[4]) end
      if wiki[5] then rowText(wiki[5]) end
      if spec[5] then add("  ORIGINS RULES",guide) end
      padRow()
      for i=3,2,-1 do
        local index=0
        if spec[i]~="" then padRow() add(i==3 and "  MISSIONS" or "  MATERIALS / ACCESS") end
        for entry in spec[i]:gmatch("[^|]+")do
          index=index+1
          local key=(i==3 and "m" or "i")..index
          local name=entry
          add((r[key] and "[x] " or "[ ] ")..entry:sub(1,25),function()
            refreshRecord()
            r[key]=not r[key] r.started=true r.finished=false save() message=name
          end,entry)
        end
      end
    end)
  end
  sheetPage("Quests","Choose a group. Use Next for more titles. [x] is complete, + is active.",function()
    sheet.grid=true
    if not filter then
      add(function()return p.autoLog23 and "Auto log ON" or "Auto log OFF" end,function()
        p.autoLog23=not p.autoLog23
        Collections18.pollLog()
        d.commit()
        message=p.autoLog23 and "Keep Quest Log open. Only confirmed completions save automatically." or "Log matching stopped"
      end,"Every 4 seconds read visible Quest Log titles. Save explicit completions after two scans.")
      add(function()return p.autoLog23 and (Collections18.logStatus() or "Open Quest Log") or "How log matching works" end,function()
        sheetPage("Automatic matching","Only explicit completion labels are saved. Manual steps stay separate.",function()
          sheet.grid=true
          add("Groups",function()questPage()end)
          padRow()
          rowText("Enable Auto log. Open the game Quest Log with completed rows shown. Wait eight seconds after each scroll. Unmarked titles remain listed only. No hidden steps or mission progress are inferred.")
        end)
      end)
      for _,t in ipairs({"Rookgaard","Walkthroughs","Mainland guides","Access chains","Active","Complete","All","Endgame","Outfits","Events","World changes","Quest groups","Origins","Reference","Routes","Diagrams","Landmarks","A-D","E-H","I-L","M-P","Q-T","U-Z"})do
        local group=t
        add(t,function()questPage(group)end)
      end
      add("Origins access",function()
        sheetPage("Origins access","Rules from the supplied server guide.",function()
          add("Groups",function()questPage()end) add("Origins",function()questPage("Origins")end) pinRows()
          rowText("Quest areas, doors, travel and boss entrances are open to everyone. Level checks, cooldowns, fight mechanics, room limits and reward conditions still apply unless a specific exception is listed.")
        end)
      end)
      add("Other Tibia guides",moreBooks)
      add("Review log gaps",gaps)
      return
    end
    add("Groups",function()questPage()end)
    sheet.title="Quests / "..filter
    if filter=="Access chains" then
      sheet.title="Access chains"
      sheet.hint="Origins opens doors and travel. Use these steps for missions and rewards."
      add("  CHAPTERS")
      if columns==3 then add("  FIRST UNCHECKED") end
      pinRows()
      for _,entry in ipairs(QuestAccess21)do
        local name,short=entry[1],entry[2]
        local record=p.routes1912[name] or {}
        local first=nextStep(name,record)
        local count=#QuestWalk18[name]
        add((record.finished and "[x] " or record.started and "+ " or "")..short,function()detail(name)end,name)
        add(short.." chapters",function()detail(name,"chapters")end,name)
        if columns==3 then
          if record.finished or not first then
            add(record.finished and "[x] Complete" or "Review reward",function()detail(name)end)
          else
            add("Step "..first.." of "..count,function()detail(name,"resume")end,name)
          end
        end
      end
      return
    end
    for _,k in ipairs(d.keys(QuestIndex1912))do
      local n=k
      local r=p.routes1912[n] or {}
      local letter=n:gsub("^The ",""):sub(1,1):upper()
      if filter=="All" or filter=="Diagrams" and QuestSketch23[n] or filter=="Landmarks" and QuestField23[n].pins or filter==QuestGuide22[n] or filter=="Origins" and QuestIndex1912[n][5] or filter=="Mainland guides" and QuestWalk18[n] and QuestWalkArea19(n)=="Mainland" or filter=="Walkthroughs" and QuestWalk18[n] or filter=="Rookgaard" and QuestIndex1912[n][6] or
        filter=="Active" and r.started and not r.finished or filter=="Complete" and r.finished or
        filter:find("-") and letter>=filter:sub(1,1) and letter<=filter:sub(3,3) then
        add((r.finished and "[x] " or r.started and "+ " or "")..n,function()detail(n)end,n)
      end
    end
    if #items==1 then add("No entries in this group") end
  end)
end

renderSheet=function()
  if not sheet or sheet.owner~=(Collections18 and Collections18.stashOwner()) then
    items={} sheet={title="Reopen after login",hint="Character changed."} return
  end
  if sheet.content then sheet.content()
  elseif sheet.section==1 then questPage()
  elseif sheet.section==3 then activityPage("bosses")
  elseif sheet.section==4 then activityPage("tasks",sheet.report and sheet.report.group)
  elseif sheet.section==5 then outfitPage()
  elseif sheet.section==13 then
    sheetPage("Forge controls","Open Forge > Conversion. Auto spends dust above the threshold.",function()
      local sections=DashboardSections191()
      for _,w in ipairs(sections["Rarity / Forge"] or {})do mirror(w) end
      if #items==0 then add("Main > Rarity / Forge") end
    end)
  elseif sheet.section==15 then
    local report=sheet.report
    sheetPage(report.title,report.hint,function()
      report.draw(add,rowText,columns,rows)
    end)
  elseif sheet.section==14 then
    sheetPage("Resupply and depot","Configure while paused. Check the route, arm Restock, then start at TBHunt.",function()
      sheet.grid=true
      if columns==3 then
        Shop175.panel(add,true)
        if rows>=7 then sheet.pin=15 end
        return
      end
      local cells={}
      Shop175.panel(function(title,cb,tip) cells[#cells+1]={title,cb,tip} end)
      local function emit(i)
        local v=cells[i]
        if v then add(v[1],v[2],v[3]) end
      end
      for i=1,3 do
        emit(i) emit(i+12)
        emit(i+3) emit(i+6)
        emit(i+9) add("")
      end
      for i=19,#cells,3 do
        emit(i) emit(i+1)
        if cells[i+2] then add("Low / max price") emit(i+2) end
      end
    end)
  elseif sheet.section==9 then shopList()
  else
    local report=sheet.report
    sheetPage(report.title,"Use Back and Next to browse. Return through the left menu.",function()
      for _,line in ipairs(report.lines)do rowText(line) end
    end)
  end
end

local journalVersion,journalTitle,journalHint
local function targetLine()
  local target=g_game.getAttackingCreature and g_game.getAttackingCreature()
  if not target then return "No target" end
  local hp=target.getHealthPercent and target:getHealthPercent()
  return target:getName()..(hp and ("   "..hp.."%") or "")
end
local function spellLine()
  local status=spellState()
  return status or "No active rotation"
end
local function lockLine()
  local lock=Combat15 and Combat15.lockRemaining and Combat15.lockRemaining()
  if not lock then return "Attack timer unavailable" end
  return lock>0 and string.format("Attack lock   %.1f s",lock/1000) or "Attack lock clear"
end
local function build()
  items={}
  local sections,selected=DashboardSections191()
  role=selected
  hints[2]=selected=="Rookstayer" and "Edit spell words here, then enable. Always repeats healing even at full HP."
    or "Use one rotation at a time. More controls are on Next."
  local function section(k,first,last)
    local list=sections[k]
    if not list then return end
    for i=first or 1,math.min(last or #list,#list) do mirror(list[i]) end
  end
  local function countLinks()
    local n=0
    for _,list in pairs(sections) do
      for _,widget in ipairs(list) do if type(widget.onClick)=="function" then n=n+1 end end
    end
    return n
  end
  local function aim()return "Targeting"..flag(TargetBot.isOn()) end
  local function toggle()commands().toggle()end
  local function stats()
    if SessionReadout191 then
      for i=1,3 do
        local index=i
        add(function()local s={SessionReadout191()} return s[index] end)
      end
    end
  end
  if tab==12 then renderSheet()
  elseif tab==1 then
    local grouped=columns==3 and rows==8
    local links={
      {"Quest journal",function()OpenCards1914(1)end},
      {"Grizzly Tasks",function()OpenCards1914(4)end},
      {"Bosses",function()OpenCards1914(3)end},
      {"Outfit Materials",function()OpenCards1914(5)end}
    }
    for _,i in ipairs({10,2,3,4,5,6,7,8,9,11}) do
      local dest=i
      links[#links+1]={titles[i],function()open(dest)end}
    end
    cfg.pins26=cfg.pins26 or {1,2,3,4,5}
    if editing then
      add("Done",function()editing=false page=1 build()end)
      add("Reset favorites",function()cfg.pins26={1,2,3,4,5} build()end)
      for i,v in ipairs(links) do
        local id,pos=i,nil
        for j,pin in ipairs(cfg.pins26) do if pin==id then pos=j end end
        add((pos and "[x] " or "[ ] ")..v[1],function()
          if pos then table.remove(cfg.pins26,pos)
          elseif #cfg.pins26<5 then table.insert(cfg.pins26,id)
          else message="Five favorites saved. Remove one before adding another." return end
          build()
        end)
      end
      return
    end
    local function windowControls()
      add(function()return DashboardIsCompact191() and "Restore sidebar" or "Compact sidebar" end,function()
        if not DashboardIsCompact191() and countLinks()==0 then
          message="No sidebar links. Keep the original controls visible."
          return
        end
        DashboardCompact191(not DashboardIsCompact191())
      end,"Hide section headers in Main. Restore sidebar remains accessible.")
      add("Check window",function()
        local size=window:getWidth().." x "..window:getHeight()
        tell("UI OK "..size)
        local linked=countLinks()
        message=size.." | "..linked.." sidebar callbacks | "..(window.setPosition and "Position API present" or "Default position")
        if linked==0 then message=size.." | No sidebar callbacks found. Keep the sidebar open." end
      end)
      add("Center window",function()cfg.x,cfg.y=nil,nil resize()end)
    end
    if grouped then add("  HUNT") end
    add("Start both",function()commands().start()end,"Start the selected route and targeting profile.")
    add("Target only",function()commands().target()end,"Stop the route and enable targeting.")
    add(aim,toggle,"Toggle TargetBot without changing the route.")
    add(function()return "Cave"..flag(CaveBot.isOn())end)
    add(function()return Supply17 and Supply17.dashboardStatus() or "No supplies" end)
    if grouped then if FieldKit then add("Field Kit",FieldKit.home) else add("") end add("") add("  FAVORITES") else windowControls() end
    for i=1,5 do
      local v=links[cfg.pins26[i]]
      if v then add(v[1],v[2]) elseif grouped then add("") end
    end
    add("Edit favorites",function()editing=true page=1 build()end)
    if grouped then add("") add("  LIVE COMBAT") end
    add(targetLine,nil,"Current target and remaining health")
    add(spellLine,nil,"Active spell controller status")
    add(lockLine,nil,"Shared attack delay. Individual cooldowns and healing still apply.")
    if grouped then add("  WINDOW") elseif window:getHeight()<600 or cfg.fold26 then stats() end
    if grouped then windowControls() end
  elseif tab==2 then
    if selected=="Rookstayer" then
      section(selected,1,12)
      section("Wave aim")
      section(selected,13)
    else
      if selected=="Knight" or selected=="Paladin" then section(selected) end
      section("Wave aim")
    end
    if selected~="Knight" then section("Combat") section("Actions") end
  elseif tab==3 then
    if selected=="Paladin" then section("Paladin") end
    section("Inventory")
    section("Rarity / Forge")
  elseif tab==4 then
    add(aim,toggle)
    add("Target only",function()commands().target()end)
    add("Add rule",function()TargetBot.dashboardAdd()end,"Open the native creature editor for a new rule.")
    add("Edit selected rule",function()
      if TargetBot.targetList:getFocusedChild() then TargetBot.dashboardEdit()
      else message="Select a rule in the Target tab first." end
    end)
    add(function()return "Rules "..TargetBot.targetList:getChildCount() end)
    section("Stake")
  elseif tab==5 then
    local r=CaveBot.Recorder
    add(function()return "Route"..flag(CaveBot.isOn()) end,function()
      if CaveBot.isOn() then CaveBot.setOff() CaveBot.resetWalking()
      elseif not r.isOn() then HuntPaused=false CaveBot.setOn() end
    end)
    add(function()return "Recording"..flag(r.isOn()) end,function()
      if r.isOn() then r.disable()
      elseif CaveBot.isOn() or TargetBot.isOn() then message="Pause hunt before recording."
      else r.enable() end
    end,"Start appending waypoints or stop and save.")
    add("Nearest waypoint",r.nearest)
    add("Toggle auto tools",r.toggleTools)
    add(function()return "Waypoints "..CaveBot.actionList:getChildCount()end)
    section("Recorder")
  elseif tab==6 then
    if Shop175 and Shop175.panel then add("Resupply and depot",function()OpenCards1914(14)end) end
    add("NPC shop cards",function()OpenCards1914(9)end)

    for _,k in ipairs({"Inventory","Supplies","Backpacks","Stash","NPC trade"}) do section(k) end
  elseif tab==7 then
    local c=Collections18
    if c and c.library and not classic then
      local d=c.library()
      journalVersion=c.version()
      journalTitle="Collections    /    1.9.39"
      journalHint="Choose a section. Green checks indicate recorded completions."
      if not d then add("Waiting for login") return end
      local p=d.p
      local function count(t,check)
        local total=0
        for _,v in pairs(t or {})do if not check or check(v) then total=total+1 end end
        return total
      end
      local function group(caption,buttons,summary)
        add("  "..caption)
        for _,entry in ipairs(buttons)do add(entry[1],entry[2]) end
        add(summary)
        if columns==3 then for i=#buttons+3,rows do add("") end end
      end
      local function link(n)return function()OpenCards1914(n)end end
      group("01    QUESTS",{
        {"Quests",link(1)},{"Read Quest Log",readNative},{"Bot Journal",function()launchJournal(1)end},
        {"Rewards",link(7)},{"Classic controls",function()classic=true c.resetView() build()end}
      },function()return count(p.routes1912,function(r)return r.finished end).." quests complete"end)
      group("02    HUNTING",{
        {"Grizzly Tasks",link(4)},{"Bosses",link(3)},{"Bestiary",link(2)},
        {"Suggest Hunts",link(8)},{"Task history",function()OpenCards1914(4,{group="done"})end}
      },function()return count(p.tasks).." tracked tasks"end)
      group("03    MATERIALS",{
        {"Outfit Materials",link(5)},{"Stash counts",link(6)},{"NPC orders",link(9)},
        {"Forge controls",function()OpenCards1914(13)end},{"Backpacks",function()open(10)end}
      },function()return count(p.finished,function(x)return x end).." outfits complete"end)
      return
    end
    if c and c.dashboard then
      journalVersion=c.version()
      local home
      journalTitle,home,journalHint=c.dashboard(add)
      if home then
        add("Outfit Materials",function()OpenCards1914(5)end)
        add("Bosses",function()OpenCards1914(3)end)
        section("Collections")
      end
    else section("Collections") end
  elseif tab==8 then section("Analytics")
  elseif tab==11 then gameControls()
  elseif tab==10 then
    if Bags172 and Bags172.browser then
      Bags172.resetPicker()
      tab=12
      sheet={section=10,owner=Collections18 and Collections18.stashOwner()}
      bagPage()
    elseif Bags172 and Bags172.controls then Bags172.controls(add) else section("Backpacks") end
  else
    add(function()return "Store shortcuts"..flag(#dock>0)end,toggleDock,"Try adding D and B to empty cells below Store. Click again to remove.")
    section("Classes")
    section("Monitor")
    add("Sidebar controls",function()DashboardCompact191(false) hide()end)
  end
end
local function meters()
  local me=g_game.getLocalPlayer()
  local name=me and me.getName and me:getName() or role or "Character"
  local level=me and me.getLevel and me:getLevel()
  text(window.healthTitle,name..(level and ("     /     Level "..level) or ""))
  local xp=me and me.getLevelPercent and tonumber(me:getLevelPercent())
  if xp then xp=math.min(100,math.max(0,math.floor(xp))) end
  text(window.xpValue,xp and xp.."%" or "Unavailable")
  if xp and xp>0 and window.xpTrack:isVisible() then
    window.xpFill:setWidth(math.max(1,math.floor((window.xpTrack:getWidth() or 0)*xp/100)))
    window.xpFill:show()
  else window.xpFill:hide() end
  for _,key in ipairs({"hp","mp"}) do
    local value=math.max(0,math.min(100,math.floor(key=="hp" and hppercent() or manapercent())))
    local track,fill=window[key.."Track"],window[key.."Fill"]
    if track:isVisible() then
      local width=track:getWidth() or 0
      if value==0 or width<=0 then fill:hide()
      else fill:setWidth(math.max(1,math.floor(width*value/100))) fill:show() end
    end
    text(window[key.."Value"],value.."%")
  end
  local state,xp,gp="Analytics off","XP/h ?","gp/h ?"
  if SessionReadout191 then state,xp,gp=SessionReadout191() end
  text(window.sessionTime,state)
  text(window.sessionXp,xp)
  text(window.sessionGold,gp)
end
local function indexOfCell(i)
  local row,col=(i-1)%8+1,math.floor((i-1)/8)
  if tab==12 and sheet.grid then
    local slot=(row-1)*columns+col+1
    local pin=sheet.pin or 0
    return slot<=pin and slot or slot+(page-1)*(columns*rows-pin)
  end
  return (page-1)*columns*rows+row+col*rows
end
local function pageCount()
  local pin=tab==12 and sheet.pin or 0
  return math.max(1,math.ceil((#items-pin)/(columns*rows-pin)))
end
local function drawSketch(id)
  local v=window.questSketch
  if not v then return end
  if not id then v:hide() return end
  local w=math.min(640,window:getWidth()-260,math.floor((window:getHeight()- (window:getHeight()>=600 and 311 or 198)-110)*640/260))
  v:setWidth(w) v:setHeight(math.floor(w*260/640))
  if window.loadedQuestSketch~=id then
    local folder="cavebot_1.4"
    local ok,name=pcall(function()return modules.game_bot.contentsPanel.config:getCurrentOption().text end)
    if ok and type(name)=="string" and name:match("^[%w_. %-]+$") then folder=name end
    local path="/bot/"..folder.."/dashboard/quests/"..id..".png"
    if g_resources and g_resources.fileExists and not g_resources.fileExists(path) then return end
    if v:setImageSource(path)==false then return end
    window.loadedQuestSketch=id
  end
  v:show()
  return true
end
local function draw()
  local _,selected=DashboardSections191()
  if role~=selected or (tab==7 and Collections18 and Collections18.version and journalVersion~=Collections18.version()) then
    page=1 build()
  end
  if tab==7 and Collections18 and Collections18.prepare then Collections18.prepare() end
  if tab==12 and sheet.owner~=(Collections18 and Collections18.stashOwner()) then
    items={} sheet={title="Character changed",hint="Reopen the section.",owner=Collections18.stashOwner()}
  end
  local sketch=tab==12 and sheet.sketch
  local okPicture,visible=pcall(drawSketch,sketch)
  if window.questSketch and not (okPicture and visible) then window.questSketch:hide() end
  local pages=pageCount()
  page=math.max(1,math.min(page,pages))
  text(window.actionTitle,(tab==12 and sheet.title or tab==7 and journalTitle or titles[tab]).."    "..page.." / "..pages)
  text(window.headline,(role or "Main").."   /   "..(tab==12 and (sheet.section==10 and not sheet.report and "Backpacks" or "TibiaBot 1.9.39") or titles[tab]))
  if tab==12 and sheet.section==14 and columns==3 then
    text(window.headline,Shop175.summary())
    window.headline:setColor("#edcc8d")
  elseif tab==12 and sheet.section==10 and Bags172 and Bags172.summary then
    local ok,line=pcall(Bags172.summary)
    if ok then
      text(window.headline,line)
      window.headline:setColor((line:find("LOW") or line:find("nearly full")) and "#ffae88" or "#90dfc6")
    end
  else window.headline:setColor("#edcc8d") end
  if window.crest.setImageSource and window.crestRole~=role then
    pcall(function()
      window.crest:setImageSource(artRoot..role..".png")
      window.crestRole=role
    end)
  end
  pcall(meters)
  local ok,line,color=pcall(liveStatus)
  if not ok then line,color="Hunt status unavailable","#ff9999" end
  text(window.live,line)
  window.live:setColor(color)
  if window.live.setTooltip then window.live:setTooltip(line) end
  text(window.foot,message or (tab==12 and sheet.hint) or (tab==7 and journalHint) or hints[tab])
  for i,n in ipairs(nav) do
    n:setColor(i==tab and "#ffe1a0" or "#dfebe9")
    if n.setBorderColor then pcall(function()n:setBorderColor(i==tab and "#e6b969" or "#415b62")end) end
    if n.setBackgroundColor then n:setBackgroundColor(i==tab and "#354036" or "#132630") end
    local icon=n.badge26
    if icon then
      if cfg.fold26 or window.menuTitle:getWidth()>=165 then icon:show() else icon:hide() end
    end
    text(n,cfg.fold26 and (icon and "" or titles[i]:sub(1,3)) or titles[i])
  end
  for i,c in ipairs(cells) do
    local row=(i-1)%8+1
    local index=indexOfCell(i)
    local item=items[index]
    if i>columns*8 or row>rows or not item or item.caption=="" then c:hide()
    else
      local title=type(item.caption)=="function" and item.caption() or item.caption
      title=tostring(title or "")
      if c.icon27 then c.icon27:hide() end
      if item.icon and c.getWidth and (c:getWidth() or 0)>=146 then
        pcall(function()
          if g_things and g_things.isValidDatId and not g_things.isValidDatId(item.icon,0) then return end
          c.icon27=c.icon27 or UI.createWidget("BagIcon27",c)
          if c.icon27:setItemId(item.icon)~=false then
            c.icon27:show()
            local n=math.floor((c:getWidth()-56)/7)
            title="    "..(#title>n and (title:sub(1,n-2).."..") or title)
          end
        end)
      end
      text(c,title)
      c:setEnabled(item.run~=nil)
      local color=title:match(" ON$") and "#88ed9d" or title:match(" OFF$") and "#ff9999"
        or (item.run and "#f4f5fa" or "#b7dbde")
      if title:sub(1,3)=="[x]" then color="#82dea2"
      elseif tab==12 and title:find("%d+/%d+") then color="#f2cd88" end
      if tab==12 and title:find("^Level ") then color="#a4d6fe" end
      if (tab==1 or tab==7 or tab==12) and title:sub(1,2)=="  " then
        color=title:find("02    ") and "#8fdbbd" or title:find("03    ") and "#c5a5ec" or "#e6c182"
      end
      if tab==12 and sheet.focus==title then color="#8ee2bf" end
      if tab==12 and sheet.grid and title:match("^%u[%u ]+$") then color="#dbb980" end
      if c.setBorderColor then
        pcall(function()c:setBorderColor(tab==12 and (title:sub(1,3)=="[x]" and "#469d81" or item.run and "#507277" or "#354c54") or "#40575e")end)
      end
      if tab==12 and (title=="Origins route" or title=="Detailed guide" or title=="Origins access" or title:match("^Resume section")) then
        color="#ffe2a4"
        if c.setBorderColor then pcall(function()c:setBorderColor("#c79e5d")end) end
      end
      if c.setBackgroundColor then
        c:setBackgroundColor(not item.run and "#10232b" or title:match(" ON$") and "#163832"
          or title:match(" OFF$") and "#36252c" or "#192f39")
        if not item.run and c.setBorderColor then c:setBorderColor("#10232b") end
      end
      if tab==12 and sheet.section==14 and title:match(" LOW$") then color="#ffad83" end
      if (tab==1 or tab==12 and (sheet.section==14 or sheet.section==15)) and title:match("^  ") then
        color="#edcc8d"
        if c.setBackgroundColor then c:setBackgroundColor("#1e3740") end
      elseif tab==1 and title=="Start both" then
        color="#b0ffe3"
        if c.setBackgroundColor then c:setBackgroundColor("#195448") end
      elseif tab==1 and item.caption==targetLine then color="#edcc8d"
      elseif tab==1 and item.caption==spellLine then color="#8edac8" end
      c:setColor(color)
      local tip=item.tip or (title.." | "..(tab==12 and sheet.hint or hints[tab]))
      if c.setTooltip and tooltips[i]~=tip then
        c:setTooltip(tip)
        tooltips[i]=tip
      end
      c:show()
    end
  end
end
local function safeDraw()
  stage="draw"
  if not pcall(draw) then fallback() end
end
local function click(i)
  if not active then return end
  local item=items[indexOfCell(i)]
  if tab==12 and sheet.owner~=(Collections18 and Collections18.stashOwner()) then safeDraw() return end
  if not item or not item.run then return end
  message=nil
  if not pcall(item.run) then message="Control unavailable. Use the original tab." end
  if active and not (journal and journal.visible) then safeDraw() end
end
local function bind()
  nav,cells,tooltips={},{},{}
  for i,title in ipairs(titles) do
    local n=UI.createWidget("HuntNav191",window.rail)
    nav[i]=n
    pcall(function()
      local badge=UI.createWidget("HuntIcon26",n)
      if badge:setImageSource(artRoot..i..".png")~=false then n.badge26=badge end
    end)
    local index=i
    n.onClick=function()
      editing=false
      cfg.last26=index
      if index==7 then classic=false end
      if index==7 and Collections18 and Collections18.resetView then Collections18.resetView() end
      page,tab,message=1,index,nil
      stage="section"
      if pcall(build) then safeDraw() else fallback() end
    end
    if n.setTooltip then n:setTooltip(title.."  /  "..hints[i]) end
  end
  for i=1,24 do
    local c=UI.createWidget("HuntCell191",i<=8 and window.body.colA or i<=16 and window.body.colB or window.body.colC)
    local index=i
    cells[i]=c
    c.onClick=function()click(index)end
  end
  local function turn(delta)
    if journal and journal.visible then return journal.turn(delta) end
    if tab==12 and sheet.owner~=(Collections18 and Collections18.stashOwner()) then safeDraw() return end
    local dest=page+delta
    if tab==12 and sheet.turn and (dest<1 or dest>pageCount()) then sheet.turn(delta)
    else page=dest end
    message=nil safeDraw()
  end
  window.prevPage.onClick=function()turn(-1)end
  window.nextPage.onClick=function()turn(1)end
  window.menuTitle.onClick=function()
    cfg.fold26=not cfg.fold26
    page=1
    resize() build() safeDraw()
  end
  window.dismiss.onClick=hide
  window.onEscape=hide
  window.stopHunt.onClick=function()
    if pcall(function()commands().pause()end) then message="Hunt paused. HP and independent tools can still run."
    else message="Use Pause hunt in Main." end
    if journal and journal.visible then journal.refresh() local _,line=pcall(liveStatus) text(window.live,line) else safeDraw() end
  end
  window.sizing.onClick=function()
    cfg.large=cfg.large==false
    page=1
    stage="resize"
    if pcall(resize) then if tab==7 or tab==12 and sheet.grid then build() end if journal and journal.visible then journal.refresh() else safeDraw() end else fallback() end
  end
end
launchJournal=function(section,report)
  journalError="Check collections.lua"
  if not (Collections18 and Collections18.library) then return false end
  local ok,why=pcall(function()
    journal=legacy
    if not journal then
      if not Journal1912 then dofile("/dashboard/journal.lua") end
      journal=Journal1912(window,function()page,message=1,nil build() safeDraw() end)
    end
    legacy=journal
    journal.open(section,report)
  end)
  if not ok and journal then journal.close() end
  if not ok or not journal.visible then
    journalError="Journal: "..tostring(not ok and why or journal.error or "UI unavailable"):sub(-68)
    tell(journalError)
  end
  return ok and journal and journal.visible
end
open=function(initial)
  editing=false
  if journal then journal.close() end
  if not style then
    stage="style"
    importStyle("/dashboard/window.otui")
    style=true
  end
  if not window then
    stage="window"
    window=assert(UI.createWindow("HuntDashboard191"))
    stage="controls"
    bind()
  end
  stage="size"
  resize()
  stage="show"
  window:show()
  window:raise()
  window:focus()
  stage="overview"
  page,tab,message=1,initial or 1,nil
  build()
  draw()
  active=true
  if tab==11 then text(status,"Dashboard open") else tell("Dashboard open") end
end
UI.Button("Open Dashboard",function()
  if not pcall(open,titles[cfg.last26] and cfg.last26 or 1) then fallback() end
end)
function OpenCards1914(section,report)
  if not pcall(open,(section==9 or report and report.shop) and 6 or 1) then fallback() return false end
  if section==15 or section==14 or section==13 or section==9 or section==10 or section==1 or section==3 or section==4 or section==5 then
    sheet={section=section,report=report,owner=Collections18 and Collections18.stashOwner()}
    tab,page,message=12,1,nil
    local ok,err=pcall(build)
    if ok then
      safeDraw()
      if section==1 and (not report or report.guide) and active then
        local ready=pcall(function()
          if not QuestReader25 then dofile("/dashboard/reader.lua") end
          reader=reader or QuestReader25(window,function(home)
            if home then tab,page,cfg.last26=1,1,1 end
            message=nil build() safeDraw()
          end)
          reader.open(role,report and report.guide)
          journal=reader
        end)
        if not ready and reader then reader.close() end
      end
      return true
    end
    tab=1 build() message=tostring(err):sub(-65) safeDraw() return false
  end
  if launchJournal(section,report) then return true end
  message=journalError
  safeDraw()
  return false
end
UI.Button("Quests",function()OpenCards1914(1)end)
UI.Button("Grizzly Tasks",function()OpenCards1914(4)end)
UI.Button("Bosses",function()OpenCards1914(3)end)
UI.Button("Outfit Materials",function()OpenCards1914(5)end)
UI.Button("Bot Journal",function()if pcall(open) then launchJournal(1) end end)
local logWait,logOwner
local function scanLog()
  if not Collections18 or not Collections18.readLog then logWait=nil tell("Update collections.lua") return end
  if logOwner~=Collections18.stashOwner() then logWait=nil tell("Character changed") return end
  local rows,why=Collections18.readLog()
  if rows then
    logWait=nil
    OpenCards1914(11,rows)
  elseif why=="Open the game Quest Log" and logWait>0 then
    tell("Open Quest Log "..logWait.."s")
    logWait=logWait-1
  else
    logWait=nil tell(why or "No quest rows")
  end
end
readNative=function()
  if logWait then logWait=nil tell("Scan cancelled") return end
  logOwner=Collections18 and Collections18.stashOwner and Collections18.stashOwner()
  logWait=30
  scanLog()
end
UI.Button("Read Quest Log",readNative)
UI.Button("Suggest Hunts",function()OpenCards1914(8)end)
UI.Button("Combat controls",function()
  if not pcall(open,2) then fallback() end
end)
UI.Button("Backpacks",function()
  if not pcall(open,10) then fallback() end
end)
UI.Button("Game Interface",function()
  if not pcall(open,11) then fallback() end
end)
status=UI.Label("Dashboard ready")
summary=UI.Label("XP/h ?   gp/h ?")
macro(1000,function()
  if logWait then scanLog() end
  if SessionReadout191 then
    local ok,_,xp,gp=pcall(SessionReadout191)
    if ok and xp and gp then text(summary,xp.."  "..gp:gsub("Est ","")) end
  end
  if not active then return end
  stage="refresh"
  if not pcall(function()
    if window.isVisible and not window:isVisible() then hide() return end
    if window:getWidth()<540 or window:getHeight()<430 then stage="size limited" fallback() return end
    pos()
    if journal and journal.visible then
      local ok,line,color=pcall(liveStatus)
      if ok then text(window.live,line) window.live:setColor(color) end
      journal.refresh()
    else draw() end
  end) then fallback() end
end)
