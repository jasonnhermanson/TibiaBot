local base="client/cavebot_1.4"
local load=dofile
function dofile(path)return load(base..path)end
storage={}
local player="Pally"
g_game={getLocalPlayer=function()return {getName=function()return player end}end}
function setDefaultTab()end
function macro()end
function HuntSection()return function()end end
function importStyle(p)assert(io.open(base..p)):close()end
local loot
function onTextMessage(f)loot=f end
local nodes={}
local artEnabled=true
local function shown(style)
  for _,v in ipairs(nodes)do if v.style==style and v.visible and v.parent.visible then return v end end
end
function getSpectators()
  return {{isMonster=function()return true end,getName=function()return "Hydra" end,getOutfit=function()return {type=121} end}}
end
local function widget(style,parent)
  local v={style=style,parent=parent,captionText="",visible=true}
  nodes[#nodes+1]=v
  for _,prop in ipairs({"Width","Height","MarginLeft","MarginTop","Color","BackgroundColor","Tooltip"})do
    v["set"..prop]=function(self,n)self[prop]=n end
    v["get"..prop]=function(self)return self[prop]or 0 end
  end
  function v:setText(t) self.captionText=t if self.onTextChange then self.onTextChange() end end
  function v:getText()return self.captionText end
  function v:show()self.visible=true end
  function v:hide()self.visible=false end
  function v:raise()end
  function v:destroy()self.dead=true end
  function v:setImageSource(path)self.source=path end
  function v:setImageClip(clip)
    if not artEnabled then error("unsupported") end
    self.clip=clip
  end
  function v:setItemId(id)self.itemId=id end
  function v:setOutfit(o)self.look=o.type end
  if style=="JournalCard" then
    v.caption=widget("caption",v) v.state=widget("state",v) v.count=widget("count",v)
    v.meter={fill=widget("fill",v)}
  end
  return v
end
UI={Label=function()return widget("Label")end,Button=function()return widget("Button")end,createWidget=widget}
Inventory17={snapshot=function()return {bags=1}end,count=function()return 0 end,refresh=function()end}
dofile("/collections.lua")
dofile("/dashboard/journal.lua")
local window=widget("Window")
window:setWidth(700)window:setHeight(750)
window.foot=widget("foot")
local back=0
local s=Journal1912(window,function()back=back+1 end)
local function click(label)
  for _,v in ipairs(nodes)do
    if v.visible and v.onClick and (v.captionText==label or (v.style=="JournalCard" and v.caption:getText()==label)) then
      v.onClick() assert(back==0,"Panel failed: "..label) return
    end
  end
  error("No "..label.." on "..s.tab.." / "..window.foot:getText())
end
local function input(index,str)
  local i=0
  for _,v in ipairs(nodes)do
    if v.style=="JournalInput" then
      if i==index then assert(v.visible) v:setText(str) return end
      i=i+1
    end
  end
  error("Missing input")
end
s.open()
local p=storage.collections18.pally
assert(s.visible and #s.list==366 and not next(p.quests) and not next(p.routes1912))
input(0,"Forgotten Knowledge")
click("Start") assert(p.routes1912["Forgotten Knowledge"].started)
click("Details") assert(#s.list>12)
assert(shown("JournalPicture").source=="/bot/cavebot_1.4/dashboard/journal.png")
input(0,"Zyrtarch") assert(shown("JournalPicture").clip.x==999)
artEnabled=false
input(0,"Halls of Hope") assert(shown("JournalInk"))
artEnabled=true
input(0,"Zyrtarch") assert(not shown("JournalInk"))
input(0,"Halls of Hope") click("Check") assert(p.routes1912["Forgotten Knowledge"].m1)
click("Return")
input(0,"forgotten knowledge")
click("Pause") assert(not p.routes1912["Forgotten Knowledge"].started)
click("Details") click("Complete") assert(p.routes1912["Forgotten Knowledge"].finished)
click("Reopen")
click("Quests") click("+ New") input(1,"My trip") input(2,"Meet Lloyd") click("Create")
assert(p.quests["My trip"][1].label=="Meet Lloyd")
click("Grizzly") input(0,"hydra") input(1,"10") input(2,"20") s.refresh() click("Track")
assert(p.tasks.hydra.done==10)
loot(1,"Loot of a hydra: nothing") s.refresh() assert(s.row.count=="~11 / 20")
click("Bestiary") input(0,"hydra") input(1,"1") input(2,"500") click("Track")
assert(p.book.hydra.goal==500 and shown("JournalCreature").look==121)
click("Bossiary") assert(#s.list==319) input(0,"Lloyd") input(2,"5") input(3,"60") click("Track")
assert(p.bosses.lloyd.minutes==60)
click("Outfits") input(0,"Druid") click("Materials") input(0,"demon dust")
input(1,"17") input(2,"100") input(3,"5021") click("Save")
assert(p.items["druid fur demon dust|5021"].banked==17)
click("Stash") assert(shown("JournalItem").itemId==5021) input(1,"30") click("Save") assert(p.stashCounts["5021"]==30)
input(1,"35") p.stashCounts["5021"]=40 s.refresh() click("Save") assert(p.stashCounts["5021"]==40)
click("Rewards") assert(#s.list==84) input(1,"1")click("Save")assert(next(p.ap1912))
click("Hunts") click("Refresh")
click("Quests")
window:setWidth(540)window:setHeight(430)
s.refresh() s.turn(1) assert(s.page==2)
player="Knight" s.refresh() assert(s.page==1 and s.owner=="knight")
assert(not next(storage.collections18.knight.routes1912))
assert(not window.foot:getText():find("unavailable"))
print("PASS: full journal, custom quest, portal checks, task estimates, inputs, boss cooldowns, stash, isolation")
window:setWidth(700) window:setHeight(750)
s.refresh()
click("Quests")click("Rookgaard")
for _,tile in ipairs(s.list)do assert(tile.name and tile.info) end
assert(s.row.rook and s.filter==5)
click("Quests") input(0,"Forgotten Knowledge") click("Details")
input(0,"Heavy Old Tome")
input(1,"2") input(2,"5") input(3,"4501") click("Save")
assert(storage.collections18.knight.items["forgotten knowledge heavy old tome|4501"].banked==2)
click("Outfits") input(0,"Glooth Engineer") click("Materials") assert(s.row.name=="Elizabeth")
click("Quests") click("Rookgaard")
assert(not next(storage.collections18.knight.quests))
click("Quests") input(0,"Doublet Quest") click("Details") input(0,"North of Tom") click("Check")
assert(storage.collections18.knight.routes1912["Doublet Quest"].walk_stable)
click("Undo") assert(not storage.collections18.knight.routes1912["Doublet Quest"].walk_stable)
click("Quests")
print("PASS: Rookgaard filter, quest item tracking and Origins outfit override")
storage.combat15={slot=6}
s.open(8)
assert(s.visible and s.tab==8 and s.row.name=="Rookgaard" and #s.list>10)
assert(window.foot:getText():find("Browsing only"))
click("Creatures") input(0,"wolf") click("View goal")
assert(s.tab==2 and s.row.name=="Wolf")
input(2,"50") click("Track") click("Hunts")
assert(s.row.name=="Rookgaard" and s.row.state=="Matched" and s.row.info:find("wolf"))
click("Refresh") click("All places") assert(s.row.state=="Matched")
click("Grizzly") input(0,"crocodile") click("Track")
assert(storage.collections18.knight.tasks.crocodile.goal==300)
click("Hunts") input(0,"Laguna Islands") assert(s.row.info:find("crocodile"))
dofile("/trade.lua")
s.open(9) assert(s.visible and s.row.name=="Shop settings")
input(1,"500") input(2,"Eryn") click("Save") assert(storage.shop175.budget==500)
click("New buy") input(1,"268") input(2,"10") input(3,"50") click("Save order")
assert(storage.shop175.orders=="buy,268,10,50")
click("New sell") input(1,"268") input(2,"5") input(3,"40") click("Save order")
assert(storage.shop175.orders=="buy,268,10,50" and s.notice)
click("Buy #268") click("Remove") assert(storage.shop175.orders=="")
s.open(10,{title="Preview buy",lines={"Total 100","buy 2 x 268 potion @ 50 = 100"}})
assert(s.row.name=="Total 100" and #s.list==2)
click("Item 268") assert(s.row.itemId==268)
print("PASS: direct Hunts, Rookgaard, Grizzly preset, NPC order forms and report cards")
-- Native Quest Log screenshot, including a contradictory footer.
local function node(text,children,id,visible,class)
  return {getText=function()return text end,getId=function()return id end,
    getClassName=function()return class or "Label" end,isVisible=function()return visible~=false end,
    getChildren=function()return children or {} end}
end
local native={}
for text in ([[
Adventurers Guild (completed)
Bigfoot's Burden
Children of the Revolution (completed)
Cults of Tibia
Dangerous Depths (completed)
Dawnport
Ferumbras' Ascendant
Forgotten Knowledge
Friends and Traders (completed)
Grave Danger
In Service of Yalahar
Killing in the Name of...
Oramond (completed)
Outfit and Addon Quests
The Ape City (completed)
The Djinn War - Efreet Faction (completed)
The Djinn War - Marid Faction (completed)
The Explorer Society
The Hidden City of Beregar
The Ice Islands Quest
The Inquisition
The Liquid Black Quest
The New Frontier
The Shattered Isles
The Thieves Guild
The Travelling Trader Quest (completed)
The Ultimate Challenges
The White Raven Monastery
Threatened Dreams
Tibia Tales
Quests completed: 0
]]):gmatch("[^\n]+")do native[#native+1]=node(text) end
native[#native+1]=node("Forgotten Knowledge (completed)",nil,nil,false)
native[#native+1]=node("Dawnport (completed)",nil,nil,true,"TextEdit")
local root=node("",{node("Quest Tracker",{node("Tibia Tales (completed)")})})
g_ui={getRootWidget=function()return root end}
assert(not Collections18.readLog())
root=node("",{root,node("Quest Log",native,"questLogWindow",true,"MainWindow")})
local data=assert(Collections18.readLog())
assert(#data==30 and data.done==9,#data.." rows / "..data.done.." complete")
local routes=storage.collections18.knight.routes1912
local old=routes["Forgotten Knowledge"]
s.open(11,data)
assert(s.visible and s.row.name=="Quest Log" and not routes["Adventurers Guild"])
click("Apply done")
assert(routes["Oramond (Quest)"].finished and not routes["Dawnport Quest"])
assert(routes["Forgotten Knowledge"]==old and not old.finished)
input(0,"Dawnport") click("Track") assert(routes["Dawnport Quest"].started)
click("Details") assert(s.parent=="Dawnport Quest")
native[#native+1]=node("Oramond")
assert( (#Collections18.readLog())==29 )
s.open(11,data) player="Pally" click("Apply done")
assert(not p.routes1912["Oramond (Quest)"])
print("PASS: 30 Quest Log rows, 9 completed, hidden/conflict guards and character switch")
