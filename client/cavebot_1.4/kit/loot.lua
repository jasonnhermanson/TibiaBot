local F=FieldKit
local title="Loot values"
local function read(text)
  local out={}
  if #text>8192 then return end
  for line in text:gmatch("[^\r\n]+") do
    local id,price,weight,rule,name=line:match("^%s*(%d+),(%d+),([%d%.]+),(%a+),([^,]+)$")
    id,price,weight=tonumber(id),tonumber(price),tonumber(weight)
    if not id or id<1 or id>65535 or out[id] or price>1e9 or not weight or weight<=0 or weight>1e5 or
      not ({keep=true,sell=true,stash=true,skip=true})[rule] or #name>48 then return end
    out[id]={price=price,weight=weight,rule=rule,name=name:lower()}
  end
  return out
end
F.parseLoot=read
local active,last,cache,who,prices
local function catalog()
  local d=F.data()
  if last~=d.loot or who~=d then
    active=nil last=d.loot who=d cache=read(last or "") or {}
    prices={}
    for _,r in pairs(cache) do
      if prices[r.name]~=nil and prices[r.name]~=r.price then prices[r.name]=false
      else prices[r.name]=r.price end
    end
  end
  return cache,d
end
function F.price(name)
  catalog()
  local p=prices[name]
  if p==nil and name:sub(-1)=="s" then p=prices[name:sub(1,-2)] end
  return p or nil
end
function F.allowLoot(it,rank)
  if not F.owner() then return true end
  local list,d=catalog()
  local id=it:getId()
  local rule=list[id]
  if rank>=2 then
    if not it.kitSeen then
      it.kitSeen=true
      d.rares=d.rares or {}
      local line="Rare+ #"..id.." "..(rule and rule.name or "")
      table.insert(d.rares,1,line)
      d.rares[21]=nil
      F.note(line)
    end
    return true
  end
  if not rule or active~=d or rule.rule=="keep" then return true end
  if not it:isStackable() and rank<0 then return true end
  return rule.rule~="skip" and rule.price/rule.weight>=(d.floor or 0)
end
function F.keep(id)
  if not F.owner() then return false end
  local r=catalog()[id]
  return r and r.rule=="keep"
end
F.register(title,"Prices are local estimates. Keep protects IDs. Sell and stash are suggestions.",function(add,lines,d)
  local list=catalog()
  add("Price book",function()
    F.edit(title,"Loot rules","ID,gp,oz,keep/sell/stash/skip,name  e.g. 3031,1,0.1,keep,gold coin",d.loot,function(s)
      if not read(s) then return "Invalid row or duplicate ID. Original kept." end
      d.loot=s active=nil
    end)
  end)
  add("Min gp/oz "..(d.floor or 0),function()
    F.edit(title,"Minimum value","Whole gp per ounce",d.floor or 0,function(s)
      local n=F.int(s,0,1000000) if not n then return "Invalid minimum" end
      d.floor=n active=nil
    end)
  end)
  add(active==d and "Filter ON" or "Filter OFF",function()
    if active==d then active=nil else active=d end F.open(title)
  end)
  local snapshot=Inventory17 and Inventory17.snapshot()
  local total=0
  for _,id in ipairs(F.keys(list)) do
    local r=list[id]
    local n=snapshot and snapshot.items[id] and snapshot.items[id].bags or 0
    total=total+n*r.price
    add(r.name,nil,"#"..id.." / "..r.price.." gp each",id)
    add(r.rule.." / "..math.floor(r.price/r.weight).." gp/oz")
    add(n.." x "..r.price.." gp")
  end
  add(snapshot and ("Priced bags "..total.." gp") or "Waiting for scan")
  add("  RARE SIGHTINGS")
  for _,s in ipairs(d.rares or {}) do add(s) end
end)
