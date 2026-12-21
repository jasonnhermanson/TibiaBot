-- No-vocation combat policy. The slot number is stable across 1.6.x.
local R={}
Rookstayer=R
local cfg=storage.rook16 or {chase=false,rest=true}
storage.rook16=cfg
cfg.restAt=cfg.restAt or 40
cfg.resumeAt=cfg.resumeAt or 70
if cfg.chaseMode=="Adjacent" then cfg.chaseMode="Profile" end
cfg.chaseMode=cfg.chaseMode or "Battle list"
-- Pursuit must be armed explicitly. Do not inherit the old saved chase flag.
local armed=false
local shortcut,update
function R.chasing()return armed and R.active() end
local function paintChase()
  if not shortcut then return end
  if shortcut.setText then shortcut:setText(armed and "Rook chase ON" or "Rook chase OFF") end
  if shortcut.setColor then shortcut:setColor(armed and "#77ff99" or "#ff8585") end
end
function R.stopChase()
  armed=false
  if WaveAim and WaveAim.stopMoving then WaveAim.stopMoving() end
  if TargetBot and TargetBot.walkTo then TargetBot.walkTo(nil) end
  if g_game.setChaseMode then pcall(g_game.setChaseMode,0) end
  paintChase()
  if update then update() end
end
local function toggleChase()
  if not R.active() then return end
  if armed then return R.stopChase() end
  armed=true
  paintChase()
  update()
end
local resting=false
function R.active()
  return storage.combat15 and storage.combat15.slot==6
end
function R.hold()
  if not R.active() or not cfg.rest then resting=false return false end
  local hp=hppercent()
  if hp<=cfg.restAt then resting=true elseif hp>=cfg.resumeAt then resting=false end
  return resting
end
function R.battle()
  return R.active() and cfg.chaseMode=="Battle list"
end
function R.range()
  if not R.chasing() or HuntPaused or R.hold() then return 1 end
  return 12
end
function R.walk(creature,step)
  if R.range()==1 or player:isWalking() then return end
  local p,q=player:getPosition(),creature:getPosition()
  if not p or not q or p.z~=q.z or math.max(math.abs(p.x-q.x),math.abs(p.y-q.y))<=1 then return end
  -- Use the path already checked by TargetBot. Never step onto the monster.
  if type(step)=="number" and walk then return walk(step) end
  TargetBot.walkTo(q,R.range(),{precision=1,ignoreLastCreature=true,ignoreNonPathable=false})
end
setDefaultTab("Main")
shortcut=UI.Button("Rook chase OFF",toggleChase)
paintChase()
local finish=HuntSection("Rookstayer")
-- Keep the controls in the first two dashboard columns. The dashboard skips inline text edits.
local nextHeal,nextAttack=0,0
local book=cfg.book or {hp=75,reserve=20,healDelay=1100,attackDelay=2100,range=1}
cfg.book=book
book.waveRange=book.waveRange or 3
local function spell(s)
  return type(s)=="string" and #s<=48 and s:match("^[a-zA-Z][a-zA-Z ]+$")
end
local controls={}
local report
update=function()
  for _,entry in ipairs(controls) do
    local w=entry.widget
    local on=entry.key and book[entry.key]
    local title=entry.title()
    if entry.key then title=title..(on and " ON" or " OFF") end
    if w and w.setText then w:setText(title) end
    if w and w.setColor and entry.fn==toggleChase then w:setColor(armed and "#77ff99" or "#ff8585") end
    if w and w.setColor and entry.key then w:setColor(on and "#77ff99" or "#ff8585") end
  end
end
local function button(title,key,tip,fn)
  local w=UI.Button(title(),function()fn() update()end)
  if w and w.setTooltip then w:setTooltip(tip) end
  controls[#controls+1]={widget=w,title=title,key=key,fn=fn}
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
      if kind=="attack" and WaveAim then WaveAim.disarm() end
      book.attackOn,book.waveOn=false,false
    end
    book[key]=true
    report:setText(title.." enabled")
  end)
end
edit("heal","Edit heal spell")
toggle("heal","Auto heal","Repeat healing at the chosen HP or continuously in Always mode.")
button(function()return "Heal at "..book.hp.."% or less" end,nil,
  "Edit the HP threshold. Always heal also casts above it.",function()
    UI.MultilineEditorWindow(tostring(book.hp),{title="Heal at or below",
      description="Enter a whole HP percentage from 1 to 100, for example 85."},function(raw)
      local hp=type(raw)=="string" and tonumber(raw:match("^%s*(%d+)%s*%%?%s*$") or "")
      if not hp or hp<1 or hp>100 then return report:setText("Enter 1 to 100") end
      book.hp=hp
      update()
      report:setText("Heal at "..hp.."%")
    end)
  end)
button(function()return "Always heal" end,"always",
  "With Auto heal on, repeat even at full HP. Switch off to use the threshold only.",
  function()book.always=not book.always end)
edit("wave","Edit Fire Wave")
toggle("wave","Auto Fire Wave","Aim at the most monsters before casting. Replaces regular Rook attacks.")
local health,notice
local function showRest()
  local label=notice or (not cfg.rest and "Rest disabled" or
    (resting and ("Resting until "..cfg.resumeAt.."%") or "Rest ready"))
  health:setText(label)
