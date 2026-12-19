storage={} now=0
local buttons,edit,report,status,tick={},nil,nil,nil,nil
UI={Button=function(k,f)buttons[k]=f end,Separator=function()end,
 Label=function(s)
   local w={text=s,setText=function(self,t)self.text=t end}
   if s=="Ready" then status=w end
   return w
 end,
 MultilineEditorWindow=function(s,_,cb)report=s edit=cb end}
function macro(_,f)tick=f end
function getBack()end
local function item(id,n)
 return {id=id,n=n,getId=function(s)return s.id end,isStackable=function(s)return s.n~=nil end,
 getCount=function(s)return s.n or 1 end,getPosition=function()return {x=65535,y=90,z=1}end}
end
local function window(name,id,items)
 return {items=items,capacity=12,getName=function()return name end,getContainerItem=function()return item(id)end,
 getItems=function(s)return s.items end,getItemsCount=function(s)return #s.items end,getCapacity=function(s)return s.capacity end,
 getSlotPosition=function(s,i)return {x=65535,y=91,z=i}end}
end
local a=window("Backpack",1,{item(909,80),item(910),item(911,12),item(237,40)})
local b=window("Bag",2,{item(909,70)})
local box=window("Depot Box",3200,{})
local chest=window("Depot Locker",7,{item(28750)})
local windows={a,b,box,chest}
local sent,missing={},false
g_game={getContainers=function()return windows end,getAttackingCreature=function()end,
move=function(it,pos,n)
  sent[it.id]=(sent[it.id] or 0)+n
  if pos.y==91 and not missing then table.insert(box.items,item(it.id,it.n and n)) end
  for _,src in ipairs({a,b}) do
    for i,v in ipairs(src.items) do
      if it==v then
        if n==it:getCount() then table.remove(src.items,i) else it.n=it.n-n end
        return
      end
    end
  end
end}
dofile("client/cavebot_1.4/stash_fast.lua")
local function rules(s)buttons["Deposit rules"]() edit(s)end
local start=buttons["Stash All / Stop"]
local function run(n)for i=1,n do now=now+250 tick()end end
buttons["Deposit mode"]()
local good="909,90,stash\n910,0,3200\n237,0,3200"
rules(good)
for _,s in ipairs({"909,90,stash\n909,1,3200","1,-1,stash","11,2,0","3,0,28750","bad"}) do
 rules(s) assert(storage.deposits173.text==good)
end
buttons["Preview deposits"]()
assert(not next(sent) and report:find("Keep ") and report:find("Protected or ineligible 237"))
start() run(10)
assert(sent[909]==60 and sent[910]==1 and not sent[911] and not sent[237])
buttons["Deposit report"]()
assert(report:find("Left bag ") and report:find("Verified 1 x 910"))
rules("911,2,3200")
box.capacity=1 start() run(1) assert(status.text=="Box full")
box.capacity=12 windows[5]=window("Depot Box",3200,{}) start() assert(status.text=="Duplicate box")
windows[5]=nil
start() windows[3]=nil run(1) assert(status.text=="Box changed" and not sent[911])
windows[3]=box
missing=true start() run(6) assert(status.text=="Count mismatch" and sent[911]==10)
missing=false rules("909,10,stash")
start() windows[2]=nil run(2) assert(status.text=="Bag changed" and sent[909]==60)
print("PASS: deposit rules, split reserves, protection, preview, destination checks and mismatch")
