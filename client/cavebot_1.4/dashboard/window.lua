-- Use the same floating-window path as the native TargetBot editor.
-- The sidebar owns the widgets and remains usable even if no window can be built.
local cfg=storage.dashboard191 or {}
storage.dashboard191=cfg
local window,style,nav,cells,items,tooltips
local page,tab,rows=1,1,8
local role,message,stage,active
local journal,launchJournal,journalError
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
  journal=nil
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
  local large=cfg.large
  local width=math.min(w-16,large and 906 or 700)
  local height=math.min(h-16,750)
  if width<540 or height<430 then stage="screen small" assert(false,stage) end
  window:setWidth(width)
  window:setHeight(height)
  assert(window:getWidth()>=540 and window:getHeight()>=430,"Window too small")
  local full=height>=600
  window.menuTitle:setWidth(math.min(205,math.max(126,math.floor(width*0.27))))
  window.healthFrame:setHeight(full and 113 or 0)
  for _,key in ipairs({"healthFrame","healthTitle","hpCaption","hpTrack","hpFill","hpValue","mpCaption","mpTrack","mpFill","mpValue",
    "sessionFrame","sessionTitle","sessionTime","sessionXp","sessionGold"}) do
    if full then window[key]:show() else window[key]:hide() end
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
local function add(caption,run,tip)
  items[#items+1]={caption=caption,run=run,tip=tip}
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
  local actions=ClassActions and ClassActions.active()
  local reason=actions and ClassActions.spellStatus() or (rook and Rookstayer.spellStatus())
  if not reason and Combat15 then
    reason=Combat15.reason()
    if not reason then
      if WaveAim and WaveAim.listOn() then reason=WaveAim.spellStatus()
      elseif Knight and Knight.active() then reason=Knight.spellStatus()
      elseif Combat15.spellStatus then reason=Combat15.spellStatus() end
    end
  end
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
local journalVersion,journalTitle,journalHint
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
  if tab==1 then
    add("Start both",function()commands().start()end,"Start the selected route and targeting profile.")
    add("Target only",function()commands().target()end,"Stop the route and enable targeting.")
    add(aim,toggle,"Toggle TargetBot without changing the route.")
    add(function()return "Cave"..flag(CaveBot.isOn())end)
    add(function()return "HP "..math.floor(hppercent()).."%    MP "..math.floor(manapercent()).."%"end)
    add(function()return Supply17 and Supply17.dashboardStatus() or "No supplies" end)
    stats()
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
    add("NPC shop cards",function()OpenCards1914(9)end)
    for _,k in ipairs({"Inventory","Supplies","Backpacks","Stash","NPC trade"}) do section(k) end
  elseif tab==7 then
    local c=Collections18
    if c and c.dashboard then
      journalVersion=c.version()
      local home
      journalTitle,home,journalHint=c.dashboard(add)
      if home then section("Collections") end
    else section("Collections") end
  elseif tab==8 then section("Analytics")
  elseif tab==11 then gameControls()
  elseif tab==10 then
    if Bags172 and Bags172.controls then Bags172.controls(add) else section("Backpacks") end
  else
    add(function()return "Store shortcuts"..flag(#dock>0)end,toggleDock,"Try adding D and B to empty cells below Store. Click again to remove.")
    section("Classes")
    section("Monitor")
    add("Sidebar controls",function()DashboardCompact191(false) hide()end)
  end
end
local function meters()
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
local function draw()
  local _,selected=DashboardSections191()
  if role~=selected or (tab==7 and Collections18 and Collections18.version and journalVersion~=Collections18.version()) then
    page=1 build()
  end
  if tab==7 and Collections18 and Collections18.prepare then Collections18.prepare() end
  local pages=math.max(1,math.ceil(#items/(2*rows)))
  page=math.max(1,math.min(page,pages))
  text(window.actionTitle,(tab==7 and journalTitle or titles[tab]).."    "..page.." / "..pages)
  text(window.headline,(role or "Main").."   /   "..titles[tab])
  pcall(meters)
  local ok,line,color=pcall(liveStatus)
  if not ok then line,color="Hunt status unavailable","#ff9999" end
  text(window.live,line)
  window.live:setColor(color)
  if window.live.setTooltip then window.live:setTooltip(line) end
  text(window.foot,message or (tab==7 and journalHint) or hints[tab])
  for i,n in ipairs(nav) do
    n:setColor(i==tab and "#f1cf82" or "#d6d3ce")
    text(n,(i==tab and ">  " or "")..titles[i])
  end
  for i,c in ipairs(cells) do
    local row=(i-1)%8+1
    local index=(page-1)*2*rows+row+(i>8 and rows or 0)
    local item=items[index]
    if row>rows or not item then c:hide()
    else
      local title=type(item.caption)=="function" and item.caption() or item.caption
      title=tostring(title or "")
      text(c,title)
      c:setEnabled(item.run~=nil)
      local color=title:match(" ON$") and "#88ed9d" or title:match(" OFF$") and "#ff9999"
        or (item.run and "#f4f5fa" or "#a9dafa")
      c:setColor(color)
      local tip=item.tip or (title.." | "..hints[tab])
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
  local item=items[(page-1)*2*rows+(i-1)%8+1+(i>8 and rows or 0)]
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
    local index=i
    n.onClick=function()
      if index==7 and launchJournal and launchJournal() then return end
      if index==7 and Collections18 and Collections18.resetView then Collections18.resetView() end
      page,tab,message=1,index,nil
      stage="section"
      if pcall(build) then safeDraw() else fallback() end
    end
    if n.setTooltip then n:setTooltip(hints[i]) end
  end
  for i=1,16 do
    local c=UI.createWidget("HuntCell191",i<=8 and window.body.colA or window.body.colB)
    local index=i
    cells[i]=c
    c.onClick=function()click(index)end
  end
  window.prevPage.onClick=function()if journal and journal.visible then return journal.turn(-1) end page=page-1 message=nil safeDraw()end
  window.nextPage.onClick=function()if journal and journal.visible then return journal.turn(1) end page=page+1 message=nil safeDraw()end
  window.dismiss.onClick=hide
  window.onEscape=hide
  window.stopHunt.onClick=function()
    if pcall(function()commands().pause()end) then message="Hunt paused. HP and independent tools can still run."
    else message="Use Pause hunt in Main." end
    if journal and journal.visible then journal.refresh() local _,line=pcall(liveStatus) text(window.live,line) else safeDraw() end
  end
  window.sizing.onClick=function()
    cfg.large=not cfg.large
    page=1
    stage="resize"
    if pcall(resize) then if journal and journal.visible then journal.refresh() else safeDraw() end else fallback() end
  end
end
launchJournal=function(section,report)
  journalError="Check collections.lua"
  if not (Collections18 and Collections18.library) then return false end
  local ok,why=pcall(function()
    if not journal then
      if not Journal1912 then dofile("/dashboard/journal.lua") end
      journal=Journal1912(window,function()page,message=1,nil build() safeDraw() end)
    end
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
  if not pcall(open) then fallback() end
end)
function OpenCards1914(section,report)
  if not pcall(open,(section==9 or report and report.shop) and 6 or 1) then fallback() return false end
  if launchJournal(section,report) then return true end
  message=journalError
  safeDraw()
  return false
end
UI.Button("Bot Journal",function()OpenCards1914(1)end)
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
UI.Button("Read Quest Log",function()
  if logWait then logWait=nil tell("Scan cancelled") return end
  logOwner=Collections18 and Collections18.stashOwner and Collections18.stashOwner()
  logWait=30
  scanLog()
end)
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
