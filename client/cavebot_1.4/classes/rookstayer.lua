-- No-vocation combat policy. The slot number is stable across 1.6.x.
local R={}
Rookstayer=R
local cfg=storage.rook16 or {chase=false,rest=true}
storage.rook16=cfg
local resting=false
function R.active()
  return storage.combat15 and storage.combat15.slot==6
end
function R.hold()
  if not R.active() or not cfg.rest then resting=false return false end
  local hp=hppercent()
  if hp<=40 then resting=true elseif hp>=70 then resting=false end
  return resting
end
function R.range()
  if cfg.chase and not R.hold() then return 4 end
  return 1
end
function R.walk(creature)
  if R.range()==1 or player:isWalking() then return end
  local q=creature:getPosition()
  if not q then return end
  local p=player:getPosition()
  if p.z~=q.z or math.max(math.abs(p.x-q.x),math.abs(p.y-q.y))<=1 then return end
  TargetBot.walkTo(q,4,{precision=1,ignoreNonPathable=false})
end
setDefaultTab("Main")
local finish=HuntSection("Rookstayer")
-- Keep the controls in the first two dashboard columns. The dashboard skips inline text edits.
local nextHeal,nextAttack,nextTurn=0,0,0
local book=cfg.book or {hp=75,reserve=20,healDelay=1100,attackDelay=2100,range=1}
cfg.book=book
book.waveRange=book.waveRange or 3
local function spell(s)
  return type(s)=="string" and #s<=48 and s:match("^[a-zA-Z][a-zA-Z ]+$")
end
local controls={}
local report
local function update()
  for _,entry in ipairs(controls) do
    local w=entry.widget
    local on=entry.key and book[entry.key]
    local title=entry.title()
    if entry.key then title=title..(on and " ON" or " OFF") end
    if w and w.setText then w:setText(title) end
    if w and w.setColor and entry.key then w:setColor(on and "#77ff99" or "#ff8585") end
  end
