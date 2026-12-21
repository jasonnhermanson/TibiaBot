local F=FieldKit
local function parse(raw)
  local t={}
  if #raw>4096 then return end
  for row in raw:lower():gmatch("[^\r\n]+") do
    local name,element=row:match("^%s*([^,]-)%s*,%s*(%a+)%s*$")
    if not name or name=="" or t[name] or not ({fire=true,energy=true,hold=true})[element] then return end
    t[name]=element
  end
  return t
end
local function choose(c,me,mob,specs,preview)
  if not mob or not mob:isMonster() then return "No target" end
  local key=parse(c.targets)[mob:getName():lower()] or c.default
  if key=="hold" then return "Target excluded" end
  local raw=c[key]
  if c.finish and mob:getHealthPercent()<=c.cutoff then
    -- Only a low-cost single target rule. Never fall back to an area attack here.
    local list=Combat15.parse(raw)
    local choices={}
    for _,r in ipairs(list) do
      if r.count==0 and (r.name=="*" or r.name==mob:getName():lower()) then
        choices[#choices+1]=r
      end
    end
    table.sort(choices,function(a,b)return a.mp<b.mp end)
    if #choices==0 then return "No single strike" end
    local r=choices[1]
    raw=table.concat({r.word,r.mp,r.cd,r.range,0,r.name},"|")
  end
  return F.mageAttack(c,me,mob,specs,raw,preview)
end
F.mage("Sorcerer","Choose elements by monster. Hold excludes a target. Verify spell words before arming.",
 {attack=true,default="energy",targets="",finish=true,cutoff=20,
 energy="exori gran vis|60|8100|3|0|*\nexori vis|20|2100|3|0|*",
 fire="exori gran flam|60|8100|3|0|*\nexori flam|20|2100|3|0|*"},
 function(c,add,field,toggle)
   add("Default "..c.default,function()
     if F.mode()=="Sorcerer" then F.disarm() end
     c.default=c.default=="energy" and "fire" or c.default=="fire" and "hold" or "energy"
     F.open("Sorcerer")
   end)
   field("targets","Monster elements","One monster,energy or monster,fire or monster,hold per line",function(s)if parse(s) then return s end end)
   for _,k in ipairs({"energy","fire"}) do
     field(k,k.." rotation","words|mana|cooldown ms|range|AoE minimum|monster or *",F.spellList)
   end
   toggle("finish","Cheap finisher")
   field("cutoff","Finish at "..c.cutoff.."%","Target HP from 1 to 99",function(s)return F.int(s,1,99)end)
   for _,n in ipairs(F.keys(parse(c.targets)))do add(n.." / "..parse(c.targets)[n]) end
 end,choose)
