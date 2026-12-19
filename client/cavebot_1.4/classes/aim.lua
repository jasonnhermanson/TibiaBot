-- Directional attacks. Row widths run from the caster outward.
local A={}
WaveAim=A
local books=storage.aim194 or {}
storage.aim194=books
local armed,moving,ready,rows=nil,nil,{},{}
local nextTurn,nextMove,settle=0,0,0
local tracked,untilTime
local function role()return Combat15 and Combat15.className() or "Rookstayer" end
local function book()
  local name=role()
  books[name]=books[name] or {text=""}
  return books[name]
end
function A.listOn()return armed~=nil and armed==role() end
local refresh
function A.disarm()
  armed,moving,tracked=nil,nil,nil
  if refresh then refresh() end
end
local function fire()
  local b=storage.rook16 and storage.rook16.book
  return role()=="Rookstayer" and b and b.waveOn and b
end
local function active()return A.listOn() or fire() end
function A.stopMoving()
  moving,tracked,untilTime=nil,nil,nil
  if refresh then refresh() end
end
local function movementAllowed()
  return not (Rookstayer and Rookstayer.active()) or Rookstayer.chasing()
end
local function canMove()
  return movementAllowed() and moving==role() and active() and not (ClassActions and ClassActions.active())
end
local function widths(raw)
  if type(raw)~="string" then return end
  local beam=raw:match("^beam([1-9])$")
  if beam then return ("1"):rep(tonumber(beam)) end
  if #raw>=1 and #raw<=9 and raw:match("^[13579]+$") then return raw end
