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
local mode=UI.Label("")
local health=UI.Label("")
local function refresh()
  mode:setText(cfg.chase and "Chase up to 4" or "Adjacent only")
  health:setText(not cfg.rest and "Rest off" or (resting and "Rest until 70%" or "Rest at 40%"))
end
UI.Button("Toggle short chase",function()cfg.chase=not cfg.chase refresh()end)
UI.Button("Toggle HP rest",function()cfg.rest=not cfg.rest resting=false refresh()end)
-- Rook spellbook is independent of vocation spells and HP-tab settings.
local report=UI.Label("Rook spells off")
local nextHeal,nextAttack=0,0
local book=cfg.book or {hp=75,reserve=20,healDelay=1100,attackDelay=2100,range=1}
cfg.book=book
local function spell(s)
  return type(s)=="string" and #s<=48 and s:match("^[a-zA-Z][a-zA-Z ]+$")
end
local function switch(kind,title)
  local label=UI.Label("")
  local function update() label:setText(title..(book[kind.."On"] and " ON" or " OFF")) end
  UI.Button("Toggle "..title,function()
    if not spell(book[kind]) and not (kind=="attack" and book.rotation and book.rotation~="") then return report:setText("Enter spell words") end
    book[kind.."On"]=not book[kind.."On"]
    update()
    report:setText("Settings saved")
  end)
  update()
  return update
end
local function field(kind,title)
  local update
  UI.Label(title.." words")
  UI.TextEdit(book[kind] or "",function(_,text)
    local words=text:match("^%s*(.-)%s*$")
    if words==(book[kind] or "") then return end
    book[kind]=words
    book[kind.."On"]=false
    if update then update() end
    report:setText("Enable after edit")
  end)
  update=switch(kind,title)
  if kind=="attack" then R.attackLabel=update end
end
field("heal","Heal")
field("attack","Attack")
UI.Button("Rook spell limits",function()
  local values=table.concat({book.hp,book.reserve,book.healDelay,book.attackDelay,book.range},",")
  UI.MultilineEditorWindow(values,{title="Rook spell limits",
    description="Heal HP%, reserve MP%, heal ms, attack ms, single-target range"},function(s)
    local h,m,a,b,r=s:match("^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*$")
    h,m,a,b,r=tonumber(h),tonumber(m),tonumber(a),tonumber(b),tonumber(r)
    if not h or h<1 or h>100 or m>100 or a<1000 or b<1000 or a>600000 or b>600000 or r<1 or r>7 then
      return report:setText("Invalid limits")
    end
    book.hp,book.reserve,book.healDelay,book.attackDelay,book.range=h,m,a,b,r
    report:setText("Limits saved")
  end)
end)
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
    book.attackOn=false R.attackLabel()
    loadRotation()
    report:setText("Enable Attack")
  end)
end)
function R.blockAttack()
  return R.hold() or (book.healOn and spell(book.heal) and hppercent()<=book.hp)
end
function R.cast()
  if not R.active() or not Combat15 then return end
  loadRotation()
  local me=g_game.getLocalPlayer()
  if not me or me:getMaxMana()<=0 then return report:setText("No mana pool") end
  if not book.healOn and not book.attackOn then return report:setText("Rook spells off") end
  local hp=hppercent()
  if hp<=0 or me:getMana()<=0 then return report:setText("Waiting") end
  if book.healOn and spell(book.heal) and hp<=book.hp then
    if now>=nextHeal then
      nextHeal=now+book.healDelay
      if TargetBot.saySpell(book.heal,500) then report:setText("Heal requested") end
    end
    return
  end
  if ClassActions and ClassActions.active() then return end
  if not book.attackOn or (#rotation==0 and not spell(book.attack)) then return report:setText("Heal ready") end
  if HuntPaused or not TargetBot.isOn() or R.hold() or Combat15.reason() or now<nextAttack then return report:setText("Attack held") end
  if me:getMana()*100<=me:getMaxMana()*book.reserve then return report:setText("Mana reserve") end
  local mob=g_game.getAttackingCreature()
  if not mob or not mob:isMonster() or mob:getHealthPercent()<=0 then return report:setText("No monster") end
  local specs=getSpectators()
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
