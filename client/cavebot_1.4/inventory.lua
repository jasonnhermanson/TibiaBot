-- Visible inventory only. No item references survive a scan.
setDefaultTab("Main")
local finish=HuntSection and HuntSection("Inventory") or function()end
local I={}
Inventory17=I
local cfg=storage.inventory17 or {}
storage.inventory17=cfg
local latest
local previous,revision={},0

local function source(c,worn)
  local name=c:getName():lower()
  if c.lootContainer then return end
  for _,word in ipairs({"depot","locker","inbox","stash","store ","corpse","dead ","slain ","reward chest"}) do
    if name:find(word,1,true) then return end
  end
  if name:find("quiver",1,true) then return "quiver" end
  if name:find("backpack",1,true) or name:find("bag",1,true) then return "bags" end
  local it=c.getContainerItem and c:getContainerItem()
  if it and worn[it:getId()] then return "bags" end
end

local function add(s,it,kind)
  local id=it:getId()
  local row=s.items[id]
  if not row then
    row={tradeStack=true,id=id,bags=0,quiver=0,equipped=0,total=0}
    if it.getName then
      local ok,name=pcall(function()return it:getName()end)
      if ok and type(name)=="string" then row.name=name:gsub("%c"," "):sub(1,48) end
    end
    s.items[id]=row
    s.types=s.types+1
  end
  -- Charges and fluid types on a single non-stackable are not quantities.
  local n=1
  if not it.isStackable or not it:isStackable() or (it.isContainer and it:isContainer()) then row.tradeStack=false end
  if not it.isStackable or it:isStackable() then n=math.max(1,it:getCount()) end
  row[kind]=row[kind]+n
  row.total=row.total+n
end

