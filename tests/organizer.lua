now=0
storage={rpSets={["1"]={ammo=42,weapon=81}}}
local buttons,ticks={},{}
local report,edit,status
local function label(text)
 local w={text=text,getText=function(self)return self.text end,setText=function(self,v)self.text=v end}
 if text=="Preview first" then status=w end
 return w
end
UI={Label=label,Separator=function()end,Button=function(k,f)buttons[k]=f end,
 MultilineEditorWindow=function(s,_,f)report=s edit=f end}
function setDefaultTab()end
function macro(ms,f)ticks[ms]=f end
function getBack()end
local function item(id,n)
 return {getId=function()return id end,getCount=function()return n or 1 end,
  isStackable=function()return n~=nil end,isContainer=function()return false end,
  getPosition=function()return {x=65535,y=89,z=0}end}
end
local function bag(id,items,name)
 local b={id=id,items=items,cap=10}
 function b:getContainerItem()return item(id)end
 function b:getName()return name or "Backpack" end
 function b:getItems()return self.items end
 function b:getCapacity()return self.cap end
 function b:getItemsCount()return #self.items end
 function b:getSlotPosition(slot)return {x=65535,y=64+id,z=slot}end
 return b
end
local src=bag(1,{item(40,7),item(40,7),item(41,10),item(42,8),item(81),item(82),item(83,5)})
local dst=bag(2,{})
local ammo=bag(3,{})
local gear=bag(4,{})
local chest=bag(5,{item(28750)},"Depot")
local quiver=bag(6,{item(42,100)},"Quiver")
local bags={src,dst,ammo,gear,chest,quiver}
local moves,blocked,combat=0,false,false
g_game={getLocalPlayer=function()return {}end,getContainers=function()return bags end,
 getAttackingCreature=function()return combat end,
 move=function(it,pos,n)
  moves=moves+1
  if blocked then return end
  for _,b in ipairs(bags) do
   for i,t in ipairs(b.items) do
    if t==it then
     table.remove(b.items,i)
     if pos.y==89 then assert(it:getId()==83) return end
     local dest=bags[pos.y-64]
     assert(n==it:getCount() and dest~=quiver)
     table.insert(dest.items,it)
     return
    end
   end
  end
  error("missing")
 end}
