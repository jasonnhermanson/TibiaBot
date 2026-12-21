local F=FieldKit
-- Vocation-specific configuration, one shared scheduler.
function F.mage(role,help,defaults,options,decide)
  local function settings()
    local d=F.data()
    if not d[role] then
      d[role]={}
      for k,v in pairs(defaults) do d[role][k]=v end
    end
    return d[role]
  end
  local function turn(me,mob,specs)
    if Combat15.className()~=role then F.disarm() return end
    return decide(settings(),me,mob,specs)
  end
  F.register(role,help,function(add)
    if Combat15.className()~=role then add("Select "..role.." in Main") return end
    local c=settings()
    local function change()
      if F.mode()==role then F.disarm() end
    end
    local function field(key,name,description,parse)
      add(name,function()
        change()
        F.edit(role,name,description,c[key],function(s)
          local v=parse(s)
          if v==nil then return "Invalid settings. Previous values kept." end
          change() c[key]=v
        end)
      end,description)
    end
    local function toggle(key,label)
      add(label..(c[key] and " ON" or " OFF"),function()
        change() c[key]=not c[key] F.open(role)
      end)
    end
    add(role..(F.mode()==role and " ON" or " OFF"),function()F.open(role,F.toggle(role,turn))end)
    add(F.status)
    add("Attack limits",function()change() Combat15.editLimits()end)
    toggle("attack","Offense")
    options(c,add,field,toggle)
    add("Preview target",function()
      local mob=g_game.getAttackingCreature()
      F.open(role,decide(c,g_game.getLocalPlayer(),mob,getSpectators(),true))
    end)
  end)
end
function F.spellList(s)
  local list=Combat15.parse(s)
  if list and #list>0 then return s end
end
function F.mageAttack(c,me,mob,specs,raw,preview)
  if not c.attack then return "Offense disabled" end
  if not mob or not mob:isMonster() or mob:getHealthPercent()<=0 then return "No target" end
  local list=Combat15.parse(raw)
  local r=list and Combat15.pick(list,mob,me,specs)
  if not r then return "Waiting for mana, range or cooldown" end
  if not preview then Combat15.castRule(r) end
  return r.word
end
