-- Read-only Origins inspection. No exchange or forge action is dispatched.
setDefaultTab("Main")
local finish=HuntSection("Rarity / Forge")
local cfg=storage.exchange177 or {threshold=500}
storage.exchange177=cfg
local status=UI.Label("Preview only")
local function show(title,lines)
  UI.MultilineEditorWindow(table.concat(lines,"\n"),{title=title,description="Read-only report. Edits are discarded."},function()end)
end
local function read(obj,key)
  local ok,value=pcall(function()return obj[key](obj)end)
  if ok then return value end
end
local function text(obj,key)
  local value=read(obj,key)
  return type(value)=="string" and value:match("^%s*(.-)%s*$") or ""
end
local tiers={uncommon=true,rare=true,epic=true,legendary=true,mythic=true}
local function classify(it)
  local name=text(it,"getName")
  local tip=text(it,"getTooltip")
  local found,conflict
  local function record(t)
    if not tiers[t] then return end
    if found and found~=t then conflict=true end
    found=t
  end
  for _,value in ipairs({name,tip}) do
    local first=true
    for line in value:lower():gmatch("[^\r\n]+") do
      if first then
        record(line:match("^%[([a-z]+)%]"))
        record(line:match("^([a-z]+)%s+"))
        first=false
      end
      record(line:match("^%s*rarity%s*:%s*([a-z]+)%s*$"))
    end
  end
  if name=="" then name=tip:match("^[^\r\n]+") or "" end
  if conflict then found=nil end
  return found,name:gsub("%c"," "):sub(1,60)
end
local function inspect()
  local rows={}
  local s=Inventory17.inspect(function(c,it,slot)
    if read(it,"isStackable")==false and read(it,"isContainer")==false then
      local tier,name=classify(it)
      rows[#rows+1]={id=it:getId(),tier=tier,name=name,bag=c:getName(),slot=slot}
    end
  end)
  if not s or s.bags==0 then return status:setText("Open carried bags") end
  local groups={review={},keep={},unknown={}}
  for _,r in ipairs(rows) do
    local reason
    local counts=s.items[r.id]
    if not s.equipment then reason="gear unreadable"
    elseif counts.equipped>0 or counts.quiver>0 then reason="equipped or quiver ID"
    elseif not Bags172 or Bags172.protected(r.id) then reason="protected"
    elseif Supply17 and Supply17.tracked(r.id) then reason="supply"
    elseif r.tier=="legendary" or r.tier=="mythic" then reason="high tier" end
    local list=reason and groups.keep or (r.tier and groups.review or groups.unknown)
    local desc=r.id.."  "..(r.tier or "?").."  "..r.name.."  ("..r.bag.." #"..r.slot..")"
    list[#list+1]=desc..(reason and "  "..reason or "")
  end
  local lines={"Visible non-stackable items in "..s.bags.." open bags. Check eligibility in the exchange.",
    "The review list is not permission to sacrifice. No items were moved."}
  for _,part in ipairs({{"Review",groups.review},{"Keep",groups.keep},{"Unknown rarity",groups.unknown}}) do
    local list=part[2]
    table.sort(list)
    lines[#lines+1]=""
    lines[#lines+1]=part[1].." ("..#list..")"
    for _,entry in ipairs(list) do lines[#lines+1]=entry end
  end
  status:setText(#groups.review.." review / "..#groups.keep.." keep")
  show("Rarity preview",lines)
end

-- Look only inside a uniquely titled visible game window. Never retain UI handles.
local function window(title)
  if not g_ui or not g_ui.getRootWidget then return nil,"Window API unavailable" end
  local root=g_ui.getRootWidget()
  local found
  for _,w in ipairs(root:getChildren()) do
    if read(w,"isVisible")==true and text(w,"getText"):lower()==title then
      if found then return nil,"Multiple windows" end
      found=w
    end
  end
  if not found then return nil,"Open "..title end
  local labels,visited={},0
  local function visit(w,depth)
    if depth>12 or visited>=1000 then return false end
    visited=visited+1
    if read(w,"isVisible")~=true then return true end
    local label=text(w,"getText")
    if #label>0 and #label<160 then labels[#labels+1]=label end
    for _,child in ipairs(read(w,"getChildren") or {}) do
      if not visit(child,depth+1) then return false end
    end
    return true
  end
  if not visit(found,0) then return nil,"Window too large" end
  return labels
end
local function exchange()
  local labels,why=window("rarity exchange")
  if not labels then return status:setText(why) end
  local lines={}
  for _,s in ipairs(labels) do
    local lower=s:lower()
    if lower:find("classification",1,true) or lower:find("dust",1,true) or
       lower:find("batch",1,true) or lower:find("rarity ",1,true) or lower:match("^%d+%s*/%s*%d+$") then
      lines[#lines+1]=s
    end
  end
  if #lines<2 then return status:setText("Labels unavailable") end
  status:setText("Window snapshot")
  show("Exchange labels",lines)
end
local function dust(value,source)
  local current,limit,cost=value:match("^%s*(%d+)%s*/%s*(%d+)%s*,%s*(%d+)%s*$")
  if not current then current,limit=value:match("^%s*(%d+)%s*/%s*(%d+)%s*$") end
  current,limit,cost=tonumber(current),tonumber(limit),tonumber(cost)
  if not current or current>limit or limit<1 or limit>100000000 or (cost and (cost==0 or cost>100000000)) then
    return status:setText("Check dust values")
  end
  local high=current>cfg.threshold
  local lines={source.."  "..current.."/"..limit,"Remaining space  "..(limit-current),
    "Threshold  > "..cfg.threshold,high and "Above threshold" or "At or below threshold"}
  if cost then
    lines[#lines+1]="Limit upgrade cost  "..cost
    lines[#lines+1]=current>=cost and ("After upgrade  "..(current-cost)) or ("Short by  "..(cost-current))
  else lines[#lines+1]="Cost unknown. Check Increase Dust Limit in the forge." end
  lines[#lines+1]="No dust spent."
  status:setText(high and "Above threshold" or "Below or equal")
  show("Forge dust preview",lines)
end
local function forge()
  local labels,why=window("exaltation forge")
  if not labels then return status:setText(why) end
  local balance,conversion
  for _,s in ipairs(labels) do
    if s:lower():find("increase dust limit",1,true) then conversion=true end
    if s:match("^%d+%s*/%s*%d+$") then
      if balance then return status:setText("Use manual dust") end
      balance=s
    end
  end
  if not conversion or not balance then return status:setText("Use manual dust") end
  dust(balance,"Visible ratio, verify")
end
local function action(title,fn)
  UI.Button(title,function()
    if not pcall(fn) then status:setText("Read unavailable") end
  end)
end
action("Rarity preview",inspect)
action("Upgrade keep IDs",function()Bags172.editProtected()end)
action("Exchange labels",exchange)
action("Read forge dust",forge)
action("Enter dust",function()
  UI.MultilineEditorWindow("",{title="Manual dust preview",description="Current/limit and optional cost. Example 218/735,330"},function(value)
    dust(value,"Manual reading")
  end)
end)
action("Dust threshold",function()
  UI.MultilineEditorWindow(tostring(cfg.threshold),{title="Dust threshold",description="Flag only readings strictly above this number."},function(value)
    local n=tonumber(value:match("^%s*(%d+)%s*$"))
    if not n or n>100000000 then return status:setText("Invalid threshold") end
    cfg.threshold=n
    status:setText("Flag above "..n)
  end)
end)
finish()
