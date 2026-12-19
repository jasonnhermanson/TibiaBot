-- Knight settings belong to this bot folder. The master switch resets on reload.
setDefaultTab("Main")
local finish=HuntSection("Knight")
local K={}
Knight=K
local cfg=storage.knight166 or {chase=false,taunt="exeta res|40|6000|3",guard=""}
storage.knight166=cfg
local enabled=false
local modes={"Auto","Single","Area","Weapon"}
if not modes[cfg.mode] then cfg.mode=1 end
if not cfg.distance or cfg.distance<2 or cfg.distance>6 then cfg.distance=4 end
local widgets={}
local report=UI.Label("Knight off")
local count=UI.Label("Adjacent 0")
local feedback=UI.Label("Knight guide below")
local heals,healReady,nextHeal={},{},0
local lastCast=""
local function button(key,title,tip,callback)
  local w=UI.Button(title,callback)
  widgets[key]=w
  if w and w.setTooltip then w:setTooltip(tip) end
end
local function paint(key,text,on)
  local w=widgets[key]
  if not w then return end
  if on~=nil then
    text=text..(on and " ON" or " OFF")
    if w.setColor then w:setColor(on and "#77ff99" or "#ff8585") end
    if w.setBackgroundColor then w:setBackgroundColor(on and "#165a28" or "#681c1c") end
  end
  if w.setText then w:setText(text) end
end
local function refresh()
  paint("master","Knight",enabled)
  paint("chase","Chase",cfg.chase==true)
  paint("distance","Range "..cfg.distance.." tiles")
  paint("mode","Mode "..modes[cfg.mode])
  paint("heal","Knight heals",cfg.healOn==true)
  paint("taunt","Taunt",cfg.tauntOn==true)
  paint("guard","Defense",cfg.guardOn==true)
  if Combat15 and Combat15.className()=="Knight" then
    paint("spike","Spike guard",Combat15.guardOn())
    paint("limits","HP "..Combat15.hpFloor().."% MP "..math.floor(Combat15.mpReserve()*100+0.5).."%")
  else
    paint("spike","Select Knight")
    paint("limits","Select Knight")
  end
end
function K.sync()
  if Combat15.className()~="Knight" then
    enabled=false
    report:setText("Select Knight")
    count:setText("Adjacent 0")
  elseif not enabled then
    report:setText(Combat15.isCustom() and "Advanced active" or "Knight off")
  end
  refresh()
end
function K.spellStatus()return report:getText() end
function K.active()
  return enabled and Combat15 and Combat15.className()=="Knight"
end
function K.range()
  return cfg.chase and not HuntPaused and hppercent()>=Combat15.hpFloor() and cfg.distance or 1
