local path="client/cavebot_1.4/"
local loadFile=dofile
local ui=assert(io.open(path.."dashboard/window.otui")):read("*a")
local sidebar,timers={},{}
local activeTab
local parent={getChildren=function()return sidebar end}
local w,fail,rootWidth,rootHeight,clicks=nil,"style",1280,720,0
local function widget(title)
  return {label=title or "",setText=function(self,x) self.label=x end,getText=function(self)return self.label end,
    getParent=function()return parent end,setEnabled=function(self,x)self.enabled=x end,
    setWidth=function(self,n) self.width=n end,setHeight=function(self,n) self.height=n end,
    getWidth=function(self)return self.width end,getHeight=function(self)return self.height end,
    setColor=function()end,setTooltip=function()end,show=function(self)self.visible=true end,
    hide=function(self)self.visible=false end,isVisible=function(self)return self.visible end}
end
local function add(title,fn)
  local x=widget(title) x.tab=activeTab x.onClick=fn sidebar[#sidebar+1]=x return x
end
UI={Button=add,Label=add,Separator=function()end,TextEdit=function()end}
local function find(list,label)
  for _,x in ipairs(list) do if x.label==label then return x end end
  error("Missing "..label)
end
local function button(label)find(sidebar,label):onClick()end
function UI.createWindow(name)
  assert(ui:find(name.." < MainWindow",1,true))
  if fail=="window" then return end
  w=widget()
  w.body={}
  for id in ui:gmatch("id: (%w+)") do
    if id=="colA" or id=="colB" or id=="colC" then w.body[id]=widget()
    elseif id~="body" then w[id]=widget() end
  end
  w.getPosition=function(self)return self.pos end
  w.setPosition=function(self,v)self.pos=v end
  w.focus=function()end w.raise=function()end
  w.destroy=function(self)self.dead=true end
  w.nav={} w.cells={}
  return w
end
function UI.createWidget(style,p)
  assert(fail~="controls" and p and ui:find(style.." < Button",1,true))
  local x=widget()
  local list=p==w.rail and w.nav or w.cells
  list[#list+1]=x
  return x
end
function setDefaultTab(name) activeTab=name end
function importStyle(name)if name=="/dashboard/window.otui" then assert(fail~="style") end end
function macro(_,f)timers[#timers+1]=f end
function dofile(name)
  if name=="/cavebot/cavebot.lua" then assert(activeTab=="Cave") end
  if name=="/targetbot/target.lua" then assert(activeTab=="Target") end
  if name=="/dashboard/window.lua" then loadFile(path.."dashboard/window.lua") end
  CaveBot.Recorder={panel=function()end,isOn=function()return false end}
end
function hppercent()return 88 end
function manapercent()return 70 end
storage={}
g_ui={getRootWidget=function()return {getWidth=function()return rootWidth end,getHeight=function()return rootHeight end}end}
g_game={getLocalPlayer=function()return {}end,getAttackingCreature=function()end}
loadFile(path.."cavebot.lua")
for _,title in ipairs({"Open Dashboard","Combat controls","Dashboard ready","XP/h ?   gp/h ?"}) do
  local actual=find(sidebar,title).tab
  assert(actual=="Main",title.." landed on "..tostring(actual))
end
local c,t=false,false
CaveBot.isOn=function()return c end
CaveBot.setOn=function()c=true end
CaveBot.setOff=function()c=false end
CaveBot.resetWalking=function()end
CaveBot.actionList={getChildCount=function()return 5 end}
TargetBot={isOn=function()return t end,setOn=function()t=true end,setOff=function()t=false end,
  walkTo=function()end,targetList={getChildCount=function()return 2 end}}
loadFile(path.."control.lua")
local saveSpell
UI.MultilineEditorWindow=function(_,_,fn)saveSpell=fn end
loadFile(path.."classes/aim.lua")
loadFile(path.."classes/rookstayer.lua")
HuntClassView("Rookstayer")
assert(find(sidebar,"Open Dashboard").tab=="Main")
local done=HuntSection("Knight")
local header=find(sidebar,"[+] Knight")
add("Knight OFF",function(x)clicks=clicks+1 x:setText("Knight ON")end)
done()
HuntClassView("Knight")
local close=HuntSection("Analytics")
for i=1,21 do add("Metric "..i) end
close()
for _,step in ipairs({"style","window","controls"}) do
  fail=step button("Open Dashboard") assert(find(sidebar,"UI: "..step) and header.visible)
end
fail=nil
rootHeight=420 button("Open Dashboard") assert(w.dead and find(sidebar,"UI: screen small"))
rootHeight=720 button("Open Dashboard")
assert(w.visible and #w.nav==11 and #w.cells==24 and w.width==906 and not c and not t)
w.hpTrack.width=400 w.mpTrack.width=400
timers[1]()
assert(w.hpFill.width==352 and w.mpFill.width==280 and w.hpValue.label=="88%" and w.mpValue.label=="70%")
assert(w.sessionFrame.visible and w.menuTitle.width==205)
local function cell(name)find(w.cells,name):onClick()end
cell("Check window") assert(w.foot.label:find("906 x 704"))
cell("Start both") assert(c and t)
cell("Targeting ON") assert(c and not t)
w.stopHunt:onClick() assert(not c and not t and HuntPaused)
cell("Compact sidebar") assert(not header.visible)
button("Restore sidebar")assert(header.visible)
w.nav[2]:onClick() cell("Knight OFF")assert(clicks==1 and find(w.cells,"Knight ON"))
for i=1,11 do w.nav[i]:onClick() assert(not w.dead) end
w.nav[8]:onClick()
assert(w.cells[17].label=="Metric 17")
w.sizing:onClick() assert(w.width==700 and w.height==704)
w.pos={x=200,y=99} w.dismiss:onClick() assert(not w.visible)
button("Open Dashboard")assert(w.pos.x==200 and w.pos.y==16)
assert(w.headline.label:find("Analytics")) w.nav[1]:onClick()
cell("Compact sidebar")
w.width=180 timers[1]() assert(w.dead and header.visible)
rootWidth=620 rootHeight=480 button("Open Dashboard")
assert(not w.healthFrame.visible and not w.sessionFrame.visible)
assert(w.width==604 and w.height==464 and w.pos.x<=16)
w.onEscape() assert(not w.visible)
storage.combat15={slot=6}
HuntClassView("Rookstayer")
button("Combat controls")
assert(w.headline.label:find("Rookstayer") and w.foot.label:find("Edit spell words"))
cell("Edit heal spell") saveSpell("test heal")
cell("Auto heal OFF")
cell("Heal at 75% or less") saveSpell("85%")
assert(storage.rook16.book.hp==85 and not storage.rook16.book.always)
cell("Always heal OFF")
cell("Heal at 85% or less") saveSpell("92")
timers[1]()
assert(storage.rook16.book.hp==92 and storage.rook16.book.always)
cell("Heal at 92% or less") saveSpell("101")
assert(storage.rook16.book.hp==92)
cell("Edit Fire Wave") saveSpell("test wave")
cell("Auto Fire Wave OFF")
assert(find(w.cells,"Auto heal ON") and find(w.cells,"Auto Fire Wave ON"))
assert(storage.rook16.book.always and storage.rook16.book.wave=="test wave")
assert(find(w.cells,"Edit heal: test heal") and find(w.cells,"Edit wave: test wave"))
cell("Chase OFF")
assert(find(w.cells,"Chase ON"))
cell("Move to aim OFF")
assert(find(w.cells,"Move to aim ON"))
assert(find(w.cells,"Targets: Battle list"))
cell("Rest at 40%") saveSpell("55%")
cell("Resume at 70%") saveSpell("90")
timers[1]()
assert(find(w.cells,"Rest at 55%") and find(w.cells,"Resume at 90%"))
cell("Rest at 55%") saveSpell("95")
assert(storage.rook16.restAt==55 and storage.rook16.resumeAt==90)
w.nextPage:onClick()
cell("Add beam") saveSpell("test beam")
cell("Add wave") saveSpell("ice wave")
w.prevPage:onClick()
cell("Spell list OFF")
assert(find(w.cells,"Spell list ON") and storage.aim194.Rookstayer.text=="test beam|beam5|4100|0\nice wave|133|4100|0")
w.stopHunt:onClick()
assert(not Rookstayer.chasing() and find(w.cells,"Move to aim OFF"))
w.dismiss:onClick()
HuntClassView("Knight")
button("Combat controls")
assert(w.headline.label:find("Combat") and w.visible)
w.onEscape()
DashboardRows191("Knight",{})
DashboardRows191("Rookstayer",{})
DashboardRows191("Wave aim",{})
DashboardRows191("Monitor",{})
button("Open Dashboard")
cell("Compact sidebar")
assert(header.visible and w.foot.label:find("No sidebar links"))
print("PASS: dashboard factory, layout limits, retries, eleven pages, commands, paging, position, compact fallback")
button("Backpacks")
assert(w.headline.label:find("Backpacks") and w.live.label:find("Hunt paused"))
HuntClassView("Rookstayer")
HuntCommands191.start()
local hp,mp=45,18
function hppercent()return hp end
function manapercent()return mp end
assert(Rookstayer.hold())
timers[1]() assert(w.live.label:find("HP rest 45%%") and w.live.label:find("90%%"))
hp=91 assert(not Rookstayer.hold())
local report="Mana reserve"
Rookstayer.spellStatus=function()return report end
timers[1]() assert(w.live.label:find("MP 18%%") and w.live.label:find("20%%"))
report="No monster"
timers[1]() assert(w.live.label:find("Chase OFF"))
report="Healing"
TargetBot.isActive=function()return true end
TargetBot.isCaveBotActionAllowed=function()return false end
timers[1]() assert(w.live.label:find("combat/loot") and w.live.label:find("Healing"))
CaveBot.Recorder.isOn=function()return true end
timers[1]() assert(w.live.label:find("Finish recording"))
CaveBot.Recorder.isOn=function()return false end
TargetBot.readStatus=function()error("No API")end
timers[1]() assert(w.live.label:find("unavailable") and w.visible and c and t)
print("PASS: live status, HP recovery, mana, pursuit, recording and display isolation")
w.nav[9]:onClick()
cell("Store shortcuts OFF")
assert(w.foot.label:find("No compatible") and w.visible)
local function native(title,x,y)
  local v=widget(title)
  v.show(v) v.width=20 v.height=20
  v.nodes={}
  function v:getChildren()return self.nodes end
  function v:getPosition()return {x=x,y=y}end
  function v:destroy()self.dead=true end
  return v
end
local root=native("",0,0)
root.width=1280 root.height=720
local grid=native("",0,25)
root.nodes={native("Store",0,0),grid}
g_ui.getRootWidget=function()return root end
for i=0,21 do grid.nodes[i+1]=native("",(i%5)*23,25+math.floor(i/5)*23) end
local added={}
function UI.createWidget(style,parent)
 assert(style=="Button" and parent==grid)
 local n=native("",46+#added*23,117)
 added[#added+1]=n
 return n
end
cell("Store shortcuts OFF")
assert(#added==2 and added[1].label=="D" and added[2].label=="B")
added[2]:onClick() assert(w.headline.label:find("Backpacks"))
added[1]:onClick() assert(w.headline.label:find("Overview"))
w.nav[9]:onClick() cell("Store shortcuts ON")
assert(added[1].dead and added[2].dead)
print("PASS: optional native shortcuts, unsupported client fallback and removal")
local pressed={}
for i,node in ipairs(grid.nodes) do
  node.tip="Control "..i
  function node:getTooltip()return self.tip end
  function node:onClick()pressed[#pressed+1]=self.tip end
end
grid.nodes[2].onClick=nil
grid.nodes[3].isEnabled=function()return false end
grid.nodes[4].tip=""
grid.nodes[21],grid.nodes[1]=grid.nodes[1],grid.nodes[21]
button("Game Interface")
assert(w.foot.label:find("19 of 22") and #pressed==0,w.foot.label)
assert(not find(w.cells,"2. Control 2 [native]").enabled)
assert(not find(w.cells,"3. Control 3 [native]").enabled)
assert(not find(w.cells,"4. Row 1, column 4 [native]").enabled)
grid.nodes[21].tip="Changed"
cell("1. Control 1")
assert(#pressed==0 and w.visible and w.foot.label:find("changed"))
w.nav[11]:onClick()
cell("1. Changed")
assert(not w.visible and #pressed==1 and pressed[1]=="Changed")
button("Game Interface")
w.nextPage:onClick()
cell("22. Control 22")
assert(not w.visible and #pressed==2 and pressed[2]=="Control 22")
root.nodes[1]:hide()
button("Game Interface")
assert(w.foot.label:find("No unique") and #pressed==2)
root.nodes[1]:show()
cell("Retry scan")
assert(w.foot.label:find("19 of 22") and #pressed==2)
print("PASS: 22 native buttons, visual order, paging, unavailable entries, changed identity and retry")
function g_game.getLocalPlayer()return {getName=function()return "Dashboard tester" end}end
function dofile(name)return loadFile(path..name)end
loadFile(path.."collections.lua")
w.nav[7]:onClick()
cell("Classic controls")
cell("Outfit guide")
cell("Druid")
cell("100 x demon dust")
saveSpell("27|100")
timers[1]()
assert(find(w.cells,"demon dust 73 left") and w.actionTitle.label:find("Druid"))
w.nav[7]:onClick()
cell("Classic controls")
cell("Quest log")
cell("New quest")
saveSpell("The portals\nVisit Lloyd\nFinish")
timers[1]()
cell("[ ] Visit Lloyd")
assert(find(w.cells,"[x] Visit Lloyd"))
w.nav[7]:onClick()
cell("Classic controls")
cell("Grizzly Adams")
cell("Task library")
cell("Search")
saveSpell("hydra")
timers[1]()
cell("hydra  650")
saveSpell("hydra|7|10|hydra")
timers[1]()
assert(find(w.cells,"hydra 7/10"))
print("PASS: dashboard journal navigation, quest steps, task search and editable outfit goals")
local scans=0
Collections18.readLog=function()scans=scans+1 return nil,"Open the game Quest Log" end
button("Read Quest Log") timers[1]() assert(scans==2)
button("Read Quest Log") timers[1]() assert(scans==2)
button("Read Quest Log") for i=1,35 do timers[1]() end
assert(scans==33)
assert(find(sidebar,"Bot Journal"))
print("PASS: Quest Log reader cancels and times out")
button("Quests") cell("Rookgaard") assert(w.actionTitle.label:find("Quests"))
button("Grizzly Tasks") cell("Level 80-129") cell("high class lizards  800")
assert(find(w.cells,"Boss: Fazzrah"))
cell("Mark done once") cell("Start tracking") cell("New round") cell("Reset to zero")
assert(find(w.cells,"[x] Done once"))
button("Bosses") cell("Level 80-129") cell("fazzrah") cell("Mark done once")
button("Bosses") cell("Done once") assert(find(w.cells,"[x] fazzrah"))
button("Outfit Materials") cell("Druid  0/6") cell("demon dust  27/100") cell("+10")
assert(find(w.cells,"demon dust  37/100"))
cell("demon dust  37/100") cell("Fill to goal")
assert(find(w.cells,"[x] demon dust  100/100"))
loadFile(path.."trade.lua")
button("Shop guide") cell("New buy   Create order") cell("Item ID  ") cell("2") cell("6") cell("8") cell("Apply")
cell("Target  ") cell("1") cell("0") cell("Apply") cell("Max per item  ") cell("5") cell("Apply") cell("Save order")
assert(storage.shop175.orders=="buy,268,10,5")
print("PASS: standard dashboard quest groups, history, outfit counts and NPC keypads")

rootWidth,rootHeight=1200,800
storage.dashboard191.large=true
button("Open Dashboard") w.nav[7]:onClick()
assert(w.cells[1].label=="  01    QUESTS" and w.cells[9].label=="  02    HUNTING" and w.cells[17].label=="  03    MATERIALS")
cell("Task history") assert(find(w.cells,"[x] high class lizards  800"))
w.nav[7]:onClick() cell("Outfit Materials") assert(find(w.cells,"Druid  1/6"))
print("PASS: three-column landing, history and outfit navigation")
local function visibleCell(label)
  for _,v in ipairs(w.cells)do if v.visible and v.label==label then return v end end
  error("Cannot see "..label.." on "..w.actionTitle.label)
end
local function press(label)visibleCell(label):onClick() end
button("Outfit Materials")
press("Afflicted  0/8")
assert(w.cells[1].label=="All outfits" and w.cells[9].label=="Missing only")
assert(w.cells[3].label=="CLOTH" and w.cells[11].label=="dubious piece of cloth  0/1")
w.nextPage:onClick()
assert(w.actionTitle.label:find("Afflicted") and w.actionTitle.label:find("2 / 2")) visibleCell("plague bell  0/1")
w.nextPage:onClick()
assert(w.actionTitle.label:find("Assassin") and w.actionTitle.label:find("1 / 3"))
w.nextPage:onClick() assert(w.actionTitle.label:find("2 / 3"))
press("All outfits") press("Assassin  0/16")
w.prevPage:onClick() assert(w.actionTitle.label:find("Afflicted"))
button("Grizzly Tasks")
assert(w.cells[1].label=="Level 6-49" and w.cells[9].label=="Level 50-79")
w.nextPage:onClick() assert(w.actionTitle.label:find("2 / 2"))
w.nextPage:onClick() assert(w.actionTitle.label:find("50%-79"))
press("Level 80-129") visibleCell("Fazzrah")
button("Quests") press("All") press("A Father's Burden")
press("Wiki guide") visibleCell("  PLACES") press("Checklist")
for name in pairs(QuestIndex1912)do assert(QuestWiki17[name],name) end
print("PASS: row-major controls, 3 outfit pages, task ranges and quest guide")
local bag={getName=function()return "Blue backpack"end,getContainerItem=function()return {getId=function()return 2869 end}end,getCapacity=function()return 20 end,getItemsCount=function()return 1 end,getItems=function()return {{getId=function()return 268 end,isContainer=function()return false end,isStackable=function()return true end,getCount=function()return 9 end,getName=function()return "Mana potion"end}}end}
g_game.getContainers=function()return {bag}end
loadFile(path.."organizer.lua")
button("Backpacks") press("Blue backpack  #2869") press("Potions") press("Mana potion #268") press("Save rule (1)") assert(storage.bags172.routes.Potions=="2869,268")
print("PASS: dashboard bag selection and item assignment")
local total,steps=0,0
for name,list in pairs(QuestWalk18)do
  assert(QuestIndex1912[name] and QuestWiki17[name])
  total=total+1
  local keys={}
  for _,step in ipairs(list)do
    assert(not keys[step[1]] and #step[2]<=26 and #step[3]<=26,name)
    keys[step[1]]=true steps=steps+1
  end
end
assert(total==366)
local function seek(label)
  for page=1,32 do
    for _,v in ipairs(w.cells)do
      if v.visible and v.label==label then return v end
    end
    w.nextPage:onClick()
  end
  error("Missing quest control "..label)
end
local rook=0
for name,spec in pairs(QuestIndex1912)do
  if spec[6] then
    assert(QuestWalk18[name] and QuestWalkArea19(name)~="Mainland",name)
    rook=rook+1
  end
end
assert(rook==25)
local routes=Collections18.library().p.routes1912
local k="Katana Quest"
button("Quests") press("Rookgaard") press(k) press("Walkthrough 0/13")
assert(not routes[k])
press("[ ] 1   Step") assert(routes[k].walk_prep and routes[k].started and not routes[k].m1)
w.nextPage:onClick() press("Use 4603 on the door.")
assert(routes[k].walk_lock and w.actionTitle.label:find("2 / 2"))
press("Checklist") press("Complete") press("Walkthrough 2/13") press("[x] 1   Step")
assert(routes[k].finished and not routes[k].walk_prep)
print("PASS: walkthroughs",total,steps)
button("Quests") press("Mainland guides") seek("Black Knight Quest"):onClick() press("Walkthrough 0/13")
assert(w.actionTitle.label:find("Mainland") and not routes["Black Knight Quest"])
for i=1,7 do press("[ ] "..i.."   Step") end
press("Jump to step 8") visibleCell("[ ] 8   Step")
press("Checklist") press("All quests") seek("+ Black Knight Quest")
button("Quests") press("Rookgaard") press("Brave New World") press("Walkthrough 0/3")
assert(w.actionTitle.label:find("Legacy") and not routes["Brave New World"])
button("Quests") press("Rookgaard") press("The Rookie Guard")
press("Walkthrough 0/46")
for i=1,6 do w.nextPage:onClick() end
visibleCell("[ ] 46   Step") press("Jump to step 1") visibleCell("[ ] 1   Step")
print("PASS: starter coverage, legacy labels, mainland filtering and resume")
assert(steps==2439)
local added,newSteps=0,0
for name,kind in pairs(QuestGuide22)do
  local list=QuestWalk18[name]
  assert(#list>0 and #kind>0,name)
  added=added+1 newSteps=newSteps+#list
  for _,v in ipairs(list)do
    assert(#v[2]>0 and #v[3]>0 and (not v[4] or (list[1][4] and #v[4]<=17)),name)
  end
end
assert(added==303 and steps-newSteps==884)
for _,pair in ipairs({{"Endgame","The Pits of Inferno"},{"Events","Bewitched"},{"World changes","Awash World Change"},
  {"Outfits","Afflicted Outfits Quest"},{"Quest groups","Friends and Traders"},{"Reference","Serpentine Tower Quest"},
  {"Origins","Forgotten Knowledge"},{"Routes","A Father's Burden"}})do
  button("Quests") press(pair[1]) seek(pair[2]):onClick()
  local list=QuestWalk18[pair[2]]
  press("Steps 0/"..#list)
  assert(not routes[pair[2]])
  visibleCell(list[1][2])
end
button("Quests") press("Endgame") seek("The Pits of Inferno"):onClick()
press("Resume step 1") press("[ ] 1   Prepare") press("Checklist") press("Resume step 2")
visibleCell("[ ] 2   Step")
assert(routes["The Pits of Inferno"].walk_c01 and not routes["The Pits of Inferno"].finished)
print("PASS: catalog filters, untouched older step count and local resume")
local function testChapters(name,count)
  button("Quests") press("Mainland guides")
  seek(name):onClick() press("Chapters")
  local visited=0
  for i,v in ipairs(QuestWalk18[name])do
    if v[4] then
      press(i..". "..v[4])
      visibleCell("[ ] "..i.."   "..v[4])
      visibleCell(v[2])
      assert(not routes[name])
      press("Chapters")
      visited=visited+1
    end
  end
  assert(visited==count)
end
testChapters("The Ice Islands",12)
testChapters("Barbarian Arena Quest",4)
press("30. Warlord") press("Webster")
assert(routes["Barbarian Arena Quest"].walk_w1 and not routes["Barbarian Arena Quest"].finished)
press("Chapters") press("30. Warlord") visibleCell("[x] 31   Step")
button("Quests") press("Walkthroughs") seek("Battle Axe Quest")
print("PASS: chapter jumps, unchanged progress on read, per-boss checks and guide directory")
local function accessMenu()
  button("Quests") press("Access chains")
  assert(w.foot.label:find("Origins"))
end
local accessible=0
for _,chain in ipairs(QuestAccess21)do
  local name,short=chain[1],chain[2]
  accessMenu() press(short.." chapters")
  for j,v in ipairs(QuestWalk18[name])do
    if v[4] then
      press(j..". "..v[4])
      visibleCell("[ ] "..j.."   "..v[4])
      visibleCell(v[2])
      assert(not routes[name])
      accessible=accessible+1
      press("Chapters")
    end
  end
end
assert(accessible==55)
accessMenu() w.cells[18]:onClick()
assert(w.actionTitle.label:find("Efreet"))
press("Green side. Standard")
accessMenu() press("Step 2 of 25")
assert(w.actionTitle.label:find("Efreet"))
accessMenu() press("Step 1 of 25")
assert(w.actionTitle.label:find("Marid") and not routes[QuestAccess21[2][1]])
accessMenu() press("Step 1 of 97")
for i=1,7 do press(QuestWalk18["The Explorer Society"][i][2]) end
accessMenu() press("Step 8 of 97") visibleCell("[ ] 8   Step")
accessMenu() w.sizing:onClick()
press("Explorer Society chapters") w.nextPage:onClick()
local list=QuestWalk18["The Explorer Society"]
for i,v in ipairs(list)do
  if v[4]=="Astral portals" then
    press(i..". "..v[4])
    visibleCell("[ ] "..i.." "..v[2])
    assert(not routes["The Explorer Society"]["walk_"..v[1]])
  end
end
print("PASS: 55 access chapters, two-column navigation, independent factions and resume")

-- Exercise both layouts with real titles, including the last page of long groups.
local seen=0
for width=2,3 do
  if width==3 then w.sizing:onClick() end
  for name,kind in pairs(QuestGuide22) do
    local old=routes[name]
    local list=QuestWalk18[name]
    button("Quests") seek(kind):onClick()
    seek((old and old.started and "+ " or "")..name):onClick()
    if list[1][4] then
      press("Chapters")
      for j,v in ipairs(list)do
        if v[4] then
          seek(j..". "..v[4]):onClick()
          visibleCell(v[3])
          if width==3 then visibleCell(v[2]) end
          if width==2 then press("Checklist") end
          press("Chapters")
          seen=seen+1
        end
      end
      press("Walkthrough")
    else
      press("Steps 0/"..#list)
    end
    for j,v in ipairs(list)do
      if j>1 and (j-1)%7==0 then w.nextPage:onClick() end
      visibleCell(v[3])
      if width==3 then visibleCell(v[2]) end
    end
    assert(routes[name]==old,name)
  end
end
assert(seen==326)
print("PASS: all 303 new guides and 163 chapter links in two and three columns")
for layout=1,2 do
 button("Quests") press("Endgame") seek("+ The Pits of Inferno"):onClick()
 press("Detailed guide")
 press("Resume section "..layout)
 press("[ ] Mark read")
 press("Contents")
 press("Resume section "..(layout+1))
 press("Contents") press("Back to quest")
 assert(routes["The Pits of Inferno"].walk_c01 and not routes["The Pits of Inferno"].finished)
 button("Quests") seek("Other Tibia guides"):onClick() press("Banner's Return")
 press("Resume section 1") press("Contents") press("Back to quest") press("Groups")
 rootWidget={getId=function()return "questlogwindow"end,getChildren=function()return {
  {getText=function()return "Test Origins Hunt (completed)"end},
  {getText=function()return "Blood Brothers (completed)"end}} end}
 g_ui.getRootWidget=function()return rootWidget end
 seek("Review log gaps"):onClick() visibleCell("test origins hunt") press("Scan again") press("Groups")
 assert(not routes["Test Origins Hunt"])
 w.sizing:onClick()
end
print("PASS: guide layouts, progress, alternate guides and log review")
button("Quests") seek("Origins access"):onClick() press("Origins")
seek("Blood Brothers"):onClick() press("Origins route")
assert(w.actionTitle.label:find("Origins route"))
press("Contents") press("Back to quest")
print("PASS: Origins route")

-- Native reader wiring after the classic fallback exercises above.
local atlas={}
local origWidget=UI.createWidget
function UI.createWidget(kind,parent)
  if not kind:match("^Atlas") then return origWidget(kind,parent) end
  local v=widget()
  v.kind=kind
  v.width,v.height=0,0
  v.setBackgroundColor=function(self,x) self.bg=x end
  v.setMarginLeft=function(self,x) self.x=x end
  v.setMarginTop=function(self,y) self.y=y end
  v.setImageSource=function(self,x) self.img=x end
  v.raise=function()end
  atlas[#atlas+1]=v
  return v
end
local function atlasButton(title)
  for _,v in ipairs(atlas) do
    if v.visible and v.label==title and v.onClick then return v end
  end
  error("Missing "..title.." "..w.foot.label)
end
rootWidget.getWidth=function()return 1300 end
rootWidget.getHeight=function()return 850 end
HuntClassView("Knight")
button("Open Dashboard")
if w.width<790 then w.sizing:onClick() end
w.nav[1]:onClick()
cell("Quest journal")
atlasButton("Focus"):onClick()
atlasButton("Browse"):onClick()
w.sizing:onClick()
atlasButton("Classic"):onClick()
seek("Origins"):onClick()
button("Quests")
atlasButton("Dashboard"):onClick()
assert(w.headline.label:find("Overview"))
print("PASS: overview to reader, focus, resize, classic quest tools and dashboard return")
if w.width<790 then w.sizing:onClick() end
w.menuTitle:onClick()
assert(w.menuTitle.width==56 and not w.sessionFrame.visible and w.nav[1].label=="Ove")
w.dismiss:onClick() button("Open Dashboard") assert(w.menuTitle.width==56)
w.menuTitle:onClick() assert(w.menuTitle.width==205 and w.sessionFrame.visible)
cell("Edit favorites") cell("[x] Bosses") cell("[ ] Inventory") cell("Done")
w.dismiss:onClick() button("Open Dashboard")
cell("Inventory") assert(w.headline.label:find("Inventory"))
w.nav[1]:onClick()
cell("Edit favorites") cell("Reset favorites") cell("Done")
g_game.getLocalPlayer=function()return {getName=function()return "Scout" end,
  getLevel=function()return 87 end,getLevelPercent=function()return 42 end} end
g_game.getAttackingCreature=function()return {getName=function()return "Rat" end,
  getHealthPercent=function()return 29 end} end
w.xpTrack.width=300
Combat15={reason=function()return "Cooldown" end}
Combat15.lockRemaining=function()return 1200 end
for _,class in ipairs({"Knight","Rookstayer","Paladin","Druid","Sorcerer"}) do
  HuntClassView(class) button("Open Dashboard") timers[1]()
  assert(w.headline.label:find(class) and w.healthTitle.label:find("Level 87"))
  assert(w.xpFill.width==126 and w.xpValue.label=="42%")
  assert(find(w.cells,"Rat   29%").visible and find(w.cells,"Attack lock   1.2 s").visible)
end
print("PASS: favorites, navigation, five vocations, target percentage, attack lock and level progress")
Inventory17={snapshot=function()return {items={[268]={name="Mana potion",total=2}}}end}
Supply17={low=function()return 3 end,dashboardStatus=function()return "Mana low" end}
button("Resupply dashboard")
assert(w.actionTitle.label:find("Resupply and depot") and find(w.cells,"Restock OFF").visible)
assert(find(w.cells,"2 / 10  LOW").visible)
w.sizing:onClick()
assert(find(w.cells,"Depot stop").visible)
w.sizing:onClick()
press("Orders and prices")
assert(w.actionTitle.label:find("NPC orders"))
press("Resupply and depot")
assert(w.actionTitle.label:find("Resupply and depot"))
print("PASS: resupply controls, thresholds, compact layout and merchant navigation")
-- Exercise the production module loader against the existing dashboard harness.
local originalMacro=macro
macro=function()return {} end
loadFile(path.."fieldkit.lua")
macro=originalMacro
assert(FieldKit and #FieldKit.list==11)
button("Field Kit")
assert(w.actionTitle.label:find("Field Kit"))
press("Loot values")
assert(w.actionTitle.label:find("Loot values"))
press("Field Kit")
assert(w.actionTitle.label:find("Field Kit"))
print("PASS: complete Field Kit installed and navigable")
press("Origins checks")
assert(w.actionTitle.label:find("Origins checks"))
press("Refresh")
press("Field Kit")
