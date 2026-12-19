local function client(ammo)
  local e=setmetatable({storage={rpSets={["1"]={ammo=ammo}}},now=1},{__index=_G})
  e.buttons,e.lines={},{}
  e.setDefaultTab=function()end
  e.macro=function(ms,f)assert(ms==1000) e.scan=f end
  e.UI={Label=function(text)
    local i=#e.lines+1
    e.lines[i]=text
    return {setText=function(_,v)e.lines[i]=v end}
  end,Button=function(k,f)e.buttons[k]=f end,MultilineEditorWindow=function(text,_,cb)
    e.report=text e.edit=cb
  end}
  e.me={getFreeCapacity=function()return e.cap end}
  e.cap=350.5
  e.gear,e.windows={},{}
  e.InventorySlotFirst,e.InventorySlotLast=1,10
  e.getInventoryItem=function(i)return e.gear[i]end
  e.g_game={getLocalPlayer=function()return e.me end,getContainers=function()return e.windows end}
  local path='client/cavebot_1.4/inventory.lua'
  if setfenv then setfenv(assert(loadfile(path)),e)() else assert(loadfile(path,'t',e))() end
  return e
end
local function item(id,n,bag)
 return {getId=function()return id end,getCount=function()return n end,isContainer=function()return bag end,
  isStackable=function()return id~=999 end,getName=function()return "item "..id end}
end
local function container(name,id,n)
 return {getName=function()return name end,getContainerItem=function()return item(id,1,true)end,
  getCapacity=function()return 20 end,getItems=function()return {item(100,n),item(999,30)}end}
end
local a,b=client(100),client(101)
local I=a.Inventory17
assert(I.count(100)==nil)
a.gear[3]=item(501,1,true)
a.gear[8]=item(100,8)
local bag=container("Backpack",502,70)
local loot=container("Bag",503,100)
loot.lootContainer=true
a.windows={bag,bag,container("Backpack",502,10),container("Quiver",504,50),container("Satchel",501,5),loot,
 container("Depot bag",502,100),container("Dead rat",502,100),container("Reward chest",502,100)}
a.scan() b.scan()
assert(I.count(100)==143 and I.count(100,"equipped")==8 and I.count(100,"bags")==85 and I.count(100,"quiver")==50)
assert(I.count(999)==4 and I.count(501)==1 and I.snapshot().skipped==4)
assert(a.lines[4]=="Diamond  143" and b.lines[4]=="Diamond  0")
a.buttons["All visible items"]()
assert(a.report:find("100   143   85   50   8   item 100",1,true))
a.buttons["Edit watch list"]()
a.edit("100 Arrows\n999 Rune\n3\n4\n5 Potions")
assert(a.lines[4]=="Arrows  143" and not b.storage.inventory17.watch)
a.buttons["Next counts"]() assert(a.lines[4]=="Potions  0")
local saved=a.storage.inventory17.watch
for _,bad in ipairs({"123bad","0","65536","12\n12","abc","13 This label is too long"})do
 a.edit(bad) assert(a.storage.inventory17.watch==saved)
end
a.edit("") assert(a.lines[4]=="Diamond  143")
a.windows={} a.cap=0 a.scan()
assert(I.count(100)==8 and I.snapshot().freeCap==0)
a.me.getFreeCapacity=nil a.InventorySlotFirst=nil a.scan()
assert(I.count(100,"equipped")==nil and I.snapshot().freeCap==nil)
a.windows={bag} a.scan() assert(I.count(100)==70)
bag.getItems=function()error("closed mid scan")end
a.scan() assert(I.snapshot()==nil and I.count(100)==nil and a.lines[4]=="Diamond  ?")
a.windows={} a.scan() assert(I.count(100)==0)
a.me=nil a.scan() assert(I.snapshot()==nil)
print("PASS: inventory counts, watched IDs, capacity, exclusions, separate clients and recovery")
