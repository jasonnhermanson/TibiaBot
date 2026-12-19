local root="client/cavebot_1.4/"
local buttons,ticks={},{}
local input,report,status
storage={} now=10000
function macro(ms,cb)ticks[ms]=cb end
function setDefaultTab()end
function HuntSection()return function()end end
UI={Button=function(k,f) buttons[k]=f end,Separator=function()end,
  Label=function(t)
    local w={setText=function(self,v)self.text=v end}
    if t=="No trade queued" then status=w end
    return w
  end,
  MultilineEditorWindow=function(s,_,cb) report=s if input then cb(input) input=nil end end}
local function click(name,value)input=value buttons[name]()end
local function run(n)for i=1,n do now=now+250 ticks[250]() end end
local function item(id,n)
  return {id=id,n=n,getId=function(self)return self.id end,getCount=function(self)return self.n end,
    isStackable=function()return id~=90 end,isContainer=function()return false end}
end
local gear={}
InventorySlotFirst=1 InventorySlotLast=10
function getInventoryItem(slot)return gear[slot] end
local money=item(88,170)
local pots=item(268,20)
local bag={getName=function()return "Backpack" end,getItems=function()return {pots,money,item(90,1),item(91,30)} end}
local windows={bag}
local walking,combat,aim=false,false,false
local p={x=10,y=10,z=7}
local me={getPosition=function()return p end,getFreeCapacity=function()return 1000 end}
local merchant={getPosition=function()return {x=9,y=11,z=7}end,getName=function()return "Eryn" end,isNpc=function()return true end}
function getSpectators()return {merchant}end
g_game={getLocalPlayer=function()return me end,getContainers=function()return windows end,getAttackingCreature=function()return combat end}
local rows={{action="label",value="TBHunt"},{action="restock",value="check"},{action="gotolabel",value="TBHunt"},
 {action="label",value="TBShop"},{action="restock",value="buy"},{action="gotolabel",value="TBHunt"}}
local jumps=0
CaveBot={isOn=function()return walking end,actionList={getChildren=function()return rows end},delay=function()end,
 gotoLabel=function(l)assert(l=="TBShop")jumps=jumps+1 return true end}
TargetBot={isOn=function()return aim end}
local open,price,fail=true,5,false
local buys,sales={},{}
NPC={isTrading=function()return open end,closeTrade=function()open=false end,
 getBuyItems=function()return {{id=268,price=price,name="Mana"}} end,
 getSellItems=function()return {{id=88,price=9},{id=90,price=50},{id=91,price=5},{id=268,price=100}} end,
 getSellQuantity=function(id)return id==88 and money.n or 30 end,
 buy=function(id,n,ignore,pack)
   assert(id==268 and not ignore and not pack and n>0 and n<=100)
   buys[#buys+1]=n
   if fail=="partial" then pots.n=pots.n+1 elseif not fail then pots.n=pots.n+n end
 end,
 sell=function(id,n,ignore)assert(id==88 and ignore) sales[#sales+1]=n money.n=money.n-n end,
 say=function(s)if s=="trade" then open=true else assert(s=="hi") end end}
for _,name in ipairs({"inventory","organizer","stash_fast","supplies","trade"}) do dofile(root..name..".lua")end
click("Protected IDs","91")
click("Shop orders","sell,88,35,9\nsell,90,0,1\nsell,91,1,1\nsell,268,0,1")
click("Preview sell") assert(report:find("sell 135") and report:find("protected") and #sales==0)
click("Confirm / Stop") run(6) assert(#sales==2 and money.n==35)
money.n=80 click("Preview sell") click("Protected IDs","88 91") click("Confirm / Stop") run(2)
assert(#sales==2 and status.text=="Sale blocked",status.text)
click("Protected IDs","91")
click("Preview sell") run(121) click("Confirm / Stop") run(2) assert(#sales==2)
click("Shop orders","buy,268,250,5\nsell,88,0,5")
local saved=storage.shop175.orders
for _,bad in ipairs({"buy,268,0,5","sell,88,-1,5","buy,100,100,1\nsell,100,0,9","bad"})do
 click("Shop orders",bad) assert(saved==storage.shop175.orders)
end
click("Preview buy") assert(status.text=="Over budget")
click("Spend limit","1500")
click("Preview buy") price=6 click("Confirm / Stop") run(2) assert(#buys==0 and status.text=="Offer changed")
price=5 click("Preview buy") click("Confirm / Stop") run(8)
assert(pots.n==250 and #buys==3 and buys[3]==30)
pots.n=1 fail=true click("Preview buy") click("Confirm / Stop") run(16)
assert(#buys==4 and status.text=="Check inventory",status.text)
fail=false click("Preview buy") click("Confirm / Stop") windows={} run(1)
assert(#buys==4)
windows={bag} click("Preview buy") click("Confirm / Stop") combat=true run(1)
assert(#buys==4 and status.text=="In combat")
combat=false open=false click("Merchant name","Eryn")
click("Edit limits","268,70,20")
local step=Shop175.waypoint
click("Check route") assert(report:find("Waypoint order OK") and report:find("low 70"))
assert(step("check")=="pause")
click("Restock OFF") assert(status.text=="Ready for route",status.text)
click("Auto pause on/off") assert(not Supply17.pauseArmed())
walking=true pots.n=71
assert(step("check")==true and jumps==0)
pots.n=70 assert(step("check")==true and jumps==1)
assert(step("buy")=="retry") run(3)
assert(step("buy")=="retry" and open) run(2)
assert(step("buy")=="retry") run(5)
assert(step("buy")==true and not open and pots.n==250 and #sales==2)
pots.n=1 assert(step("check"))
step("buy") run(3) step("buy") run(2)
assert(step("buy")=="pause" and status.text=="Over budget")
assert(#buys==6)
walking=false open=false click("Restock OFF") walking=true
rows[1].value="wrong" assert(step("check")=="pause")
walking=false open=true fail="partial" click("Preview buy") click("Confirm / Stop") run(6)
assert(#buys==7 and status.text=="Check inventory" and not Shop175.busy())
fail=false
click("Preview buy") click("Confirm / Stop") run(1)
click("Confirm / Stop") run(4)
assert(#buys==8 and not Shop175.busy())
click("Trade report") assert(report:find("Unconfirmed request"))
print("PASS: live price limits, protected stack sales, reserves, manual confirmation, NPC batches, route budget and stop conditions")