local stage
UI.Container=function(cb)stage=cb return {setHeight=function()end}end
dofile("client/cavebot_1.4/organizer.lua")
dofile("client/cavebot_1.4/stash_fast.lua")
local function set(key,text)buttons[key]() edit(text)end
local preview,sort,stash=buttons["Preview bags"],buttons["Sort / Stop"],buttons["Stash All / Stop"]
local function run(n)for i=1,n do now=now+200 ticks[200]() ticks[50]() end end
set("Potions bag","2,40,41")
set("Ammo bag","3,42")
set("Equipment bag","4,81,82")
set("Protected IDs","41")
set("Protected IDs","41,bad")
assert(storage.bags172.locked=="41")
set("Products bag","2,83") assert(status.text=="Bag ID reused")
set("Products bag","7,40") assert(status.text=="Item reused 40")
assert(Bags172.protected(81) and Bags172.protected(41) and Bags172.protected(42))
assert(not Bags172.protected(83))
buttons["Bag IDs"]()
assert(report:find("Backpack [1]",1,true) and report:find("41  [locked]",1,true))
assert(not report:find("Quiver") and not report:find("Depot"))
sort() run(1) assert(moves==0)
bags[7]=bag(2,{})
preview() assert(report:find("duplicate destination"))
bags[7]=nil dst.cap=0
preview() assert(report:find("no free slot"))
dst.cap=10
preview() assert(report:find("protected") and status.text=="4 stacks ready",status.text)
sort() bags[2]=nil run(1) assert(moves==0 and not Bags172.busy())
bags[2]=dst
preview() sort() combat=true run(1) assert(moves==0 and not Bags172.busy())
combat=false
preview() sort() dst.cap=0 run(1) assert(moves==0 and status.text=="Bag full")
dst.cap=10
preview() sort() src.items[1]=item(40,7) run(1) assert(moves==0 and status.text=="Stack changed")
preview() run(301) sort() run(1) assert(moves==0)
blocked=true preview() sort() run(13)
assert(moves==1 and status.text=="Move unconfirmed",status.text)
blocked=false
preview() sort() stash() assert(not StashBusy172())
run(10) assert(status.text=="Moved 4",status.text)
assert(#dst.items==2 and #ammo.items==1 and #gear.items==1 and #src.items==3 and #quiver.items==1)
stash() assert(StashBusy172()) run(5)
assert(#src.items==2 and #dst.items==2 and moves==6)
print("PASS: backpack preview, duplicate IDs, protected stash, changed stacks, combat, timeout and verified transfers")
local controls={}
Bags172.controls(function(label,click)controls[#controls+1]={label=label,click=click}end)
assert(#controls==13)
controls[3].click() assert(status.text=="Pick bag first")
controls[2].click() assert(controls[2].label():find("%[1%]"))
controls[2].click() assert(controls[2].label():find("%[2%]"))
bags[7]=bag(2,{})
controls[3].click() assert(status.text=="Duplicate bag ID")
bags[7]=nil
controls[3].click() edit("40,41,99")
assert(storage.bags172.routes.Potions=="2,40,41,99" and controls[3].label():find("3 IDs"))
controls[4].click() edit("42")
assert(status.text=="Bag ID reused")
bags[2]=nil
controls[3].click() assert(status.text=="Bag closed")
assert(moves==6)
print("PASS: destination picker, ID editor, duplicate, closed and reused bag guards")
bags[2]=dst
local function view()
  local rows={}
  Bags172.browser(function(label,cb)
    if type(label)=="function" then label=label() end
    rows[label]=cb or true
  end,function(msg)notice=msg end,3,function(label,accept)accept("526")end)
  return rows
end
Bags172.resetPicker()
view()["Backpack  #2"]() view().Potions()
view()["Add by ID"]() view()["Save rule (4)"]()
assert(storage.bags172.routes.Potions=="2,40,41,99,526")
view()["Backpack  #2"]() view().Potions()
bags[7]=bag(2,{})
assert(view()["Refresh bags"])
bags[7]=nil
bags[2]=nil
assert(view()["Refresh bags"] and moves==6)
print("PASS: open bag selection, rules, keypad and duplicate/closed destinations")
-- The same ID can have two distinct tiers. Only the rare instance gets
-- redirected, and manual locks take precedence over both destinations.
local owner="Alice"
g_game.getLocalPlayer=function()return {getName=function()return owner end,getFreeCapacity=function()return 59 end} end
TargetBot={isOn=function()return false end,Looting={visibleTier=function(it)return it.tier end}}
bags[2]=dst
local rare,gold=bag(7,{}),bag(8,{})
bags[7],bags[8]=rare,gold
Bags172.resetPicker()
view()["Backpack  #7"]() view()["Rare+"]() view()["Save Rare+ bag"]()
assert(storage.rareBag27==7)
set("Equipment bag","7,100") assert(status.text=="Rare+ bag reserved")
view()["Backpack  #8"]() view().Gold() view()["Add coin IDs"]() view()["Save rule (3)"]()
assert(storage.bags172.routes.Gold=="8,3031,3035,3043")
stage(nil,{{id=222},{id=222}})
view()["Backpack  #2"]() view().Potions() view()["Add staged IDs"]() view()["Save rule (5)"]()
assert(storage.bags172.routes.Potions:find("222"))
local roll,plain,lock,coins=item(40),item(40),item(41),item(3031,97)
roll.tier=2 lock.tier=4
src.items={roll,plain,lock,coins}
view()["View items"]()
assert(view()["Rare+ > 7"] and view()["Locked"] and view()["Gold > 8"])
view()["All bags"]()
local before=moves
local function arm()
  view()["Auto sort OFF"]()
  assert(not Bags172.busy())
  view()["Start auto sort"]()
end
rare.cap=0
assert(Bags172.summary():find("nearly full") and Bags172.summary():find("LOW"))
arm() run(1)
assert(moves==before and not Bags172.busy() and status.text:find("no free slot"))
rare.cap=10
arm() assert(Bags172.busy()) run(9)
assert(moves==before+3 and rare.items[1]==roll and dst.items[#dst.items]==plain and gold.items[1]==coins)
assert(src.items[1]==lock and Bags172.busy())
src.items[2]=item(222)
run(12) assert(moves==before+4 and #src.items==1)
combat=true run(1) combat=false assert(not Bags172.busy())
arm() owner="Bob" run(1) assert(not Bags172.busy())
arm() bags[8]=nil run(1) assert(not Bags172.busy())
bags[8]=gold
arm() view()["Auto sort ON"]() assert(not Bags172.busy())
src.items[2]=item(40)
preview() sort() src.items[2].tier=3 run(1)
assert(status.text=="Routing changed" and moves==before+4)
view()["Remove Rare+"]() view()["Confirm removal"]()
assert(not storage.rareBag27)
print("PASS: automatic sorting, visible tiers, coins, staged IDs, locks, capacity, stop and owner guards")
