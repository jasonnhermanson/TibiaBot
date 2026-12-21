-- Runtime clock and cursors stay out of persistent storage.
setDefaultTab("Main")
local finish=HuntSection("Analytics")
local journals=storage.sessions19 or {}
storage.sessions19=journals
local owner,j,running,lastTime,lastXP,baseline
local logs=type(onTextMessage)=="function"
local function clean(s)
  return (s:lower():gsub("%s+"," "):gsub("^ ",""):gsub(" $",""))
end
local function sorted(t)
  local a={}
  for k in pairs(t) do a[#a+1]=k end
  table.sort(a)
  return a
end
local function current()
  local me=g_game.getLocalPlayer()
  local name=me and me:getName()
  name=name and clean(name)
  if not name or name=="" then owner,j,running=nil,nil,false return end
  if name~=owner then
    owner,running=name,false
    journals[name]=journals[name] or {history={},prices={
      ["gold coin"]=1,["platinum coin"]=100,["crystal coin"]=10000
    },costs={},serial=0}
    j=journals[name]
  end
  return me
end
local function experience(me)
  local ok,x=pcall(function()return me:getExperience()end)
  if ok and type(x)=="number" and x>=0 then return x end
end
local function inventory(fresh)
  if not Inventory17 or (Shop175 and Shop175.busy()) or (Bags172 and Bags172.busy())
    or (StashBusy172 and StashBusy172()) then return end
  local s
  if fresh then
    local ok,value=pcall(Inventory17.inspect)
    if ok then s=value end
  else s=Inventory17.snapshot() end
  if s and s.bags>0 and s.time and now>=s.time and now-s.time<=2500 then return s end
end
local function sampleItems(s,fresh)
  if not s.hasCosts then return end
  local inv=inventory(fresh)
  if not inv then s.bagGap=true baseline=nil return end
  if baseline then
    if not fresh and inv.time<=baseline.time then return end
    if baseline.revision~=inv.revision or baseline.equipment~=inv.equipment then
      s.bagGap=true
    else
      if inv.time>baseline.time then s.sampled=true end
      for key in pairs(j.costs) do
        local id=tonumber(key)
        local before,after=baseline.items[id],inv.items[id]
        local loss=(before and before.total or 0)-(after and after.total or 0)
        if loss>0 then s.used[key]=(s.used[key] or 0)+loss end
      end
    end
  end
  baseline=inv
end
local function resume(me)
  local s=j.active
  running,lastTime,lastXP,baseline=true,now,experience(me),nil
  if not lastXP then s.xpGap=true end
  sampleItems(s,true)
end
local function clockOK()
  if now<lastTime or now-lastTime>15000 then
    running=false
    j.active.interrupted=true
    return false
  end
  return true
end
local function sample(me,fresh)
  if not running or not clockOK() then return end
  local s=j.active
  s.ms=s.ms+(now-lastTime)
  lastTime=now
  local x=experience(me)
  if x and lastXP then
    s.xp=s.xp+(x-lastXP)
    s.measured=true
  else s.xpGap=true end
  lastXP=x
  sampleItems(s,fresh)
end
local function article(n)return (clean(n):gsub("^an? ","")) end
local function bump(t,name,n)
  if not t[name] then
    local count=0
    for _ in pairs(t) do count=count+1 end
    if count>=200 or #name>100 then name="(other)" end
  end
  t[name]=(t[name] or 0)+n
end
local function loot(s,monster,body)
  s.kills=s.kills+1
  bump(s.species,article(monster),1)
  body=body:gsub("%s*%(premium loyalty bonus[^%)]*%)",""):gsub("%s*%(rarity bonus[^%)]*%)","")
  body=clean(body):gsub("%.$",""):gsub("(%d),(%d%d%d)","%1%2")
  if body:find("...",1,true) or body:find("…",1,true) then s.unclear=true end
  if body=="" then s.unclear=true return end
  for item in body:gmatch("[^,]+") do
    item=clean(item)
    local count,name=item:match("^(%d+)%s+(.+)$")
    name=article(name or item)
    if name~="nothing" and name~="" then
      if #name>100 or (count and #count>8) then s.unclear=true
      else bump(s.drops,name,tonumber(count) or 1) end
    end
  end
end
if logs then
  onTextMessage(function(_,text)
    if not running or type(text)~="string" then return end
    if not current() or not running or not clockOK() then return end
    local s=j.active
    local line=clean(text)
    local mob,body=line:match("^loot of ([^:]+):%s*(.*)$")
    if mob then loot(s,mob,body) return end
    line=line:gsub(",","")
    local name,amount=line:match("^(.+) loses (%d+) hit%s*points? due to your attack")
    if not name then amount,name=line:match("^you deal (%d+) damage to (.-)%.?$") end
    if amount then
      s.out=s.out+tonumber(amount)
      s.hits=s.hits+1
      bump(s.targets,article(name),tonumber(amount))
      return
    end
    local loss=line:match("^you lose (%d+) hit%s*points?")
    if loss then s.taken=s.taken+tonumber(loss) end
  end)
end
local function rate(n,ms,scale)
  if n==nil or ms<=0 then return end
  return math.floor(n*(scale or 3600000)/ms+0.5)
end
local function fmt(n)return n and tostring(n) or "?" end
local function elapsed(ms)
  local t=math.floor(ms/1000)
  return string.format("%02d:%02d:%02d",math.floor(t/3600),math.floor(t/60)%60,t%60)
end
local function value(name)
  local p=j.prices[name]
  if p==nil and name:sub(-1)=="s" then p=j.prices[name:sub(1,-2)] end
  if p==nil and FieldKit and FieldKit.price then p=FieldKit.price(name) end
  return p
end
local function totals(s)
  local gross,cost,missing=0,0,0
  for n,k in pairs(s.drops) do
    local p=value(n)
    if p then gross=gross+p*k else missing=missing+1 end
  end
  for id,n in pairs(s.used) do cost=cost+n*j.costs[id] end
  local income=s.income or (logs and gross or nil)
  local spend=s.expense or (s.hasCosts and s.sampled and cost or nil)
  local net=income and spend and income-spend
  local partial=(not s.income and (missing>0 or s.unclear or not logs)) or
    (not s.expense and (s.bagGap or not s.sampled or not s.hasCosts))
  return {xp=s.measured and s.xp or nil,ms=s.ms,kills=logs and s.kills or nil,out=logs and s.out or nil,
    taken=logs and s.taken or nil,gross=income,cost=spend,net=net,missing=missing,partial=partial or false,
    xpGap=s.xpGap or false,label=s.label,id=s.id}
end
local function summary(t)
  return {"#"..t.id.." "..t.label.." | "..elapsed(t.ms).." active",
    "Net XP "..fmt(t.xp).." | XP/h "..fmt(rate(t.xp,t.ms))..(t.xpGap and " (XP gaps)" or ""),
    "Observed kills "..fmt(t.kills).." | kills/h "..fmt(rate(t.kills,t.ms)),
    "Damage out "..fmt(t.out).." | DPS "..fmt(rate(t.out,t.ms,1000)).." | damage/h "..fmt(rate(t.out,t.ms)),
    "HP lost "..fmt(t.taken).." | HP lost/h "..fmt(rate(t.taken,t.ms)),
    "Loot "..fmt(t.gross).." gp | loot/h "..fmt(rate(t.gross,t.ms)),
    "Supplies "..fmt(t.cost).." gp | cost/h "..fmt(rate(t.cost,t.ms)),
    "Est. profit "..fmt(t.net).." gp | profit/h "..fmt(rate(t.net,t.ms))..(t.partial and " (partial)" or "")}
end
local function detail(s,t)
  local lines=summary(t)
  local function add(line) lines[#lines+1]=line end
  if s.started then add("Start (Unix seconds) "..s.started) end
  if s.interrupted then add("Clock interruption excluded. Check totals.") end
  if not logs then add("No text message API.") end
  if s.bagGap then add("Bag coverage changed or unavailable. Excluded uncertain intervals.") end
  if not s.hasCosts then add("No supply IDs configured.") end
  if s.income then add("Manual loot total in use.") end
  if s.expense then add("Manual supply total in use.") end
  if s.unclear then add("Some loot could not be parsed.") end
  add("Loot messages, not verified pickups. Unpriced types "..t.missing)
  for _,n in ipairs(sorted(s.drops)) do
    local p=value(n)
    add(s.drops[n].." x "..n.." @ "..fmt(p).." = "..fmt(p and p*s.drops[n]))
  end
  add("Visible supply decreases")
  for _,id in ipairs(sorted(j.costs)) do
    local n=s.used[id] or 0
    add(n.." x ID "..id.." @ "..j.costs[id].." = "..(n*j.costs[id]))
  end
  add("Kills by creature")
  for _,n in ipairs(sorted(s.species)) do add(n.."  "..s.species[n]) end
  add("Damage by target | hits "..s.hits.." | mean hit "..fmt(rate(s.out,s.hits,1)))
  for _,n in ipairs(sorted(s.targets)) do add(n.."  "..s.targets[n]) end
  return table.concat(lines,"\n")
end

local state=UI.Label("Analytics OFF")
local xpLabel=UI.Label("XP/h ?")
local gold=UI.Label("Est gp/h ?")
local note=UI.Label("See Analytics help")
function SessionReadout191()
  return state:getText(),xpLabel:getText(),gold:getText()
end
local function paint()
  local s=j and j.active
  local t=s and totals(s)
  state:setText(s and ((running and "ON " or "Paused ")..elapsed(s.ms)) or "Analytics OFF")
  if state.setColor then state:setColor(running and "#77ff99" or "#ff8585") end
  xpLabel:setText("XP/h "..(t and fmt(rate(t.xp,t.ms)) or "?")..(t and t.xpGap and "*" or ""))
  gold:setText("Est gp/h "..(t and fmt(rate(t.net,t.ms)) or "?")..(t and t.partial and "*" or ""))
end
local function button(name,fn)
  UI.Button(name,function()
    local me=current()
    if not me then paint() return note:setText("Offline") end
    sample(me,true)
    note:setText(fn(me) or "See report")
    paint()
  end)
end
local function edit(title,description,initial,fn)
  local source,session=j,j.active
  UI.MultilineEditorWindow(initial,{title=title,description=description},function(raw)
    local me=current()
    if not me or source~=j or session~=j.active then return note:setText("Session changed") end
    if type(raw)~="string" or #raw>30000 then return note:setText("Check input") end
    note:setText(fn(raw,me) or "Saved")
    paint()
  end)
  return "Editing"
end
local function show(title,body)
  UI.MultilineEditorWindow(body,{title=title,description="Copy to save externally. Edits here are discarded."},function()end)
end
button("Start session",function(me)
  if j.active then return "Resume or finish" end
  j.serial=j.serial+1
  j.active={id=j.serial,label="Hunt "..j.serial,started=os and os.time and os.time() or nil,
    ms=0,xp=0,kills=0,out=0,taken=0,hits=0,species={},targets={},drops={},used={},hasCosts=#sorted(j.costs)>0}
  resume(me)
  return "Recording"
end)
button("Name hunt",function()
  local s=j.active
  if not s then return "Start first" end
  return edit("Hunt name","Location, route or build",s.label,function(raw)
    local label=raw:gsub("^%s+",""):gsub("%s+$","")
    if #label<1 or #label>48 or label:find("%c") then return "Check name" end
    s.label=label
  end)
end)
button("Pause / resume",function(me)
  if not j.active then return "Start first" end
  if running then running=false return "Stats paused" end
  resume(me)
  return "Recording"
end)
button("Live report",function()
  if not j.active then return "Start first" end
  show("Session report",detail(j.active,totals(j.active)))
end)
button("Finish + save",function()
  local s=j.active
  if not s then return "Start first" end
  local t=totals(s)
  t.report=detail(s,t)
  table.insert(j.history,1,t)
  if #j.history>20 then table.remove(j.history) end
  j.active,running,baseline=nil,false,nil
  return "Saved #"..s.id
end)
local function prices(supply,missingOnly)
  if supply and j.active then return "Set before start" end
  local lines={}
  local map=supply and j.costs or j.prices
  if missingOnly then
    if not j.active then return "Start first" end
    for _,k in ipairs(sorted(j.active.drops)) do
      if not value(k) and k~="(other)" and not k:find("|",1,true) then lines[#lines+1]=k.."|?" end
    end
    if #lines==0 then return "No missing prices" end
  else
    for _,k in ipairs(sorted(map)) do lines[#lines+1]=k.."|"..map[k] end
  end
  return edit(supply and "Supply prices" or "Loot prices",
    missingOnly and "Replace ? with gp per unit. Leave ? to skip." or supply and "Item ID|gp per unit. Set before starting. One per line." or "Loot name|gp per unit. Zero ignores an item. One per line.",
    table.concat(lines,"\n"),function(raw)
      local out,i={},0
      if missingOnly then for k,v in pairs(map) do out[k]=v end end
      for line in raw:gmatch("[^\r\n]+") do
        if line:find("%S") and not (missingOnly and clean(line):match("^[^|]+|%s*%?$")) then
          i=i+1
          local k,v=clean(line):match("^([^|]+)|%s*(%d+)$")
          if not k or #v>9 or i>(supply and 48 or 400) then return "Check row "..i end
          k=clean(k)
          if supply then
            if not k:match("^%d+$") or tonumber(k)<1 or tonumber(k)>65535 then return "Check ID "..i end
            k=tostring(tonumber(k))
          end
          if #k==0 or #k>100 or out[k] then return "Check row "..i end
          out[k]=tonumber(v)
        end
      end
      if #sorted(out)>400 then return "Price list full" end
      if supply then j.costs=out else j.prices=out end
      return i.." prices saved"
    end)
end
button("Supply prices",function()return prices(true)end)
button("Loot prices",function()return prices(false)end)
button("Price new drops",function()return prices(false,true)end)
button("Correct totals",function()
  local s=j.active
  if not s then return "Start first" end
  return edit("Override totals","Loot gp|cost gp. Use auto on either side to restore estimates.",
    (s.income or "auto").."|"..(s.expense or "auto"),function(raw)
      local a,b=clean(raw):match("^([^|]+)|([^|]+)$")
      local function valid(n)return n and (n=="auto" or (#n<=12 and n:match("^%d+$"))) end
      if not valid(a) or not valid(b) then return "Check totals" end
      s.income,s.expense=tonumber(a),tonumber(b)
    end)
end)
local function find(id)
  for _,t in ipairs(j.history) do if t.id==tonumber(id) then return t end end
end
button("History",function()
  if #j.history==0 then return "No saved hunts" end
  local lines={"* incomplete coverage | estimated gp/h"}
  for _,t in ipairs(j.history) do
    lines[#lines+1]="#"..t.id.." "..t.label.." "..elapsed(t.ms).." | XP/h "..fmt(rate(t.xp,t.ms))..
      (t.xpGap and "*" or "").." | gp/h "..fmt(rate(t.net,t.ms))..(t.partial and "*" or "")
  end
  show("Last 20 hunts",table.concat(lines,"\n"))
end)
-- Open reports via a separate button so the editor can close first.
local selection,selectedOwner
button("Choose hunts",function()
  if #j.history==0 then return "No saved hunts" end
  return edit("Select reports","Enter one saved ID or two IDs separated by a comma. Then click View saved.",
    tostring(j.history[1].id),function(raw)
      local a,b=clean(raw):match("^(%d+)%s*,%s*(%d+)$")
      if not a then a=clean(raw):match("^(%d+)$") end
      if not find(a) or (b and (not find(b) or tonumber(a)==tonumber(b))) then return "Check IDs" end
      selection,selectedOwner={a,b},j
      return "Click View saved"
    end)
end)
local function compare(a,b)
  local lines={"#"..a.id.." "..a.label.." vs #"..b.id.." "..b.label,
    "First | second | change (second minus first)","Time "..elapsed(a.ms).." | "..elapsed(b.ms)}
  local function metric(label,key,scale)
    local x,y=rate(a[key],a.ms,scale),rate(b[key],b.ms,scale)
    local d=x and y and y-x
    lines[#lines+1]=label.."  "..fmt(x).." | "..fmt(y).." | "..(d and d>0 and "+" or "")..fmt(d)
  end
  metric("XP/h","xp")
  metric("Kills/h","kills")
  metric("DPS","out",1000)
  metric("HP lost/h","taken")
  metric("Loot/h","gross")
  metric("Cost/h","cost")
  metric("Est. profit/h","net")
  if a.partial or b.partial then lines[#lines+1]="Partial financial coverage. Check both reports." end
  if a.xpGap or b.xpGap then lines[#lines+1]="XP coverage incomplete." end
  lines[#lines+1]="Saved prices may differ. Short runs can distort rates."
  show("Hunt comparison",table.concat(lines,"\n"))
end
button("View saved",function()
  if selectedOwner~=j then selection=nil end
  if not selection then
    if not j.history[1] then return "No saved hunts" end
    show("Latest report",j.history[1].report)
    return
  end
  local a,b=find(selection[1]),find(selection[2])
  if not a or (selection[2] and not b) then return "Choose again" end
  if b then compare(a,b) else show("Saved report",a.report) end
end)
button("Compare last two",function()
  if not j.history[2] then return "Save two hunts" end
  compare(j.history[2],j.history[1])
end)
button("Analytics help",function()
  show("Analytics",table.concat({
    "Before starting, set Supply prices by ID and Loot prices by name in gp. Editors replace their lists.",
    "Start session, Name hunt, then Live report. Pause stats before banking or shopping. This never stops combat.",
    "Keep the same bags and quiver open. Visible decreases estimate usage. Unseen items and summoned ammo can skew costs.",
    "Loot lines show drops, including items you leave behind. Unknown prices are excluded. * means partial. ? means unavailable.",
    "Use Price new drops to fill unknown prices. Saved reports keep the prices used at finish.",
    "Correct totals overrides the entire session. Finish + save freezes the result. History keeps 20 per character.",
    "Choose hunts accepts one ID or two like 1,2. Click View saved to copy the result.",
    "Reloaded sessions start paused. Collections counters are independent."
  },"\n"))
end)
macro(1000,function()
  local me=current()
  if me and running then
    sample(me,false)
    if not running then note:setText("Clock gap paused") end
  end
  paint()
end)
current()
paint()
finish()

-- Read-only view for the Field Kit. Keep the active session out of saved totals.
function SessionStats38()
  if not current() then return end
  return j.history,j.active and totals(j.active),running
end
