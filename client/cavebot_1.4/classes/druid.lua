local F=FieldKit
local function allies(raw)
  local t={}
  for line in raw:gmatch("[^\r\n]+") do
    local name,h=line:match("^%s*([%a][%a '%-]*),(%d+)%s*$")
    local limit=F.int(h,1,99)
    if not name or #name>32 or not limit or t[name:lower()] then return end
    t[name:lower()]=limit
  end
  return t
end
local function healRule(s)
  local words,mp,delay,range=s:match("^([%a ]+),(%d+),(%d+),(%d+)$")
  if words and words:match("^%a") and #words<=40 and F.int(mp,0,10000) and F.int(delay,1000,60000) and F.int(range,1,8) then
    return words,tonumber(mp),tonumber(delay),tonumber(range)
  end
end
local nextHeal=0
local function choose(c,me,mob,specs,preview)
  if c.support then
    local names=allies(c.allies)
    local words,mp,delay,range=healRule(c.heal)
    local p=me:getPosition()
    local best,lowest
    for _,v in ipairs(specs) do
      if v:isPlayer() and v:getId()~=me:getId() then
        local limit=names[v:getName():lower()]
        local q,h=v:getPosition(),v:getHealthPercent()
        if limit and h>0 and h<=limit and (not lowest or h<lowest) and q and p.z==q.z
          and math.max(math.abs(p.x-q.x),math.abs(p.y-q.y))<=range
          and (not v.canShoot or v:canShoot()) then best,lowest=v,h end
      end
    end
    if best then
      if now<nextHeal then return "Ally heal cooldown" end
      if me:getMana()-mp<me:getMaxMana()*Combat15.mpReserve() then return "Ally heal reserve" end
      local name=best:getName()
      if not preview then
        if not TargetBot.saySpell(words..' "'..name..'"',500) then return "Heal waiting" end
        nextHeal=now+delay
      end
      return "Heal "..name
    end
  end
  return F.mageAttack(c,me,mob,specs,c.ice,preview)
end
F.mage("Druid","Exact ally names only. Personal healing and reserves come first.",
 {attack=true,support=false,allies="",heal="exura sio,140,1000,5",
 ice="exori gran frigo|60|8100|3|0|*\nexori frigo|20|2100|3|0|*"},
 function(c,add,field,toggle)
   toggle("support","Ally healing")
   field("allies","Ally thresholds","One exact Name,HP% per line. Example Alice,65",function(s)if allies(s) then return s end end)
   field("heal","Healing spell","Words,mana,cooldown ms,range. The target name is appended.",function(s)if healRule(s) then return s end end)
   field("ice","Druid rotation","words|mana|cooldown ms|range|AoE minimum|monster or *",F.spellList)
   for _,n in ipairs(F.keys(allies(c.allies))) do add(n.."  "..allies(c.allies)[n].."%") end
 end,choose)
