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
    if id=="colA" or id=="colB" then w.body[id]={}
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
assert(w.visible and #w.nav==9 and #w.cells==16 and w.width==730 and not c and not t)
local function cell(name)find(w.cells,name):onClick()end
cell("Check window") assert(w.foot.label:find("730 x 504"))
cell("Start both") assert(c and t)
cell("Targeting ON") assert(c and not t)
w.stopHunt:onClick() assert(not c and not t and HuntPaused)
cell("Compact sidebar") assert(not header.visible)
button("Restore sidebar")assert(header.visible)
w.nav[2]:onClick() cell("Knight OFF")assert(clicks==1 and find(w.cells,"Knight ON"))
for i=1,9 do w.nav[i]:onClick() assert(not w.dead) end
w.nav[8]:onClick()
w.nextPage:onClick() assert(w.cells[1].label=="Metric 17")
w.sizing:onClick() assert(w.width==906 and w.height==592)
w.pos={x=200,y=99} w.dismiss:onClick() assert(not w.visible)
button("Open Dashboard")assert(w.pos.x==200 and w.pos.y==99)
cell("Compact sidebar")
w.width=180 timers[1]() assert(w.dead and header.visible)
rootWidth=620 rootHeight=480 button("Open Dashboard")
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
print("PASS: dashboard factory, layout limits, retries, nine pages, commands, paging, position, compact fallback")