end
button(function()return armed and "Chase ON" or "Chase OFF" end,nil,
  "Off holds melee range and disables wave steps. Pause hunt also stops route movement.",toggleChase)
button(function()return "Targets: "..cfg.chaseMode end,nil,
  "Battle list includes visible monsters. Profile follows Target rules. This does not enable chase.",function()
    cfg.chaseMode=cfg.chaseMode=="Battle list" and "Profile" or "Battle list"
  end)
button(function()return cfg.rest and "HP rest ON" or "HP rest OFF" end,nil,
  "Hold route movement, pursuit and offensive spells at low health.",function()
    cfg.rest=not cfg.rest
    notice=nil
    R.hold()
    showRest()
  end)
local function threshold(key,title)
  button(function()return title..cfg[key].."%" end,nil,"Enter a percentage, or both thresholds as 50,85.",function()
    UI.MultilineEditorWindow(tostring(cfg[key]),{title=title.."HP",
      description="Enter 1 to 100, or both as 50,85. Resume must be higher than rest."},function(raw)
      if type(raw)~="string" then return end
      local low,high=raw:match("^%s*(%d+)%s*%%?%s*,%s*(%d+)%s*%%?%s*$")
      if not low then
        local value=raw:match("^%s*(%d+)%s*%%?%s*$")
        if key=="restAt" then low,high=value,cfg.resumeAt else low,high=cfg.restAt,value end
      end
      low,high=tonumber(low),tonumber(high)
      if not low or not high or low<1 or low>=high or high>100 then
        notice="Need 1 <= rest < resume <= 100"
        return showRest()
      end
      cfg.restAt,cfg.resumeAt=low,high
      notice=nil
      R.hold()
      update()
      showRest()
    end)
  end)
end
threshold("restAt","Rest at ")
threshold("resumeAt","Resume at ")
health=UI.Label("Rest ready")
showRest()
button(function()return "Wave range: "..book.waveRange end,nil,"Cycle maximum straight-line distance from 1 to 7 tiles.",
  function()book.waveRange=book.waveRange%7+1 end)
report=UI.Label("Rook spells off")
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
local function needsHeal(hp,held)
  return book.healOn and spell(book.heal) and (held or hp<=book.hp or book.always)
end
function R.blockAttack()
  if R.hold() then return true end
  return needsHeal(hppercent(),false) and now>=nextHeal
end
-- Read the same rest latch used by the hunt without advancing it from the UI.
function R.resting() return cfg.rest and resting end
function R.spellStatus()
  return report.getText and report:getText()
end
function R.cast()
  if not R.active() or not Combat15 then return end
  loadRotation()
  local me=g_game.getLocalPlayer()
  if not me or me:getMaxMana()<=0 then return report:setText("No mana pool") end
  if not book.healOn and not book.attackOn and not book.waveOn and not (WaveAim and WaveAim.listOn()) then return report:setText("Rook spells off") end
  local hp=hppercent()
  if hp<=0 or me:getMana()<=0 then return report:setText(hp<=0 and "No HP" or "No mana") end
  local held=R.hold()
  if needsHeal(hp,held) then
    if now>=nextHeal then
      if TargetBot.saySpell(book.heal,500) then
        nextHeal=now+book.healDelay
        return report:setText("Heal requested")
      end
    end
    -- Between casts, use the shared heal cooldown instead of locking out offense.
  end
  if FieldKit and FieldKit.running and FieldKit.running() then return report:setText("Field Kit active") end
  if ClassActions and ClassActions.active() then return report:setText("Actions in control") end
  local waving=WaveAim and (WaveAim.listOn() or (book.waveOn and spell(book.wave)))
  if not waving and (not book.attackOn or (#rotation==0 and not spell(book.attack))) then return report:setText("Heal ready") end
  if HuntPaused or not TargetBot.isOn() then return report:setText("Enable Targeting") end
  if held then return report:setText("HP rest") end
  local why=Combat15.reason()
  if why or now<nextAttack then return report:setText(why or "Attack cooldown") end
  if me:getMana()*100<=me:getMaxMana()*book.reserve then return report:setText("Mana reserve") end
  local mob=g_game.getAttackingCreature()
  if not mob or not mob:isMonster() or mob:getHealthPercent()<=0 then return report:setText("No monster") end
  local specs=getSpectators()
  if waving then
    local result,sent=WaveAim.run(me,mob,specs,me:getMana()-me:getMaxMana()*book.reserve/100,book.attackDelay)
    if sent then nextAttack=now+book.attackDelay end
    return report:setText(result)
  end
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

local lastActive
macro(250,function()
  local active=R.active()
  if active~=lastActive and shortcut and shortcut.show and shortcut.hide then
    if active then shortcut:show() else shortcut:hide() end
    lastActive=active
  end
  if armed and (not active or not g_game.getLocalPlayer()) then R.stopChase() end
  if g_game.getLocalPlayer() then R.hold() end
  showRest()
end)
finish()
