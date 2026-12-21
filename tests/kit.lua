local base=arg[1] or "client/cavebot_1.4"
local load=dofile
function dofile(path) return load(base..path) end
local who="Alice"
local me={getName=function()return who end}
g_game={getLocalPlayer=function()return me end}
storage={} now=1000
local ticks,buttons={},{}
function setDefaultTab()end
function macro(ms,a,b)
  if b then buttons[a]=b else ticks[#ticks+1]=a end
  return {isOn=function()return false end}
end
UI={Label=function()return {setText=function(self,s)self.text=s end,getText=function(self)return self.text end}end,
  Button=function(n,f)buttons[n]=f end,Separator=function()end}
dofile("/fieldkit.lua")
local F=FieldKit
local page={}
function OpenCards1914(n,r)
  assert(n==15)
  page={}
  r.draw(function(s,fn)page[type(s)=="function" and s() or s]=fn or true end,function()end)
end
function UI.MultilineEditorWindow(s,o,f)UI.save=f end
local d=F.data()
d.loot="55,50,2,sell,boots\n56,15,2,keep,stone"
d.floor=30
local it={getId=function()return 55 end,isStackable=function()return true end}
assert(not F.parseLoot("1,2,0,sell,x"))
F.open("Loot values") page["Filter OFF"]()
assert(not F.allowLoot(it,0) and F.allowLoot(it,2) and #d.rares==1 and F.price("boots")==50 and F.keep(56))
who="Bob" assert(F.allowLoot(it,0) and not F.keep(56)) who="Alice"
print("PASS: valuation and rare exemptions")
local role="Paladin"
dofile("/combat.lua")
local C=Combat15
C.className=function()return role end
function isInPz()return false end
local hp=95
function hppercent()return hp end
function me:getMana()return 900 end
function me:getMaxMana()return 1000 end
function me:getPosition()return {x=1,y=2,z=7}end
function me:getId()return 1 end
function me:isMonster()return false end
function me:isPlayer()return true end
local function creature(id,name,player,h)
  return {getName=function()return name end,isPlayer=function()return player end,isMonster=function()return not player end,
    getPosition=function()return {x=2,y=3,z=7} end,getHealthPercent=function()return h or 100 end,getId=function()return id end}
end
local mob=creature(2,"Dragon",false)
local specs={me,mob}
function getSpectators()return specs end
function g_game.getAttackingCreature()return mob end
local words={}
function say(s)words[#words+1]=s end
F.open("Spell builder") page["New spell"]() page["Words  exori"]() UI.save("exori con")
page["Enabled OFF"]() page["Save spell"]() page["Builder OFF"]() F.turn()
assert(words[1]=="exori con")
F.turn() assert(#words==1)
now=5000 hp=35 F.turn() assert(#words==1)
hp=95 who="Bob" F.turn() who="Alice" assert(not F.running())
print("PASS: builder edits, combat lock, HP and character change")
role="Druid"
local friend=creature(4,"Ally",true,55)
specs={me,mob,friend,creature(5,"Stranger",true,1)}
TargetBot={saySpell=function(s)say(s) C.heal() return true end}
F.open("Druid") page["Ally thresholds"]() UI.save("Ally,60") page["Ally healing OFF"]()
page["Preview target"]() assert(#words==1)
page["Druid OFF"]() F.turn()
assert(words[2]=='exura sio "Ally"')
now=5700 F.turn() assert(#words==2)
now=7000 specs={me,mob} F.turn() assert(words[3]=="exori gran frigo")
F.disarm()
print("PASS: Druid named ally priority, preview, cooldown and ice")
role="Sorcerer" now=10000
F.open(role) page["Monster elements"]() UI.save("Dragon,fire\nRat,hold")
page["Sorcerer OFF"]() F.turn() assert(words[4]=="exori gran flam")
now=13000 mob=creature(2,"Dragon",false,10) specs={me,mob}
F.turn()assert(words[5]=="exori flam")
now=16000 mob=creature(2,"Rat",false) specs={me,mob}
F.turn() assert(#words==5)
HuntPaused=true F.turn() assert(not F.running()) HuntPaused=false
print("PASS: Sorcerer mapping, finisher, exclusion, pause")
dofile("/collection/regions.lua")
local p={book={dragon={done=80,seen=7,goal=100},rat={done=20,seen=0,goal=20}},spots={mine={names={"dragon"}}}}
local lib={p=p,session={},clean=function(s)return s:lower()end,valid=function(n)return #n>0 end,commit=function()end}
Collections18={library=function()return lib end,skip=function()return false end}
assert(#F.bestRows(lib,"",true)>100)
local rows=F.bestRows(lib,"mine",false)
assert(#rows==1 and rows[1].left==20)
F.open("Bestiary planner") page["20 left  dragon"]() page["Confirm kills"]() UI.save("85,100")
assert(p.book.dragon.done==85 and p.book.dragon.seen==0)
print("PASS: regional search and confirmed progress")
local map=F.route({{action="goto",value="1,1,7"},{action="goto",value="44,2,7"},{action="goto",value="44,2,8"},{action="gotolabel",value="nowhere"}})
assert(map.floors==1 and map.distance==43 and #map.errors==2)
print("PASS: route gaps, floors and missing label")
dofile("/collection/index.lua")
dofile("/collection/field.lua")
Inventory17={snapshot=function()return {items={[268]={total=3}}}end}
F.open("Quest preparation") page["Search guides"]() UI.save("Vengoth")
page["Blood Brothers"]() page["Pin guide"]() page["Edit supplies"]() UI.save("268,6,Mana")
assert(page["Need 3"] and page["Unpin"] and not F.pack("1,0,x"))
F.open("Quest preparation") page["Pinned only"]() assert(page["1 guides"])
print("PASS: guide search, pins and inventory deficits")
local sec=1000
lib.clock=function()return sec end
p.bosses={dragon={minutes=10}} p.timers={}
F.open("Boss and daily timers") page["New daily"]() UI.save("Reward,1440")
page["Log completion"]() page["Start cooldown"]() page["Reminders OFF"]()
assert(d.daily.Reward.due==87400 and p.timers.dragon==1600)
sec=1600 F.remind() assert(F.message=="Ready: dragon")
F.message=nil F.remind() assert(not F.message)
assert(F.dueText(nil,nil)=="Clock unavailable")
print("PASS: daily scheduling, boss timers, deduplicated reminders")
local plan={["1"]={id=50,level=40,price=200},["2"]={id=50,level=1,price=200}}
local pieces,cost=F.compareGear(plan,{}, {bags=1,items={[50]={bags=1}}},25)
assert(cost==200 and pieces[1].wait==15 and pieces[2].state=="Missing")
InventorySlotFirst=1 InventorySlotLast=10
function getInventoryItem(n) if n==1 then return {getId=function()return 50 end} end end
F.open("Equipment planner") page["Capture empty slots"]()
assert(page.Equipped)
page.Head() UI.save("91,40,1500")
assert(d.gear.Sorcerer.sets[1]["1"].id==91)
print("PASS: gear snapshots, allocation, level and missing cost")
local history={{label="Drags",xp=250,net=100,ms=3600000},{label="drags",xp=50,net=400,ms=1800000,partial=true},
 {label="=x",xp=300,net=-10,ms=3600000,xpGap=true}}
local ranking=F.rank(history,1,0)
assert(ranking[1].rate==200 and ranking[2].rate==nil)
assert(F.rank(history,2,0)[1].rate==100 and #F.rank(history,1,91)==0)
assert(F.csv(history):find("'=x",1,true))
function SessionStats38()return history end
F.open("Hunt analytics") page["XP/h"]() assert(page["100 Profit/h"])
F.home() assert(#F.list==11 and page["Hunt analytics"])
print("PASS: duration-weighted rates, partial data, CSV and tool navigation")
HuntPaused=true F.open("Sorcerer") page["Sorcerer OFF"]() assert(not F.running())
HuntPaused=false F.open("Sorcerer") page["Sorcerer OFF"]() assert(F.running())
function isInPz()return true end
F.turn()assert(not F.running())
print("PASS: safe controller startup and PZ stop")