end
local function button(title,key,tip,fn)
  local w=UI.Button(title(),function()fn() update()end)
  if w and w.setTooltip then w:setTooltip(tip) end
  controls[#controls+1]={widget=w,title=title,key=key}
end
local function edit(kind,title)
  button(function()
    local value=book[kind]
    if not spell(value) then return title end
    return "Edit "..(kind=="wave" and "wave" or kind)..": "..value
  end,nil,"Enter the spell words you use on this character.",function()
    UI.MultilineEditorWindow(book[kind] or "",{title=title,
      description="Enter exactly what you type to cast. Clear to remove. Enable after saving."},function(raw)
      if type(raw)~="string" then return end
      local words=raw:match("^%s*(.-)%s*$")
      if words~="" and not spell(words) then return report:setText("Check spell words") end
      book[kind]=words
      book[kind.."On"]=false
      update()
      report:setText(words=="" and "Spell cleared" or "Saved. Enable spell")
    end)
  end)
end
local function toggle(kind,title,tip)
  local key=kind.."On"
  button(function()return title end,key,tip,function()
    if book[key] then book[key]=false return report:setText(title.." off") end
    local rotation=kind=="attack" and book.rotation and book.rotation~=""
    if not spell(book[kind]) and not rotation then return report:setText("Edit spell first") end
    if kind~="heal" then
      if ClassActions and ClassActions.active() then return report:setText("Turn Actions off") end
      book.attackOn,book.waveOn=false,false
    end
    book[key]=true
    report:setText(title.." enabled")
  end)
end
edit("heal","Edit heal spell")
toggle("heal","Auto heal","Repeat healing at the chosen HP or continuously in Always mode.")
button(function()return book.always and "Heal mode: Always" or "Heal at "..book.hp.."% or less" end,nil,
  "Switch between HP threshold and repeating even at full health.",function()book.always=not book.always end)
edit("wave","Edit Fire Wave")
toggle("wave","Auto Fire Wave","Face the current monster before casting. Replaces regular Rook attacks.")
button(function()return "Wave range: "..book.waveRange end,nil,"Cycle maximum straight-line distance from 1 to 7 tiles.",
  function()book.waveRange=book.waveRange%7+1 end)
UI.Button("Rook spell limits",function()
  local values=table.concat({book.hp,book.reserve,book.healDelay,book.attackDelay,book.range},",")
  UI.MultilineEditorWindow(values,{title="Rook spell limits",
    description="Heal HP%, reserve MP%, heal ms, attack ms, basic range"},function(s)
    local h,m,a,b,r=s:match("^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*$")
    h,m,a,b,r=tonumber(h),tonumber(m),tonumber(a),tonumber(b),tonumber(r)
    if not h or h<1 or h>100 or m>100 or a<1000 or b<1000 or a>600000 or b>600000 or r<1 or r>7 then
      return report:setText("Invalid limits")
    end
    book.hp,book.reserve,book.healDelay,book.attackDelay,book.range=h,m,a,b,r
    update()
    report:setText("Limits saved")
  end)
end)
report=UI.Label("Rook spells off")
local function delayButton(kind,label)
  local key=kind.."Delay"
  button(function()return label.." "..book[key].." ms" end,nil,"Minimum time between requests. 1000 ms is one second.",function()
    UI.MultilineEditorWindow(tostring(book[key]),{title=label,description="Milliseconds from 1000 to 600000. Use the spell cooldown."},function(raw)
      local ms=type(raw)=="string" and tonumber(raw:match("^%s*(%d+)%s*$") or "")
      if not ms or ms<1000 or ms>600000 then return report:setText("Invalid interval") end
      book[key]=ms
      update()
      report:setText("Interval saved")
    end)
  end)
end
delayButton("heal","Heal interval")
delayButton("attack","Attack interval")
edit("attack","Edit basic attack")
toggle("attack","Auto attack","Uses saved rotation first, otherwise the basic spell. Replaces Fire Wave.")
update()
local rotation,loaded,ready={},nil,{}
local function parseRook(raw)
  if #raw>4096 then return nil,"Too long" end
  local lines={}
  for line in raw:gmatch("[^\r\n]+") do
    local words,delay=line:match("^%s*([a-zA-Z][a-zA-Z ]-)%s*,%s*(%d+)%s*$")
    if words then
      line=words.."|0|"..delay.."|"..book.range.."|0|*"
    end
    lines[#lines+1]=line
  end
  return Combat15.parse(table.concat(lines,"\n"))
end
local count=UI.Label("")
local function loadRotation()
  if not Combat15 then return end
  local raw=book.rotation or ""
  if raw.."/"..book.range==loaded then return end
  rotation=parseRook(raw) or {}
  loaded=raw.."/"..book.range
  count:setText(#rotation.." rotation rules")
end
UI.Button("Edit Rook rotation",function()
  UI.MultilineEditorWindow(book.rotation or "",{title="Rookstayer rotation",
    description="One per line: spell words, cooldown ms. Advanced: words|mana|ms|range|AoE min|monster"},function(text)
    local list,err=parseRook(text)
    if not list then return report:setText(err) end
    book.rotation=#list>0 and text or ""
    book.attackOn=false update()
    loadRotation()
    report:setText("Enable Auto attack")
  end)
end)
local mode=UI.Label("")
local health=UI.Label("")
local function refresh()
  mode:setText(cfg.chase and "Chase up to 4" or "Adjacent only")
  health:setText(not cfg.rest and "Rest off" or (resting and "Rest until 70%" or "Rest at 40%"))
end
UI.Button("Toggle short chase",function()cfg.chase=not cfg.chase refresh()end)
UI.Button("Toggle HP rest",function()cfg.rest=not cfg.rest resting=false refresh()end)
-- Never queue a cast after a turn. Re-evaluate target, safety and direction on the next tick.
local function wave(me,mob,specs)
  local p,q=me:getPosition(),mob:getPosition()
  if not p or not q or p.z~=q.z then return "Target lost" end
  local dx,dy=q.x-p.x,q.y-p.y
  if math.max(math.abs(dx),math.abs(dy))>book.waveRange then return "Wave out of range" end
  if (dx==0 and dy==0) or (dx~=0 and dy~=0) then return "Align with target" end
  local found=false
  for _,c in ipairs(specs) do
    if c:isPlayer() and c:getId()~=me:getId() then return "Player nearby" end
    if c:getId()==mob:getId() and c:getHealthPercent()>0 then found=true end
  end
  if not found then return "Target lost" end
  if me:isWalking() then return "Waiting to stop" end
  if g_map and g_map.isSightClear then
    local ok,clear=pcall(g_map.isSightClear,p,q,true)
    if not ok or not clear then return "Check line of sight" end
  end
  local dir=dx>0 and 1 or dx<0 and 3 or dy>0 and 2 or 0
  if not me.getDirection then return "No direction API" end
  if me:getDirection()~=dir then
    if now>=nextTurn then
      local rotate=turn or g_game.turn
      nextTurn=now+500
      if not rotate or not pcall(rotate,dir) then return "Turn unavailable" end
    end
    return "Facing target"
  end
  if TargetBot.sayAttackSpell(book.wave,book.attackDelay) then
    nextAttack=now+book.attackDelay
    return "Wave requested"
  end
  return "Wave cooldown"
end
function R.blockAttack()
  return R.hold() or (book.healOn and spell(book.heal) and hppercent()<=book.hp)
end
function R.cast()
  if not R.active() or not Combat15 then return end
  loadRotation()
  local me=g_game.getLocalPlayer()
  if not me or me:getMaxMana()<=0 then return report:setText("No mana pool") end
  if not book.healOn and not book.attackOn and not book.waveOn then return report:setText("Rook spells off") end
  local hp=hppercent()
  if hp<=0 or me:getMana()<=0 then return report:setText("Waiting") end
  local urgent=hp<=book.hp and not (book.always and hp==100)
  if book.healOn and spell(book.heal) and (urgent or book.always) then
    if now>=nextHeal then
      if TargetBot.saySpell(book.heal,500) then
        nextHeal=now+book.healDelay
        return report:setText("Heal requested")
      end
    end
    if urgent then return report:setText("Heal priority") end
  end
  if ClassActions and ClassActions.active() then return report:setText("Actions in control") end
  local waving=book.waveOn and spell(book.wave)
  if not waving and (not book.attackOn or (#rotation==0 and not spell(book.attack))) then return report:setText("Heal ready") end
  if HuntPaused or not TargetBot.isOn() then return report:setText("Enable Targeting") end
  if R.hold() then return report:setText("HP rest") end
  local why=Combat15.reason()
  if why or now<nextAttack then return report:setText(why or "Attack cooldown") end
  if me:getMana()*100<=me:getMaxMana()*book.reserve then return report:setText("Mana reserve") end
  local mob=g_game.getAttackingCreature()
  if not mob or not mob:isMonster() or mob:getHealthPercent()<=0 then return report:setText("No monster") end
  local specs=getSpectators()
  if waving then return report:setText(wave(me,mob,specs)) end
  if #rotation>0 then
    local eligible={}
    for _,r in ipairs(rotation) do
      if now>=(ready[r.word] or 0) and me:getMana()-r.mp>=me:getMaxMana()*book.reserve/100 then
        eligible[#eligible+1]=r
      end
    end
    local rule=Combat15.pick(eligible,mob,me,specs)
    if not rule then return report:setText("No ready rule") end
    if TargetBot.sayAttackSpell(rule.word,book.attackDelay) then
      ready[rule.word]=now+rule.cd
      nextAttack=now+book.attackDelay
      report:setText(rule.word)
    end
    return
  end
  local p,q=me:getPosition(),mob:getPosition()
  if not p or not q or p.z~=q.z or math.max(math.abs(p.x-q.x),math.abs(p.y-q.y))>book.range then return report:setText("Out of range") end
  for _,c in ipairs(specs) do
    if c:getId()==mob:getId() and c:getHealthPercent()>0 then
      if TargetBot.sayAttackSpell(book.attack,book.attackDelay) then
        nextAttack=now+book.attackDelay
        report:setText("Attack requested")
      end
      return
    end
  end
  report:setText("Target lost")
end
macro(200,R.cast)

refresh()
macro(250,function()
  local was=resting
  if g_game.getLocalPlayer() then R.hold() end
  if health.setText and (was~=resting or R.active()) then refresh() end
end)
finish()
