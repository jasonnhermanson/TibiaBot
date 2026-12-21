-- One session-only controller for the builder and vocation modules.
local F=FieldKit
local title="Spell builder"
local controller,report=nil,"Idle"
function F.disarm(msg) controller=nil report=msg or "Off" end
function F.running()
  return controller and controller.owner==F.owner() and controller.role==Combat15.className()
end
function F.mode()return F.running() and controller.name or nil end
function F.status()return report end
function F.toggle(name,fn)
  if F.mode()==name then F.disarm() return end
  if HuntPaused then return "Hunt paused. Resume before arming." end
  if not F.owner() or Combat15.isCustom() or (Knight and Knight.active()) then return "Turn the active spell controller off first." end
  controller={owner=F.owner(),role=Combat15.className(),name=name,fn=fn}
  report="Armed"
end
function F.turn()
  if not controller then return end
  local ok,zone=pcall(isInPz)
  if not ok or type(zone)~="boolean" then F.disarm("Check protection zone API") return end
  if zone then F.disarm("Protection zone") return end
  if not F.running() or HuntPaused then F.disarm("Stopped") return end
  if Combat15.otherController() or (Knight and Knight.active()) then F.disarm("Another controller") return end
  local me=g_game.getLocalPlayer()
  local hold=Combat15.reason()
  if hold or hppercent()<Combat15.hpFloor() or (Rookstayer and Rookstayer.active() and Rookstayer.blockAttack()) then
    report=hold or "Healing priority" return
  end
  local word=controller.fn(me,g_game.getAttackingCreature(),getSpectators())
  report=word or "Waiting"
end
macro(200,function()
  if controller and not pcall(F.turn) then F.disarm("Check spell API") F.note(report) end
end)
function F.attack(me,mob,specs,list)
  if not mob or not mob:isMonster() or mob:getHealthPercent()<=0 then return "No target" end
  local r=Combat15.pick(list,mob,me,specs)
  if not r then return "No ready spell" end
  Combat15.castRule(r)
  return r.word
end
local function book()
  local d=F.data()
  d.spells=d.spells or {}
  local role=Combat15.className()
  d.spells[role]=d.spells[role] or {slot=1,sets={{},{},{}}}
  return d.spells[role]
end
local function fields(r)
  return table.concat({r.word,r.mp,r.cd,r.range,r.count,r.name},"|")
end
function F.validate(r)
  if not F.int(tostring(r.hp),1,100) then return end
  local list=Combat15.parse(fields(r))
  if not list or #list~=1 then return end
  local out=list[1] out.hp=tonumber(r.hp) out.on=r.on~=false
  return out
end
local function pick(me,mob,specs)
  local b=book()
  local ready={}
  for _,r in ipairs(b.sets[b.slot]) do
    if r.on and hppercent()>=r.hp then ready[#ready+1]=r end
  end
  return F.attack(me,mob,specs,ready)
end
local editPage="Spell details"
local draft,index,source,author
local function start(i)
  F.disarm()
  local b=book()
  source=b.sets[b.slot] author=b index=i
  local r=source[i] or {word="exori",mp=0,cd=2100,range=1,count=0,name="*",hp=80,on=false}
  draft=F.validate(r)
  F.open(editPage)
end
F.register(editPage,"Save after editing. New rows start disabled. Attack limits still apply.",function(add)
  if not draft or author~=book() or source~=author.sets[author.slot] then return end
  add("Cancel",function()F.open(title)end)
  for _,pair in ipairs({{"word","Words"},{"mp","Mana"},{"cd","Cooldown ms"},{"range","Range"},{"count","Enemies"},{"name","Monster or *"},{"hp","Min HP %"}})do
    local key,name=pair[1],pair[2]
    add(name.."  "..draft[key],function()
      local current=draft
      F.edit(editPage,name,"Cooldown 1000-600000. Range 1-9. Enemies 0 for single. HP 1-100.",current[key],function(s)
        if current~=draft or s:find("[|%c]") then return "Check field" end
        local old=draft[key] draft[key]=s
        local valid=F.validate(draft)
        if not valid then draft[key]=old return "Invalid field. Previous value kept." end
        draft=valid
      end)
    end)
  end
  add(draft.on and "Enabled ON" or "Enabled OFF",function() draft.on=not draft.on F.open(editPage) end)
  add("Save spell",function()
    F.disarm() source[index]=draft draft=nil F.open(title)
  end)
  if source[index] then
    add("Move up",function()
      if index>1 then source[index],source[index-1]=source[index-1],source[index] end
      F.open(title)
    end)
    add("Delete row",function()table.remove(source,index) F.open(title)end)
  end
end)
table.remove(F.list)
F.register(title,"Select a row to edit. Specific monsters take priority over wildcards.",function(add)
  local b=book()
  local list=b.sets[b.slot]
  add("Preset "..b.slot.." / 3",function() F.disarm() b.slot=b.slot%3+1 F.open(title) end)
  if #list<24 then add("New spell",function()start(#list+1)end) end
  add(F.mode()==title and "Builder ON" or "Builder OFF",function()
    local enabled=false
    for _,r in ipairs(list)do if r.on then enabled=true end end
    if not enabled then return F.open(title,"Enable a spell first.") end
    F.open(title,F.toggle(title,pick))
  end)
  add(F.status)
  add("Import rotation",function()
    if #list>0 then return F.open(title,"Choose an empty preset.") end
    local parsed=Combat15.parse(storage.combat15.rules[Combat15.className()] or "")
    for i,r in ipairs(parsed or {}) do r.hp=Combat15.hpFloor() r.on=true list[i]=r end
    F.open(title,#list.." rules imported")
  end)
  for i,r in ipairs(list) do
    local n=i
    add(i.."  "..r.word..(r.on and " ON" or " OFF"),function()start(n)end,fields(r))
  end
end)
