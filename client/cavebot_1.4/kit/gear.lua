local F=FieldKit
local title="Equipment planner"
local slots={"Head","Neck","Backpack","Armor","Right hand","Left hand","Legs","Feet","Ring","Ammo"}
local function capture()
  local me=g_game.getLocalPlayer()
  local first,last=InventorySlotFirst,InventorySlotLast
  if not first or not last or last-first>63 or not (getInventoryItem or me.getInventoryItem) then return end
  local worn={}
  for slot=first,last do
    local item
    if getInventoryItem then item=getInventoryItem(slot) else item=me:getInventoryItem(slot) end
    if item then worn[tostring(slot)]=item:getId() end
  end
  return worn
end
function F.compareGear(plan,worn,snapshot,level)
  local rows,available={}, {}
  local cost,unknown=0,0
  for key,r in pairs(plan) do
    local row={key=key,id=r.id,level=r.level,price=r.price}
    if worn[key]==r.id then row.state="Equipped"
    end
    rows[#rows+1]=row
  end
  table.sort(rows,function(a,b)return tonumber(a.key)<tonumber(b.key)end)
  for _,r in ipairs(rows)do
    if not r.state then
      local it=snapshot and snapshot.items[r.id]
      if available[r.id]==nil then available[r.id]=it and it.bags or 0 end
      if not snapshot or snapshot.bags==0 then r.state="Open bags" unknown=unknown+1
      elseif available[r.id]>0 then
        r.state="In bag" available[r.id]=available[r.id]-1
      else
        r.state="Missing"
        if r.price>0 then cost=cost+r.price else unknown=unknown+1 end
      end
    end
    if level and r.level>level then r.wait=r.level-level end
  end
  return rows,cost,unknown
end
F.register(title,"Three plans per vocation. Estimates use open bags and your prices. No equipment changes.",function(add,lines,state)
  local worn=capture()
  if not worn then add("Gear API unavailable") return end
  local role=Combat15.className()
  state.gear=state.gear or {}
  state.gear[role]=state.gear[role] or {which=1,sets={{},{},{}}}
  local b=state.gear[role]
  local plan=b.sets[b.which]
  local me=g_game.getLocalPlayer()
  local level=me.getLevel and me:getLevel()
  local rows,cost,unknown=F.compareGear(plan,worn,Inventory17.snapshot(),level)
  add(role.." set "..b.which,function()b.which=b.which%3+1 F.open(title)end)
  add("Capture empty slots",function()
    local latest=capture()
    if not latest then return end
    for k,id in pairs(latest)do
      if not plan[k] then plan[k]={id=id,level=0,price=0} end
    end
    F.open(title)
  end,"Fill blank plan entries from worn gear. Existing goals are kept.")
  add("Missing "..cost.." gp",nil,"Excludes unpriced items and unavailable counts.")
  add(unknown.." unknown costs")
  local lookup={}
  for _,r in ipairs(rows)do lookup[r.key]=r end
  for slot=InventorySlotFirst,InventorySlotLast do
    local k=tostring(slot)
    local r=lookup[k]
    local label=slots[slot] or ("Slot "..k)
    local function update()
      F.edit(title,label,"Desired item ID,level,price per piece. Use 0 for unknown level or price. Clear to remove.",
        r and table.concat({r.id,r.level,r.price},",") or "",function(s)
          if s=="" then plan[k]=nil return "Removed" end
          local a,b,c=s:match("^(%d+),(%d+),(%d+)$")
          local id,l,p=F.int(a,1,65535),F.int(b,0,100000),F.int(c,0,1000000000)
          if not id or not l or not p then return "Invalid goal" end
          plan[k]={id=id,level=l,price=p}
        end)
    end
    add(label,update,"Edit "..label)
    add(worn[k] and "Now #"..worn[k] or "Empty",nil,"Current slot",worn[k])
    add(r and (r.state..(r.wait and " +"..r.wait.." lv" or "")) or "Set goal",update,
      r and ("#"..r.id.." / Level "..r.level.." / "..r.price.." gp") or "Set goal",r and r.id)
  end
end)
