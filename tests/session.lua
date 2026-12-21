local buttons,labels,edit,report,tick,receive={},{}
local who,xp,n,rev,bags="Pally",1000,100,1,1
local me={getName=function()return who end,getExperience=function()return xp end}
g_game={getLocalPlayer=function()if who then return me end end}
storage={}
now=0
function setDefaultTab()end
function HuntSection()return function()end end
function macro(ms,f)assert(ms==1000)tick=f end
function onTextMessage(f)receive=f end
UI={Button=function(k,f)buttons[k]=f end,Label=function(k)
  return {setText=function(_,s)labels[k]=s end}
end,MultilineEditorWindow=function(text,opts,cb)report,edit=text,cb end}
local function snapshot()
  return {time=now,bags=bags,revision=rev,items={[123]={total=n}}}
end
Inventory17={inspect=snapshot,snapshot=snapshot}
local path="client/cavebot_1.4/session.lua"
dofile(path)
local function click(k,input)
  edit,report=nil,nil
  buttons[k]()
  if input then assert(edit,k) edit(input) end
  return report
end
local function advance(ms)now=now+ms tick()end
local function contains(str,s)assert(str and str:find(s,1,true),str or s)end
local p=storage.sessions19.pally
click("Supply prices","123|50")
click("Supply prices","1|3\nbad")
assert(p.costs["123"]==50 and not p.costs["1"])
click("Start session")
click("Name hunt","Laguna")
click("Supply prices")
assert(not edit)
receive(1,"Loot of a tortoise: 10 gold coins, 2 platinum coins, a turtle shell (premium loyalty bonus: 100.0%) (rarity bonus: 20%)")
receive(1,"Loot of an orc: nothing.")
receive(1,"A tortoise loses 1,100 hitpoints due to your attack.")
receive(1,"You deal 100 damage to a tortoise.")
receive(1,"An orc loses 999 hitpoints due to someone else's attack.")
receive(1,"You lose 85 hitpoints due to an attack by an orc.")
n,xp=98,1300
advance(10000)
local s=p.active
assert(s.kills==2 and s.out==1200 and s.taken==85 and s.targets.tortoise==1200 and s.species.orc==1)
local r=click("Live report")
contains(r,"Unpriced types 1")
contains(r,"Est. profit 110 gp")
contains(r,"(partial)")
assert(click("Price new drops")=="turtle shell|?")
edit("turtle shell|?")
assert(not p.prices["turtle shell"])
click("Price new drops","turtle shell|90")
assert(p.prices["gold coin"]==1 and p.prices["turtle shell"]==90)
click("Pause / resume")
xp,n=2000,20
advance(60000)
receive(1,"Loot of a rat: 500 gold coins")
click("Pause / resume")
xp=2300
advance(10000)
click("Finish + save")
local a=p.history[1]
assert(a.ms==20000 and a.net==200 and a.xp==600 and a.cost==100 and not a.partial and a.kills==2)
contains(a.report,"XP/h 108000")
contains(a.report,"DPS 60")
contains(a.report,"profit/h 36000")
click("Start session")
rev,n=2,1
advance(1000)
bags,n=0,0
advance(1000)
bags,n=1,100
advance(1000)
xp=2250
advance(7000)
assert(p.active.bagGap and not p.active.used["123"] and p.active.xp==-50)
click("Correct totals","10|30")
click("Finish + save")
assert(p.history[1].net==-20 and not p.history[1].partial)
contains(click("Compare last two"),"Est. profit/h  36000 | -7200 | -43200")
click("Choose hunts","2,1")
contains(click("View saved"),"+43200")
click("Choose hunts","1")
assert(click("View saved")==a.report)
click("Start session")
advance(1000)
click("Name hunt")
who="Knight"
edit("wrong")
tick()
assert(p.active.label=="Hunt 3" and not storage.sessions19.knight.active)
click("Start session")
advance(1000)
who=nil
advance(1000)
who="Pally"
advance(1000)
assert(p.active.ms==1000)
click("Pause / resume")
advance(30000)
assert(p.active.ms==1000 and p.active.interrupted)
click("Pause / resume")
advance(1000)
dofile(path)
advance(1000)
assert(p.active.ms==2000)
click("Finish + save")
for i=1,21 do click("Start session") click("Finish + save") end
assert(#p.history==20 and p.history[1].id==24)
who="Fresh"
xp=nil
onTextMessage=nil
dofile(path)
click("Start session")
advance(1000)
local missing=click("Live report")
contains(missing,"XP/h ?")
contains(missing,"Observed kills ?")
contains(missing,"Est. profit ?")
-- Exercise real inventory snapshots with two containers and a stack transfer.
who,xp="Integration",1000
function onTextMessage(f)receive=f end
local function container(name,count)
  local c={count=count,getName=function()return name end}
  function c:getItems()
    return {{getId=function()return 123 end,isStackable=function()return true end,getCount=function()return c.count end}}
  end
  return c
end
local bag,q=container("Backpack",50),container("Quiver",10)
local windows={bag,q}
g_game.getContainers=function()return windows end
dofile("client/cavebot_1.4/inventory.lua")
local scan=tick
dofile(path)
click("Supply prices","123|5")
click("Start session")
local function step()now=now+1000 scan() tick()end
bag.count,q.count=30,30
step()
q.count=26
step()
windows={bag}
step()
local live=click("Live report")
contains(live,"4 x ID 123 @ 5 = 20")
contains(live,"Bag coverage changed")
click("Finish + save")
windows={}
click("Start session")
step()
contains(click("Live report"),"Supplies ?")
print("PASS: XP, damage, pricing, inventory transfer, pauses, comparison, gaps, history, reload and isolation")
local rows,live,recording=SessionStats38()
assert(type(rows)=="table" and live and recording)
