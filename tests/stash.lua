now=0 storage={}
UI={Label=function()return {setText=function(_,s) msg=s end}end,Separator=function()end,TextEdit=function(_,f)edit=f end,Button=function(_,f)click=f end}
function macro(_,f)tick=f end
function getBack()end
function item(id)return {getId=function()return id end,getCount=function()return 10 end,isStackable=function()return id~=3 end,getPosition=function()return{x=65535,y=66,z=1}end}end
function bag(n,t)return {getName=function()return n end,getItems=function()return t end,getContainerItem=function()end}end
local t={item(1),item(2),item(3),item(4)}
local d={item(28750)}
local bags={bag("Depot Chest",d),bag("Shopping Bag",t),bag("Quiver",{item(5)})}
local u={item(555),item(88)} table.insert(bags,bag("Blue Backpack",u))
local moves=0
g_game={getAttackingCreature=function()end,getContainers=function()return bags end,move=function(it,p,n)
assert(p.y==66 and p.z==1 and n==(it:getId()==777 and 1 or 10))
moves=moves+1 if it==u[2] then table.remove(u,2) return end
if it:getId()~=2 then for i,x in ipairs(t) do if it==x then table.remove(t,i) break end end end end}
dofile('client/cavebot_1.4/stash_fast.lua')
storage.stowChest=99
edit(nil,"112, 113")
storage.rpSets={["1"]={ammo=555},["2"]={ammo=556}}
local custom=item(111)
custom.getTooltip=function()return "Custom Spirit Potion" end
table.insert(t,custom)
for _,id in ipairs({555,556,112,113,35901,35902,237,268,23374,7642}) do table.insert(t,item(id)) end
 for _,id in ipairs({283,284,285,777}) do
local x=item(id)
x.getName=function()return id==777 and "Empty Potion Bottle" or "empty potion flask" end
if id==777 then x.isStackable=function()return false end end
table.insert(t,x)
end
click()
for i=1,12 do now=now+750 tick()end
assert(msg=='Done 7 / skip 1' and moves==8 and #u==1 and #t==13,msg)
click() d[1]=nil tick() assert(msg=='Chest not found' and moves==8 and #u==1)
print('PASS')