end
function K.walk(mob)
  if K.range()==1 or player:isWalking() then return end
  local p,q=player:getPosition(),mob:getPosition()
  if not p or not q or p.z~=q.z then return end
  local d=math.max(math.abs(p.x-q.x),math.abs(p.y-q.y))
  if d>1 and d<=cfg.distance then TargetBot.walkTo(q,cfg.distance,{precision=1,ignoreNonPathable=false}) end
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
local function parseHeals(text)
  if #text>2048 then return end
  local list={}
  for line in text:gmatch("[^\r\n]+") do
    if line:find("%S") then
      local rule=parseSupport(line,true)
      if not rule or #list>=12 then return end
      list[#list+1]=rule
    end
  end
  return list
end
function K.healing()
  return K.active() and cfg.healOn and #heals>0
end
local function tryHeal(me)
  if not K.healing() or now<nextHeal or hppercent()<=0 then return false end
  for _,r in ipairs(heals) do
    if hppercent()<=r.trigger and me:getMana()>=r.mp and now>=(healReady[r.word] or 0) then
      if TargetBot.saySpell(r.word) then
        nextHeal=now+1000
        healReady[r.word]=now+r.cd
        lastCast=r.word
        report:setText("Heal "..r.word)
      else
        report:setText("Heal waiting")
      end
      return true
    end
  end
  return false
end
button("master","Knight on/off","Use the Knight controls for this session. Switching on ends advanced rotations.",function()
  if not enabled then
    if Combat15.className()~="Knight" then return feedback:setText("Select Knight") end
    if not Combat15.stopOverrides() then return feedback:setText("Stop custom first") end
    loadRules()
    heals=parseHeals(cfg.heals or "") or {}
    if #heals==0 then cfg.healOn=false end
  end
  enabled=not enabled
  refresh()
  report:setText(enabled and "Waiting for target" or "Profile restored")
  feedback:setText(K.healing() and "Knight healing" or "HP tab healing")
end)
button("guide","Knight guide","Read the controls and priority order.",function()
  UI.MultilineEditorWindow([[Knight ON uses this panel. Turn it off to use advanced Actions or Combat. Enabling Knight stops both advanced rotations.

Auto follows the attack list. Single uses rows with zero area minimum. Area uses positive minimums. Weapon skips attack spells. Taunt and Defense have separate switches.

Chase OFF holds adjacent targets. Range changes the maximum pursuit from 2 to 6 steps. Profile limits still apply.

HP is the attack floor. MP is the percentage kept in reserve. Spike guard suspends offense and support after a 12 point HP drop in one second.

Knight heals replace the two HP spell rows only while both Knight and Knight heals are on. Healing can run during pause. HP potions stay independent. Put urgent spells first.

Defense takes priority over taunt and attacks. A visible player blocks area attacks and taunt. Cast status shows attempts, not server confirmation.]],{title="Knight guide",description="Close to return. Edits are ignored."},function()end)
end)
button("mode","Combat mode","Cycle Auto, Single, Area and Weapon. Support toggles are separate.",function()
  cfg.mode=cfg.mode%4+1
  refresh()
  feedback:setText(modes[cfg.mode].." attacks")
end)
button("chase","Knight chase","Off selects adjacent enemies only. On approaches within the range below.",function()
  cfg.chase=not cfg.chase refresh()
  feedback:setText(cfg.chase and "Short pursuit" or "Adjacent only")
end)
button("distance","Chase range","Cycle 2 to 6 steps. Chase must be on.",function()
  cfg.distance=cfg.distance%6+1
  if cfg.distance==1 then cfg.distance=2 end
  refresh()
  feedback:setText(cfg.chase and "Range updated" or "Chase is off")
end)
button("limits","Attack HP / MP","Edit minimum attack HP and mana percentage to keep.",function()
  if Combat15.className()=="Knight" then Combat15.editLimits(feedback) end
end)
button("spike","Spike guard","Hold attacks and support for 2.5 seconds after a sudden HP drop.",function()
  if Combat15.className()=="Knight" then Combat15.toggleGuard() end
end)
button("attack","Knight rotation","Edit attack rules. Exact monster names take priority.",function()
  UI.MultilineEditorWindow(cfg.rotation or Combat15.knightStarter(),{
    title="Knight attacks in priority order",
    description="words|mana|cooldown ms|range|AoE minimum|monster or *. Empty for weapon only."},function(text)
    local list,err=Combat15.parse(text)
    if not list then return feedback:setText(err) end
    cfg.rotation,rules=text,list
    feedback:setText(#list.." attacks saved")
  end)
end)
button("book","Edit heals","One rule per line. Put urgent heals first.",function()
  UI.MultilineEditorWindow(cfg.heals or "",{title="Knight healing in priority order",
    description="words|mana|cooldown ms|HP percent or lower. Re-enable after saving."},function(text)
    local list=parseHeals(text)
    if not list then return feedback:setText("Check heal rules") end
    cfg.heals,heals,cfg.healOn=text,list,false
    refresh()
    feedback:setText("HP tab healing")
  end)
end)
button("heal","Toggle heals","Replace HP tab spell rows while Knight is on. Potions still work.",function()
  heals=parseHeals(cfg.heals or "") or {}
  if #heals==0 then return feedback:setText("Edit heals first") end
  cfg.healOn=not cfg.healOn
  refresh()
  feedback:setText(K.healing() and "Knight healing" or "HP tab healing")
end)
local function editor(key,title,defense)
  button(key.."Edit","Edit "..title,defense and "Configure defense at low HP." or "Configure taunt by adjacent monster count.",function()
    UI.MultilineEditorWindow(cfg[key],{title=title,
      description="words|mana|cooldown ms|"..(defense and "HP percent or lower" or "minimum adjacent monsters")},function(text)
      if text~="" and not parseSupport(text,defense) then return feedback:setText("Check "..title) end
      cfg[key],cfg[key.."On"]=text,false
      loadRules()
      refresh()
      feedback:setText("Saved, toggle on")
    end)
  end)
  button(key,"Toggle "..title,defense and "Use defense below its HP limit." or "Taunt packs when no other player is visible.",function()
    if not parseSupport(cfg[key],defense) then return feedback:setText("Edit "..title) end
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
    if Combat15 and Combat15.className()=="Knight" then
      report:setText(Combat15.isCustom() and "Advanced active" or "Knight off")
      count:setText("Adjacent -")
    end
    return
  end
  local me=g_game.getLocalPlayer()
  if me and tryHeal(me) then return end
  if not me or HuntPaused or not TargetBot.isOn() or (isInPz and isInPz()) then
    count:setText("Adjacent -")
    return report:setText("Paused")
  end
  local specs=getSpectators()
  local n,unsafe,seen=adjacent(me,specs)
  count:setText("Adjacent "..n..(unsafe and " / player" or ""))
  if Combat15.isCustom() then return report:setText("Custom controls") end
  local hold=Combat15.reason()
  if hold then return report:setText(hold=="Cooldown" and lastCast~="" and lastCast or hold) end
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
  if not rule and hp>=Combat15.hpFloor() and cfg.mode~=4 then
    local attacks={}
    for _,r in ipairs(rules) do
      if cfg.mode==1 or (cfg.mode==2 and r.count==0) or (cfg.mode==3 and r.count>0) then
        attacks[#attacks+1]=r
      end
    end
    rule=Combat15.pick(attacks,mob,me,specs)
  end
  if not rule then return report:setText(hp<Combat15.hpFloor() and "Low HP" or "Weapon only") end
  lastCast=rule.word
  report:setText(rule.word)
  Combat15.castRule(rule)
end)
finish()
