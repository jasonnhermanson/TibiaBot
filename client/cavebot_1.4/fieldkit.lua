-- Tool pages share dashboard navigation and guard stale editor callbacks.
setDefaultTab("Main")
local F={pages={},list={},errors={}}
FieldKit=F
local function owner()
  local me=g_game.getLocalPlayer()
  return me and me:getName()
end
function F.owner() return owner() end
function F.register(name,hint,draw)
  F.pages[name]={title=name,hint=hint,draw=draw}
  F.list[#F.list+1]=name
end
function F.data()
  local name=assert(owner(),"Sign in first")
  storage.fieldKit=storage.fieldKit or {}
  storage.fieldKit[name]=storage.fieldKit[name] or {}
  return storage.fieldKit[name]
end
local label=UI.Label("Field Kit ready")
function F.note(s) label:setText(s) F.message=s end
function F.open(name,info)
  local page=F.pages[name]
  if not owner() then F.note("Sign in first") return end
  if not page or not OpenCards1914 then F.note("Check dashboard") return end
  local who=owner()
  return OpenCards1914(15,{title=page.title,hint=info or page.hint,draw=function(add,lines,cols,rows)
    if owner()~=who then add("Character changed") return end
    if name~="Field Kit" then add("Field Kit",F.home) end
    if name~="Field Kit" then add("Refresh",function()F.open(name)end) end
    page.draw(add,lines,F.data(),cols,rows)
  end})
end
function F.edit(page,title,description,initial,save)
  local who=owner()
  local role=Combat15 and Combat15.className()
  UI.MultilineEditorWindow(tostring(initial or ""),{title=title,description=description},function(value)
    if who~=owner() or (Combat15 and role~=Combat15.className()) then F.note("Profile changed") return end
    local ok,msg=pcall(save,value)
    F.open(page,ok and (msg or "Saved") or "Check input")
  end)
end
function F.keys(t)
  local list={}
  for k in pairs(t or {}) do list[#list+1]=k end
  table.sort(list)
  return list
end
function F.int(s,min,max)
  local n=type(s)=="string" and tonumber(s:match("^%s*(%d+)%s*$"))
  if n and n>=min and n<=max then return n end
end
function F.home() F.open("Field Kit") end
F.pages["Field Kit"]={title="Field Kit",hint="Hover over a tool for help. Check your settings before arming spells.",draw=function(add,lines,state,cols,rows)
  local function link(name)
    if F.pages[name] then add(name,function()F.open(name)end,F.pages[name].hint) else add("Check "..name) end
  end
  if cols==3 and rows==8 then
    add("  COMBAT")
    link("Spell builder") link("Druid") link("Sorcerer")
    add(function()return F.mode and F.mode() or "Controller OFF" end)
    add("Stop kit spells",function()F.disarm() F.home()end)
    link("Origins checks") add("")
    add("  EXPLORATION")
    link("Bestiary planner") link("Route inspector") link("Quest preparation") link("Boss and daily timers")
    add("Quest journal",function()OpenCards1914(1)end)
    add("") add("")
    add("  INVENTORY & STATS")
    link("Loot values") link("Equipment planner") link("Hunt analytics")
    add("Backpacks",function()OpenCards1914(10)end)
    add("Resupply and depot",function()OpenCards1914(14)end)
  else
    for _,name in ipairs(F.list)do link(name) end
    add("Stop kit spells",function()F.disarm() F.home()end)
  end
end}
UI.Button("Field Kit",F.home)
local function loadTool(file)
  local ok,err=pcall(dofile,"/"..file..".lua")
  if not ok then F.errors[#F.errors+1]=file F.note("Check "..file) print(tostring(err)) end
end
loadTool("kit/loot")
loadTool("kit/spells")
loadTool("kit/mage")
loadTool("classes/druid")
loadTool("classes/sorcerer")
loadTool("kit/bestiary")
loadTool("kit/routes")
loadTool("kit/quests")
loadTool("kit/timers")
loadTool("kit/gear")
loadTool("kit/analytics")
loadTool("kit/preflight")