end
function A.parse(raw)
  if type(raw)~="string" or #raw>2048 then return end
  local result,used={},{}
  for line in raw:lower():gmatch("[^\r\n]+") do
    if line:find("%S") then
      local word,shape,ms,mp=line:match("^%s*([a-z][a-z ]-)%s*|%s*(%w+)%s*|%s*(%d+)%s*|%s*(%d+)%s*$")
      shape,ms,mp=widths(shape),tonumber(ms),tonumber(mp)
      if not shape or not ms or #word>48 or used[word] or #result>=12 or ms<1000 or ms>600000 or mp>100000 then return end
      used[word]=true
      result[#result+1]={word=word,shape=shape,ms=ms,mp=mp}
    end
  end
  return result
end
local function fireShape(b)
  return (book().shape or "1335555"):sub(1,b.waveRange)
end
local function options(mana)
  local list={}
  local function include(r)
    if now>=(ready[r.word:lower()] or 0) and mana>=r.mp then list[#list+1]=r end
  end
  local b=fire()
  if A.listOn() then for _,r in ipairs(rows) do include(r) end end
  if b and b.wave and b.wave~="" then
    local duplicate=false
    if A.listOn() then
      for _,r in ipairs(rows) do if r.word==b.wave:lower() then duplicate=true end end
    end
    if not duplicate then include({word=b.wave,shape=fireShape(b),ms=b.attackDelay,mp=0}) end
  end
  return list
end
-- A movement lease is renewed only for the monster selected by TargetBot.
function A.track(mob,looting)
  tracked,untilTime=nil,nil
  if not canMove() or looting or HuntPaused then return false end
  local b=fire()
  local reach=b and #fireShape(b) or 0
  if A.listOn() then for _,r in ipairs(rows) do reach=math.max(reach,#r.shape) end end
  local me=g_game.getLocalPlayer()
  local p,q=me and me:getPosition(),mob:getPosition()
  if not p or not q or p.z~=q.z or math.max(math.abs(p.x-q.x),math.abs(p.y-q.y))>reach+1 then return false end
  -- Let melee pursuit close the gap before borrowing movement for a better shot.
  if Rookstayer and Rookstayer.active() and Rookstayer.range()>1
    and math.max(math.abs(p.x-q.x),math.abs(p.y-q.y))>1 then return now<settle end
  tracked,untilTime=mob:getId(),now+250
  return true
end
function A.keep(mob)
  return canMove() and tracked and untilTime>=now and mob:getId()==tracked
end
local axes={{0,-1},{1,0},{0,1},{-1,0}}
local names={"N","E","S","W"}
local function distance(a,b)return math.max(math.abs(a.x-b.x),math.abs(a.y-b.y)) end
local function clear(p,q)
  if not g_map or not g_map.isSightClear then return true end
  local ok,v=pcall(g_map.isSightClear,p,q,true)
  return ok and v
end
local function better(a,b)
  if not b or a.n~=b.n then return not b or a.n>b.n end
  if (a.step==nil)~=(b.step==nil) then return a.step==nil end
  if a.target~=b.target then return a.target end
  if a.facing~=b.facing then return a.facing end
  return a.index<b.index
end
local function stepTo(p,q)
  if not g_map or not g_map.getTile or not getPath or not walk then return end
  local tile=g_map.getTile(q)
  if not tile or not tile:isWalkable(false) or (tile.isPathable and not tile:isPathable())
    or (tile.hasCreature and tile:hasCreature()) or (tile.isPz and tile:isPz())
    or (tile.isHouseTile and tile:isHouseTile()) then return end
  if (tile.isFloorChange and tile:isFloorChange())
    or (tile.hasMagicField and tile:hasMagicField()) then return end
  local path=getPath(p,q,1,{precision=0,ignoreNonPathable=false})
  if path and #path==1 and type(path[1])=="number" then return path[1] end
end
function A.plan(me,mob,specs,spells,move)
  local p,q=me:getPosition(),mob:getPosition()
  if not p or not q or p.z~=q.z or not me.getDirection then return nil,"Target lost" end
  local current=me:getDirection()
  local mobs,seen,occupied={},{},{}
  local function tileKey(x,y)return x..":"..y end
  for _,c in ipairs(specs) do
    local id=c:getId()
    if c:isPlayer() and id~=me:getId() then return nil,"Player nearby" end
    local pos=c:getPosition()
    if pos and pos.z==p.z then
      occupied[tileKey(pos.x,pos.y)]=true
      if not seen[id] and c:isMonster() and c:getHealthPercent()>0 then
        seen[id]=true
        mobs[#mobs+1]={pos=pos,target=id==mob:getId()}
      end
    end
  end
  if not seen[mob:getId()] then return nil,"Target lost" end
  local best
  local function score(origin,step)
    local sight={}
    for dir,axis in ipairs(axes) do
      local buckets={}
      for i,r in ipairs(spells) do
        buckets[i]={n=0,dir=dir-1,step=step,spell=r,index=i,target=false,facing=current==dir-1}
      end
      for k,c in ipairs(mobs) do
        local x,y=c.pos.x-origin.x,c.pos.y-origin.y
        local depth=x*axis[1]+y*axis[2]
        if depth>0 and depth<=9 then
          local side=math.abs(x*axis[2]-y*axis[1])
          for i,r in ipairs(spells) do
            local width=tonumber(r.shape:sub(depth,depth))
            if width and side*2<width then
              if sight[k]==nil then sight[k]=clear(origin,c.pos) and true or false end
              if sight[k] then
                local a=buckets[i]
                a.n=a.n+1
                if c.target then a.target=true end
              end
            end
          end
        end
      end
      for _,a in ipairs(buckets) do if a.n>0 and better(a,best) then best=a end end
    end
  end
  score(p,nil)
  if move and (not best or best.n<#mobs) then
    local function adjacent(o)
      local n=0
      for _,c in ipairs(mobs) do if distance(o,c.pos)<=1 then n=n+1 end end
      return n
    end
    local risk=adjacent(p)
    for x=-1,1 do for y=-1,1 do
      local o={x=p.x+x,y=p.y+y,z=p.z}
      if (x~=0 or y~=0) and not occupied[tileKey(o.x,o.y)] and adjacent(o)<=risk then
        local ok,dir=pcall(stepTo,p,o)
        if ok and dir then score(o,dir) end
      end
    end end
  end
  return best,"No clear shot"
end
local lastPlan
function A.run(me,mob,specs,budget,delay)
  if not active() or HuntPaused or not TargetBot.isOn() or (isInPz and isInPz()) then return "Aim paused" end
  if me:isWalking() or (me.isAutoWalking and me:isAutoWalking()) or now<settle then return "Waiting to stop" end
  local spells=options(budget)
  if #spells==0 then return "Cooldown or mana" end
  local move=A.keep(mob) and now>=nextMove and hppercent()>=Combat15.hpFloor()
    and not (CaveBot and CaveBot.Recorder and CaveBot.Recorder.isOn())
    and not (CaveBot and CaveBot.isOn() and TargetBot.isCaveBotActionAllowed())
  local choice,why=A.plan(me,mob,specs,spells,move)
  if not choice then lastPlan=why return why end
  local info=names[choice.dir+1].." x"..choice.n
  lastPlan=info.." "..choice.spell.word
  if choice.step then
    nextMove,settle=now+1800,now+450
    local ok,sent=pcall(walk,choice.step)
    return ok and sent~=false and "Step for "..info or "Step failed"
  end
  if choice.dir~=me:getDirection() then
    if now>=nextTurn then
      nextTurn=now+500
      local rotate=turn or g_game.turn
      if not rotate or not pcall(rotate,choice.dir) then return "Turn unavailable" end
    end
    return "Facing "..info
  end
  local r=choice.spell
  if role()=="Rookstayer" then
    if not TargetBot.sayAttackSpell(r.word,delay) then return "Attack cooldown" end
  else
    Combat15.sent(delay)
    say(r.word)
  end
  ready[r.word:lower()]=now+r.ms
  return "Cast "..info,true
end

setDefaultTab("Main")
local finish=HuntSection("Wave aim")
local moveButton,listButton
refresh=function()
  if moveButton and moveButton.setText then moveButton:setText(moving==role() and "Move to aim ON" or "Move to aim OFF") end
  if listButton and listButton.setText then listButton:setText(A.listOn() and "Spell list ON" or "Spell list OFF") end
end
local note
moveButton=UI.Button("Move to aim OFF",function()
  if not movementAllowed() then return note:setText("Enable Chase first") end
  if moving==role() then moving=nil else moving=role() end
  tracked=nil
  refresh()
end)
note=UI.Label("Aim ready")
function A.spellStatus()return note:getText() end
local function show(s)note:setText(s)end
local function quick(title,shape)
  UI.Button(title,function()
    local name=role()
    UI.MultilineEditorWindow("",{title=title,description="Spell words only. Starts with "..shape.." / 4100 ms / 0 mana. Adjust in Edit waves + beams."},function(raw)
      if role()~=name or type(raw)~="string" then return end
      local words=raw:match("^%s*([a-zA-Z][a-zA-Z ]-)%s*$")
      if not words then return show("Check words") end
      local text=book().text
      local combined=(text=="" and "" or text.."\n")..words.."|"..shape.."|4100|0"
      if not A.parse(combined) then return show("Duplicate or full") end
      armed=nil
      book().text=combined
      refresh()
      show("Saved / list OFF")
    end)
  end)
end
UI.Button("Edit waves + beams",function()
  local name=role()
  UI.MultilineEditorWindow(book().text,{title=name.." waves and beams",
    description="Words|widths or beam5|cooldown ms|mana. Example: test wave|133|4100|30"},function(raw)
    if name~=role() then return end
    local list=A.parse(raw)
    if not list then return show("Check spell list") end
    armed=nil
    book().text=raw
    show(#list.." saved / OFF")
    refresh()
  end)
end)
listButton=UI.Button("Spell list OFF",function()
  if A.listOn() then armed=nil show("Spell list off") refresh() return end
  if (ClassActions and ClassActions.active()) or (Combat15 and Combat15.isCustom and Combat15.isCustom())
    or (Knight and Knight.active()) then return show("Stop other rotation") end
  rows=A.parse(book().text) or {}
  if #rows==0 then return show("Edit waves first") end
  armed=role()
  show("Spell list ready")
  refresh()
end)
quick("Add wave","133")
quick("Add beam","beam5")
UI.Button("Fire Wave shape",function()
  if role()~="Rookstayer" then return show("Use spell list") end
  UI.MultilineEditorWindow(book().shape or "1335555",{title="Rook Fire Wave",
    description="Each digit is a row width, nearest first. Wave range caps the length. Use 1, 3, 5, 7 or 9."},function(raw)
    if role()~="Rookstayer" then return end
    local pattern=widths(raw)
    if not pattern or #pattern>7 then return show("Check shape") end
    book().shape=pattern
    show("Fire "..pattern)
  end)
end)
UI.Button("Aim help",function()
  UI.MultilineEditorWindow(table.concat({
    "Aim compares all four directions. An active monster target is required.",
    "Add wave and Add beam save the words with starter values. Check range, delay and mana before enabling.",
    "Move to aim allows one step for a strictly higher hit count. Rechecks before casting.",
    "Auto Fire Wave uses the Rook range and shape. No list needed.",
    "Extra spells: one line per spell. Replace the example words with your server words.",
    "test wave|13355|4100|30",
    "test beam|beam6|4100|20",
    "13355 means 5 rows, width 1 then 3,3,5,5. beam6 is 6 tiles long and one wide.",
    "Last two numbers: spell cooldown in ms and mana cost. Enable Spell list after saving.",
    "Use Spell list instead of Actions or custom rotations. With Rook Fire Wave enabled both compete.",
    "Other players, low HP, walking or a blocked shot can prevent casts. Counts are estimates."
  },"\n"),{title="Wave and beam aiming",description="Close this guide to continue."},function()end)
end)
finish()
local lastRole
macro(200,function()
  if not Combat15 then return end
  if lastRole~=role() then
    if lastRole then A.disarm() end
    lastRole=role()
    lastPlan=nil
    refresh()
    show("Aim ready")
  end
  if role()=="Rookstayer" then
    if lastPlan then show(lastPlan) lastPlan=nil end
    return
  end
  if not A.listOn() then return end
  if HuntPaused or not TargetBot.isOn() then return show("Enable Targeting") end
  local me,mob=g_game.getLocalPlayer(),g_game.getAttackingCreature()
  if not me or not mob or not mob:isMonster() or mob:getHealthPercent()<=0 then return show("No monster") end
  if hppercent()<Combat15.hpFloor() then return show("Low HP") end
  if Combat15.reason() then return end
  local result=A.run(me,mob,getSpectators(),me:getMana()-me:getMaxMana()*Combat15.mpReserve(),2100)
  show(result)
end)
