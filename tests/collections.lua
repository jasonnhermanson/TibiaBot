local char,clock,stock="Pally",5000,45
local buttons,save,report,receive,tick,note={}
storage={}
os.time=function() return clock end
function HuntSection()return function()end end
function setDefaultTab()end
function onTextMessage(fn)receive=fn end
function macro(_,fn)tick=fn end
local function widget()
  return {setText=function(_,s)note=s end}
end
UI={Label=widget,Button=function(n,fn)buttons[n]=fn return widget()end,
  MultilineEditorWindow=function(s,opts,fn)report=s save=fn end}
g_game={getLocalPlayer=function()return {getName=function()return char end}end}
Inventory17={refresh=function()end,snapshot=function()return {bags=1}end,
  count=function(id,k)assert(id==1234 and k=="bags")return stock end}
local old=dofile
function dofile(p)return old("client/cavebot_1.4"..p)end
dofile("/collections.lua")
dofile=old
local function click(n,data)
  save,report=nil,nil
  buttons[n]()
  if data then assert(save,n) save(data) end
  return report
end
local p=storage.collections18.pally
local c=Collections18
click("Edit Bestiary","mammoth|499|500\ntiger|500|500")
click("Grizzly tasks","snow|0|2|mammoth,winter wolf")
click("Skip done OFF")
assert(c.skip("Tiger") and not c.skip("rat"))
receive(1,"Loot of a mammoth: nothing")
receive(1,"Loot of an orc: money")
receive(1,"Loot of the Beast: nothing")
receive(1,"You see a mammoth.")
assert(p.kills.orc==1 and p.kills["the beast"]==1 and p.tasks.snow.seen==1)
assert(click("Bestiary report"):find("verify") and not c.skip("mammoth"))
click("Confirm progress","book|mammoth|500|500\ninvalid")
assert(p.book.mammoth.done==499)
click("Confirm progress","book|mammoth|500|500")
assert(p.book.mammoth.seen==0 and not c.skip("mammoth"))
click("Confirm progress","task|snow|2|2")
assert(c.skip("mammoth"))
click("Outfit materials","a|1234|40|10|mammoth\nb|1234|30|0|tiger")
assert(c.protect(1234) and not c.skip("mammoth"))
assert(click("Material report"):find("combined shortage 15"))
assert(click("Suggest hunts"):find("Laguna Islands"))
stock=60
click("Suggest hunts")
assert(not report)
click("Outfit materials","a|1234|40|40|mammoth")
assert(not c.protect(1234) and c.skip("mammoth"))
click("Edit bosses","lloyd|1|3|60")
click("My hunt spots","mine|lloyd,orc")
receive(1,"Loot of Lloyd: token")
assert(click("Boss report"):find("1h 0m left"))
click("Set boss timer","lloyd|1")
clock=clock+61
assert(click("Boss report"):find("timer elapsed"))
assert(click("Suggest hunts"):find("My spot %- mine"))
local function w(s,k,id)
  return {getText=function()return s end,getId=function()return id end,getChildren=function()return k end}
end
g_ui={getRootWidget=function()return w("",{w("rat 2/5"),w("",{w("orc"),w("5/5")}),w("bad... 2/2"),w("fly 1/2"),w("fly 2/2")},"bestiaryTracker")end}
local draft=click("Read tracker")
assert(draft=="book|orc|5|5\nbook|rat|2|5" and not p.book.orc)
save(draft)
assert(c.skip("orc") and c.skip("tiger"))
click("New session")
assert(click("Kill log"):find("0 / 1  orc"))
click("Edit Bestiary")
char="Knight"
save("rat|0|1")
tick()
assert(not c.skip("orc") and p.book.orc and not storage.collections18.knight.book.rat)
char="Pally"
tick()
assert(not c.skip("orc") and p.book.orc)
print("PASS: observations, tracker drafts, tasks, filters, shared stock, cooldowns, recommendations and character switch")