local function scan(visit)
  local me=g_game.getLocalPlayer()
  if not me then return nil,"Offline" end
  local s={items={},types=0,bags=0,quiver=0,skipped=0,containers={},time=now}
  if me.getFreeCapacity then
    local ok,value=pcall(function()return me:getFreeCapacity()end)
    if ok and type(value)=="number" and value>=0 then s.freeCap=value end
  end
  local worn={}
  local first,last=InventorySlotFirst,InventorySlotLast
  if type(first)=="number" and type(last)=="number" and last>=first and last-first<64
    and (getInventoryItem or me.getInventoryItem) then
    for slot=first,last do
      local it
      if getInventoryItem then it=getInventoryItem(slot) else it=me:getInventoryItem(slot) end
      if it then
        add(s,it,"equipped")
        if it.isContainer and it:isContainer() then worn[it:getId()]=true end
      end
    end
    s.equipment=true
  end
  local seen,windows={},{}
  local changed=false
  for _,c in pairs(g_game.getContainers()) do
    if not seen[c] then
      seen[c]=true
      local kind=source(c,worn)
      if kind then
        local page=c.getFirstIndex and c:getFirstIndex() or 0
        windows[c]=kind.."/"..page
        if previous[c]~=windows[c] then changed=true end
        s[kind]=s[kind]+1
        local used=0
        for _,it in ipairs(c:getItems()) do
          add(s,it,kind)
          if visit and kind=="bags" then visit(c,it,used) end
          used=used+1
        end
        local capacity=c.getCapacity and c:getCapacity()
        local desc=c:getName().."  "..used.."/"..(tonumber(capacity) or "?")
        s.containers[#s.containers+1]=desc
      else s.skipped=s.skipped+1 end
    end
  end
  for c in pairs(previous) do if not windows[c] then changed=true end end
  if changed then revision=revision+1 end
  previous=windows
  s.revision=revision
  return s
end

function I.inspect(visit) return scan(visit) end
function I.snapshot() return latest end
function I.count(id,kind)
  if not latest then return nil end
  if kind=="equipped" and not latest.equipment then return nil end
  if kind and kind~="bags" and kind~="quiver" and kind~="equipped" and kind~="total" then return nil end
  local row=latest.items[tonumber(id)]
  if not row then return 0 end
  return row[kind or "total"]
end

local function parse(text)
  if type(text)~="string" or #text>2048 then return end
  local list,seen={},{}
  for line in text:gmatch("[^\r\n]+") do
    if line:find("%S") then
      local raw,label=line:match("^%s*(%d+)%s*(.-)%s*$")
      local id=tonumber(raw)
      if not id or id<1 or id>65535 or seen[id] or #list>=24 or #label>16
        or (label~="" and not line:match("^%s*%d+%s+")) then return end
      seen[id]=true
      list[#list+1]={id=id,label=label~="" and label or raw}
    end
  end
  return list
end
local page=1
local cap=UI.Label("Free cap ?")
local scope=UI.Label("Visible only")
local info=UI.Label("")
local rows={}
for i=1,4 do rows[i]=UI.Label("") end
local function watches()
  if cfg.watch~=nil then return parse(cfg.watch) or {} end
  local list={}
  for i,label in ipairs({"Diamond","Spectral"}) do
    local set=(storage.rpSets or {})[tostring(i)]
    if set and tonumber(set.ammo) then list[#list+1]={id=tonumber(set.ammo),label=label} end
  end
  return list
end
local function refresh()
  local ok,s,err=pcall(scan)
  if not ok then s=nil err="Scan failed" end
  latest=s
  local watch=watches()
  local pages=math.max(1,math.ceil(#watch/4))
  if page>pages then page=1 end
  cap:setText("Free cap "..(s and s.freeCap and math.floor(s.freeCap*10)/10 or "?"))
  if s then
    scope:setText(s.bags.." bags / "..s.quiver.." quivers")
    info:setText(s.types.." IDs"..(s.equipment and "" or " (no gear)").." "..page.."/"..pages)
  else
    scope:setText(err)
    info:setText("No live counts")
  end
  for i,w in ipairs(rows) do
    local entry=watch[(page-1)*4+i]
    local text=""
    if entry then text=entry.label.."  "..(I.count(entry.id) or "?")
    elseif i==1 then text="Edit watch list" end
    w:setText(text)
  end
end
UI.Button("Next counts",function()page=page+1 refresh()end)
UI.Button("Scan now",refresh)
local message=UI.Label("Open bags only")
UI.Button("Edit watch list",function()
  local lines={}
  for _,w in ipairs(watches()) do lines[#lines+1]=w.id.." "..w.label end
  UI.MultilineEditorWindow(table.concat(lines,"\n"),{title="Watched items",
    description="One ID per line, optional short label. Up to 24. Clear for learned ammo."},function(text)
    local list=parse(text)
    if not list then return message:setText("Check IDs / labels") end
    cfg.watch=nil
    if #list>0 then cfg.watch=text end
    page=1
    refresh()
    message:setText("Watch list saved")
  end)
end)
UI.Button("All visible items",function()
  refresh()
  local s=latest
  if not s then return end
  local lines={"Free cap  "..(s.freeCap or "?"),"Visible contents only. Closed bags and hidden pages excluded.",
    "Skipped windows  "..s.skipped}
  if not s.equipment then lines[#lines+1]="Equipment unavailable" end
  table.sort(s.containers)
  for _,desc in ipairs(s.containers) do lines[#lines+1]=desc end
  lines[#lines+1]="ID   Total   Bags   Quiver   Gear   Name"
  local ids={}
  for id in pairs(s.items) do ids[#ids+1]=id end
  table.sort(ids)
  for _,id in ipairs(ids) do
    local r=s.items[id]
    lines[#lines+1]=table.concat({id,r.total,r.bags,r.quiver,s.equipment and r.equipped or "?",r.name or ""},"   ")
  end
  UI.MultilineEditorWindow(table.concat(lines,"\n"),{title="Inventory snapshot",
    description="Copy this report if needed. Edits are discarded."},function()end)
end)
I.refresh=refresh
I.watches=watches
macro(1000,function()
  refresh()
  if Supply17 then Supply17.update(latest) end
end)
finish()
