-- Knight settings belong to this bot folder. The master switch resets on reload.
setDefaultTab("Main")
local finish=HuntSection("Knight")
local K={}
Knight=K
local cfg=storage.knight166 or {chase=false,taunt="exeta res|40|6000|3",guard=""}
storage.knight166=cfg
local enabled=false
local state=UI.Label("Knight OFF")
local movement=UI.Label("")
local support=UI.Label("")
local count=UI.Label("Adjacent 0")
local report=UI.Label("Select Knight")
local function refresh()
  state:setText(enabled and "Knight ON" or "Knight OFF")
  movement:setText(cfg.chase and "Chase up to 4" or "Adjacent only")
  support:setText("Taunt "..(cfg.tauntOn and "on" or "off").." / Def "..(cfg.guardOn and "on" or "off"))
end
function K.active()
  return enabled and Combat15 and Combat15.className()=="Knight"
end
function K.range()
  return cfg.chase and not HuntPaused and hppercent()>=Combat15.hpFloor() and 4 or 1
end
function K.walk(mob)
  if K.range()==1 or player:isWalking() then return end
  local p,q=player:getPosition(),mob:getPosition()
  if not p or not q or p.z~=q.z then return end
  local d=math.max(math.abs(p.x-q.x),math.abs(p.y-q.y))
  if d>1 and d<=4 then TargetBot.walkTo(q,4,{precision=1,ignoreNonPathable=false}) end
end
local rules,taunt,guard
local function parseSupport(text,defense)
  local prefix,n=text:match("^%s*(.-)|(%d+)%s*$")
  n=tonumber(n)
  if not n or n<1 or n>(defense and 100 or 8) then return end
  local list=Combat15.parse(prefix.."|1|0|*")
  if not list or #list~=1 or prefix:find("[\r\n]") then return end
  local rule=list[1]
  rule.trigger=n
  return rule
end
local function loadRules()
  rules=Combat15.parse(cfg.rotation or Combat15.knightStarter()) or {}
  taunt=parseSupport(cfg.taunt,false)
  guard=parseSupport(cfg.guard,true)
end
UI.Button("Knight on/off",function()
  if not enabled and Combat15.className()~="Knight" then return report:setText("Select Knight") end
  enabled=not enabled
  if enabled then loadRules() end
  refresh()
  report:setText(enabled and "Waiting for target" or "Profile restored")
end)
UI.Button("Knight chase",function() cfg.chase=not cfg.chase refresh() end)
UI.Button("Knight rotation",function()
  UI.MultilineEditorWindow(cfg.rotation or Combat15.knightStarter(),{
    title="Knight attacks in priority order",
    description="words|mana|cooldown ms|range|AoE minimum|monster or *. Empty for weapon only."},function(text)
    local list,err=Combat15.parse(text)
    if not list then return report:setText(err) end
    cfg.rotation,rules=text,list
    report:setText(#list.." attacks saved")
  end)
end)
local function editor(key,title,defense)
  UI.Button("Edit "..title,function()
    UI.MultilineEditorWindow(cfg[key],{title=title,
      description="words|mana|cooldown ms|"..(defense and "HP percent or lower" or "minimum adjacent monsters")},function(text)
      if text~="" and not parseSupport(text,defense) then return report:setText("Check "..title) end
      cfg[key],cfg[key.."On"]=text,false
      loadRules()
      refresh()
      report:setText("Saved, toggle on")
    end)
  end)
  UI.Button("Toggle "..title,function()
    if not parseSupport(cfg[key],defense) then return report:setText("Edit "..title) end
    cfg[key.."On"]=not cfg[key.."On"]
    loadRules()
    refresh()
  end)
end
editor("taunt","Taunt",false)
editor("guard","Defense",true)
refresh()

local function adjacent(me,specs)
  local p=me:getPosition()
  local seen,n,unsafe={},0,false
  for _,c in ipairs(specs) do
    local q=c:getPosition()
    if q and q.z==p.z then
      if c:isPlayer() and c:getId()~=me:getId() then unsafe=true end
      if c:isMonster() and c:getHealthPercent()>0 and not seen[c:getId()]
        and math.max(math.abs(p.x-q.x),math.abs(p.y-q.y))<=1 then
        seen[c:getId()]=true
        n=n+1
      end
    end
  end
  return n,unsafe,seen
end
macro(200,function()
  if not K.active() then
    if enabled then enabled=false refresh() end
    return
  end
  local me=g_game.getLocalPlayer()
  if not me or HuntPaused or not TargetBot.isOn() or (isInPz and isInPz()) then return report:setText("Paused") end
  local specs=getSpectators()
  local n,unsafe,seen=adjacent(me,specs)
  count:setText("Adjacent "..n..(unsafe and " / player" or ""))
  if Combat15.isCustom() then return report:setText("Custom controls") end
  local hold=Combat15.reason()
  if hold then return report:setText(hold) end
  local mob=g_game.getAttackingCreature()
  if not mob or not mob:isMonster() or mob:getHealthPercent()<=0 or not seen[mob:getId()] then
    return report:setText("No melee target")
  end
  local hp=hppercent()
  local choices={}
  if cfg.guardOn and guard and hp<=guard.trigger then choices[1]=guard end
  if cfg.tauntOn and taunt and not unsafe and n>=taunt.trigger and hp>=Combat15.hpFloor() then
    choices[#choices+1]=taunt
  end
  local rule=Combat15.pick(choices,mob,me,specs)
  if not rule and hp>=Combat15.hpFloor() then rule=Combat15.pick(rules,mob,me,specs) end
  if not rule then return report:setText(hp<Combat15.hpFloor() and "Low HP" or "Weapon only") end
  report:setText(rule.word)
  Combat15.castRule(rule)
end)
finish()
