-- Integrated organizer, deposit queue and journal with a simulated depot.
now=0 storage={}
local callbacks,buttons={},{}
local save,report
local char="Pally"
function setDefaultTab()end
function HuntSection()return function()end end
function macro(ms,fn)callbacks[ms]=fn end
function getBack()end
UI={Button=function(k,fn)buttons[k]=fn end,Label=function()return {setText=function()end}end,
 Separator=function()end,MultilineEditorWindow=function(s,opts,cb)report=s save=cb end}
local function stack(id,n)
 return {n=n,getId=function()return id end,isStackable=function()return true end,
 getCount=function(self)return self.n end,getPosition=function()return {x=65535,y=69,z=1}end}
end
local function bag(name,items)
 return {items=items,getItems=function(b)return b.items end,getName=function()return name end,getContainerItem=function()end}
end
local a,b,depot=bag("Backpack",{}),bag("Bag",{}),bag("Depot Locker",{stack(28750,1)})
local mode,moves="ok",0
g_game={getLocalPlayer=function()return {getName=function()return char end}end,
 getAttackingCreature=function()end,getContainers=function()return {a,b,depot}end,
 move=function(it,pos,n)
   assert(pos.y==69 and it:getId()==5021)
   moves=moves+1
   if mode=="refused" then return end
   it.n=it.n-n
   if mode=="relocated" then b.items={stack(5021,n)} end
 end}
local live=0
Inventory17={snapshot=function()return {bags=2}end,count=function()return live end,
 refresh=function()live=0 for _,bag in ipairs({a,b}) do for _,it in ipairs(bag.items) do
   if it:getId()==5021 then live=live+it.n end
 end end end}
local load=dofile
function dofile(p)return load("client/cavebot_1.4"..p)end
dofile("/collections.lua")
dofile("/organizer.lua")
dofile("/stash_fast.lua")
local function edit(key,v) buttons[key]() save(v) end
local function run(n)for i=1,n do now=now+250 callbacks[50]() end end
local start=buttons["Stash All / Stop"]
local function amount(name)return (storage.collections18[name or "pally"].stashCounts or {})["5021"] or 0 end
local function controls()
  local t={}
  Collections18.prepare()
  Collections18.dashboard(function(label,fn)t[type(label)=="function" and label() or label]=fn or true end)
  return t
end
edit("Outfit materials","assassin base demon dust|5021|10|0|demon\ndruid fur demon dust|5021|100|5|demon")
edit("Protected IDs","5019")
a.items={stack(5021,60),stack(5019,20),stack(237,40),stack(35901,60)}
Inventory17.refresh()
edit("Deposit rules","5021,10,stash")
assert(Bags172.protected(5021) and not StashSaleAllowed(5021))
buttons["Preview deposits"]() assert(moves==0 and amount()==0)
start() run(1) assert(moves==1 and amount()==0)
run(5) assert(amount()==50 and live==10 and moves==1)
buttons["Material report"]()
assert(report:find("combined shortage 45") and report:find("stash est. 40"))
assert(not StashSaleAllowed(5021))
controls()["Outfit guide"]() controls().Druid()
assert(controls()["demon dust 45 left"])
edit("Deposit rules","")
mode="refused" start() run(6) assert(amount()==50)
mode="relocated" start() run(4) assert(amount()==50)
b.items={} a.items={stack(5021,55)}
mode="ok" start() run(4)
assert(amount()==105 and controls()["demon dust ready ~"])
buttons["Edit stash totals"]() assert(report:find("5021|105",1,true))
save("5021|40\nbad") assert(amount()==105)
edit("Edit stash totals","5021|40") assert(amount()==40 and controls()["demon dust 65 left"])
a.items={stack(5021,7)}
buttons["Edit stash totals"]()
start() run(4) save("5021|1") assert(amount()==47)
a.items={stack(5021,5)}
start() run(1) char="Knight" run(2)
assert(amount()==47 and amount("knight")==0 and not StashBusy172())
char="Pally"
edit("Edit stash totals","5021|0") assert(amount()==0)
print("PASS: outfit stash transfer, reserve, shared allocations, protections, rejected moves, correction and isolation")
Collections18.resetView()
local function panel(id,children,it)
 return {getId=function()return id end,isVisible=function()return true end,
   getChildren=function()return children end,getItem=function()return it end}
end
local stash=panel("supplyStashWindow",{panel("",{},stack(5021,88)),panel("",{},stack(50,5)),panel("",{},stack(50,2))})
local root=panel("root",{stash,panel("outside",{},stack(5021,700))})
g_ui={getRootWidget=function()return root end}
controls()["Read stash"]()
assert(report=="5021|88" and amount()==0)
save(report) assert(amount()==88)
controls()["Read stash"]() save(report) assert(amount()==88)
root=panel("root",{stash,stash})
report=nil controls()["Read stash"]() assert(report==nil and amount()==88)
print("PASS: reviewed stash import, duplicate rejection, idempotent totals and ambiguous windows")
