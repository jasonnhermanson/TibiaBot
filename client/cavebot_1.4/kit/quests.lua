local F=FieldKit
local title,detail="Quest preparation","Packing list"
function F.pack(raw)
  local out,ids={},{}
  if #raw>4000 then return end
  for line in raw:gmatch("[^\r\n]+")do
    local id,n,label=line:match("^(%d+),(%d+),([^,]+)$")
    id=F.int(id,1,65535) n=F.int(n,1,100000)
    if not n or not id or ids[id] or #label>40 then return end
    ids[id]=true out[#out+1]={id=id,n=n,label=label}
  end
  return out
end
local function matches(state)
  if not QuestAreas25 then dofile("/collection/areas25.lua") end
  local list={}
  for i,row in ipairs(QuestAreas25)do
    local name=row[1]
    local tags=table.concat(row," ").." "..QuestPlaces25[i]
    if tags:lower():find(state.questQuery or "",1,true) and (not state.onlyPinned or (state.questPins or {})[name]) then
      list[#list+1]=name
    end
  end
  return list
end
F.register(detail,"Check server IDs and quantities. Visible inventory only. No items are moved.",function(add,lines,state)
  local name=state.prepName
  add("Find guides",function()F.open(title)end)
  if not name then return end
  local q=QuestIndex1912[name]
  local spec=QuestField23[name] or {}
  local pins=state.questPins or {}
  local lists=state.packing or {}
  add(name,nil,name)
  add(pins[name] and "Unpin" or "Pin guide",function()
    pins[name]=not pins[name] or nil state.questPins=pins F.open(detail)
  end)
  add("Read guide",function()OpenCards1914(1,{guide=name})end)
  add("Edit supplies",function()
    F.edit(detail,"Packing list","ID,quantity,label per line. Check IDs in Inventory.",lists[name],function(raw)
      if not F.pack(raw) then return "Invalid row or duplicate item" end
      lists[name]=raw state.packing=lists
    end)
  end)
  if q and q[1]>0 then add("Level "..q[1].."+") end
  add(q and q[5] and "Origins notes" or "Standard reference")
  local s=Inventory17.snapshot()
  local missing=0
  for _,r in ipairs(F.pack(lists[name] or ""))do
    local have=s and s.items[r.id] and s.items[r.id].total or 0
    local left=math.max(0,r.n-have)
    if left>0 then missing=missing+1 end
    add(r.label,nil,"#"..r.id,r.id)
    add(s and (have.." / "..r.n) or "Scan unavailable")
    add(s and (left>0 and "Need "..left or "[x] Packed") or "Check bags")
  end
  if s and lists[name] and lists[name]~="" then add(missing.." IDs short") end
  if q and q[2]~="" then
    add("  REFERENCE NOTES")
    for part in q[2]:gmatch("[^|]+") do lines(part) end
  end
  local at=g_game.getLocalPlayer():getPosition()
  for _,point in ipairs(spec.pins or {}) do
    local p={x=point[2],y=point[3],z=point[4]}
    add(point[1],function()F.map(p)end,"Open TibiaMaps")
    if at then
      local x,y=p.x-at.x,p.y-at.y
      add(math.abs(x)..(x<0 and " W" or " E").."   "..math.abs(y)..(y<0 and " N" or " S").."   Z "..p.z)
    end
  end
end)
table.remove(F.list)
F.register(title,"Search all guides by name or region. Pin a guide to save it here.",function(add,lines,state)
  add("Search guides",function()
    F.edit(title,"Quest search","Title or location. Clear to show all.",state.questQuery,function(s)
      state.questQuery=s:lower() state.onlyPinned=false
    end)
  end)
  add(state.onlyPinned and "Show all" or "Pinned only",function()
    state.onlyPinned=not state.onlyPinned state.questQuery="" F.open(title)
  end)
  local list=matches(state)
  add(#list.." guides")
  for _,value in ipairs(list) do
    local name=value
    add(((state.questPins or {})[name] and "* " or "")..name,function()
      state.prepName=name F.open(detail)
    end)
  end
end)
