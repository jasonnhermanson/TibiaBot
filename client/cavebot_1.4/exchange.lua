-- Rarity inspection and opt-in Forge dust capacity upgrades.
setDefaultTab("Main")
local finish=HuntSection("Rarity / Forge")
local cfg=storage.exchange177 or {threshold=500}
storage.exchange177=cfg
local status=UI.Label("Preview only")
local function show(title,lines)
  if OpenCards1914 and OpenCards1914(10,{title=title,lines=lines}) then return end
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
  local labels,visited,tree={},0,{}
  local function visit(w,depth,parent)
    if depth>12 or visited>=1000 then return false end
    visited=visited+1
    if read(w,"isVisible")~=true then return true end
    local label=text(w,"getText")
    local node={widget=w,parent=parent,label=label,first=#tree+1}
    tree[#tree+1]=node
    if #label>0 and #label<160 then labels[#labels+1]=label end
    for _,child in ipairs(read(w,"getChildren") or {}) do
      if not visit(child,depth+1,node) then return false end
    end
    node.last=#tree
    return true
  end
  if not visit(found,0) then return nil,"Window too large" end
  return labels,nil,tree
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
local function dust(value,source,target,reason)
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
  if target then lines[#lines+1]="Raise limit  "..limit.." to "..target end
  if reason then lines[#lines+1]=reason end
  lines[#lines+1]="Preview only. Auto dust runs separately."
  status:setText(high and "Above threshold" or "Below or equal")
  show("Forge dust preview",lines)
end
-- Identify the smallest panel containing the heading, price and raise label.
-- Each sample owns its own tree. Never infer a control from screen coordinates.
local function inspectForge()
  local labels,why,tree=window("exaltation forge")
  if not labels then return nil,why end
  local ratio,heading
  for _,node in ipairs(tree)do
    local label=node.label:lower()
    if label=="increase dust limit" then
      if heading then return nil,"Multiple upgrades" end
      heading=node
    end
    if label:match("^%d+%s*/%s*%d+$") then
      if ratio then return nil,"Use manual dust" end
      ratio=label
    end
  end
  if not ratio or not heading then return nil,"Use manual dust" end
  local amount,limit=ratio:match("^(%d+)%s*/%s*(%d+)$")
  local f={amount=tonumber(amount),limit=tonumber(limit),ratio=ratio}
  if f.limit<1 or f.limit>100000000 or f.amount>f.limit then return nil,"Invalid dust ratio" end
  local panel=heading
  while panel and panel.parent do
    local lines,actions={},{}
    for i=panel.first,panel.last do
      local node=tree[i]
      local w=node.widget
      local value=node.label:lower()
      if value:find("convert",1,true) or value:find("generate",1,true) or value:find("/",1,true) then
        return f,"Need separate panel"
      end
      if value~="" and node~=heading then lines[#lines+1]=value end
      if type(w.onClick)=="function" then actions[#actions+1]=w end
    end
    local all=table.concat(lines," "):gsub("%s+"," ")
    local cost,old,new=all:match("^(%d+) raise limit from (%d+) to (%d+)$")
    if not cost then old,new,cost=all:match("^raise limit from (%d+) to (%d+) (%d+)$") end
    if cost then
      cost,old,new=tonumber(cost),tonumber(old),tonumber(new)
      if old~=f.limit or new<=old or new>100000000 or cost<1 or cost>old then return f,"Check upgrade values" end
      f.cost,f.target=cost,new
      if #actions>1 then return f,"Multiple controls" end
      if #actions==1 then
        local w=actions[1]
        local id=text(w,"getId"):lower():gsub("[_%-]","")
        local tip=text(w,"getTooltip"):lower()
        local label=text(w,"getText"):lower()
        local named=id=="increasedustlimit" or id=="increasedustlimitbutton" or id=="raisedustlimit" or
          id=="raisedustlimitbutton" or id=="increaselimit" or id=="increaselimitbutton" or
          label=="increase dust limit" or tip=="increase dust limit"
        local button=text(w,"getStyleName"):lower():find("button",1,true) or text(w,"getClassName")=="UIButton"
        if id:find("convert") or id:find("sliver") or id:find("core") or
          (label~="" and label~="increase dust limit" and not label:match("^raise limit from")) or
          (tip~="" and not tip:find("increase dust limit",1,true) and not tip:find("raise limit",1,true)) or
          not (named or button) then return f,"Unverified control" end
        if read(w,"isEnabled")~=true or (w.isExplicitlyEnabled and not read(w,"isExplicitlyEnabled")) then
          return f,"Button disabled"
        end
        f.button=w
        return f,"Upgrade ready"
      end
    end
    panel=panel.parent
  end
  return f,f.cost and "No upgrade button" or "Cost unreadable"
end
local function forge()
  local f,why=inspectForge()
  if not f then return status:setText(why) end
  dust(f.ratio..(f.cost and ","..f.cost or ""),"Visible ratio, verify",f.target,why)
end

-- One confirmed change per threshold crossing. No retries after a dispatched click.
local toggle
local enabled,owner,pending,candidate,latched
local state=UI.Label("Dust auto off")
local function playerName()
  local player=g_game and g_game.getLocalPlayer and g_game.getLocalPlayer()
  local name=player and text(player,"getName")
  if name and name~="" then return name end
end
local function mode(on,reason)
  enabled=on
  owner=on and playerName() or nil
  pending,candidate,latched=nil,nil,nil
  if toggle and toggle.setText then toggle:setText(on and "Auto dust ON" or "Auto dust OFF") end
  if toggle and toggle.setColor then toggle:setColor(on and "#85ed95" or "#ff8888") end
  state:setText(reason)
end
toggle=UI.Button("Auto dust OFF",function()
  if enabled then return mode(false,"Dust auto off") end
  if not playerName() then return state:setText("Character unavailable") end
  mode(true,"Waiting for Forge")
end)
local function tick()
  if owner~=playerName() then return mode(false,"Character changed") end
  local f,why=inspectForge()
  if pending then
    if f and f.limit==pending.target then
      pending=nil latched=f.amount>cfg.threshold
      return state:setText("Limit now "..f.limit)
    end
    pending.wait=pending.wait-1
    if pending.wait<=0 then return mode(false,"Check forge result") end
    return state:setText("Verify limit change")
  end
  if not f then candidate=nil return state:setText(why=="Open exaltation forge" and "Open Forge" or why) end
  if f.amount<=cfg.threshold then
    candidate=nil latched=false
    return state:setText(f.amount.." / need >"..cfg.threshold)
  end
  if latched then return state:setText("Raised / wait for low") end
  if not f.cost or not f.button or f.cost>f.amount then
    candidate=nil return state:setText(f.cost and f.cost>f.amount and "Need "..f.cost.." dust" or why)
  end
  local key=table.concat({f.amount,f.limit,f.target,f.cost,cfg.threshold},":")
  if candidate~=key then
    candidate=key
    return state:setText("Check cost "..f.cost)
  end
  candidate=nil
  pending={target=f.target,wait=10}
  state:setText("Requesting "..f.target)
  f.button:onClick()
end
macro(1000,function()
  if enabled and not pcall(tick) then mode(false,"Check Forge API") end
end)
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
  mode(false,"Dust auto off")
  UI.MultilineEditorWindow(tostring(cfg.threshold),{title="Dust threshold",description="Auto dust spends above this balance. Editing switches auto off."},function(value)
    local n=tonumber(value:match("^%s*(%d+)%s*$"))
    if not n or n>100000000 then return status:setText("Invalid threshold") end
    mode(false,"Dust auto off")
    cfg.threshold=n
    status:setText("Flag above "..n)
  end)
end)
finish()
