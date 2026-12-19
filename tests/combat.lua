function setDefaultTab()end
function onTextMessage(f) receive=f end
SlotLeft=6
now=0 storage={} local buttons={} local active=false
UI={Label=function()return {setText=function(_,s)if not s:find("Ammo") and s~="" then msg=s end end}end,Button=function(k,f)buttons[k]=f end,Separator=function()end}
function macro(t,n,f) if t==500 then meterTick=n end if n=="Auto Damage" then attack=f end if t==250 then tick=f end return {isOn=function()if n=='Smart Damage' then return auto end if n=='AoE Only' then return area end if n=='Boss Holy DD' then return enabled end return active end} end
function item(i,n)return {getId=function()return i end,getCount=function()return n or 1 end}end
function bag(id,name)return {items={},getContainerItem=function()return item(id)end,getName=function()return name end,getItems=function(s)return s.items end,getItemsCount=function(s)return #s.items end,getCapacity=function()return 20 end,getSlotPosition=function(s)return s end}end
q=bag(1,"Quiver") p=bag(2,"Backpack")
function getRight()return item(1)end function getBack()return item(2)end function getLeft()return w end
function hppercent()return 100 end manapercent=hppercent
function moveToSlot(it)if not blocked then w,p.items[1]=it,w end end
g_game={getContainers=function()return {q,p}end,getAttackingCreature=function()end,move=function(it,dest,n)assert(it.getCount()==n) local src=dest==p and q or p for i,v in ipairs(src.items)do if it==v then table.remove(src.items,i)break end end table.insert(dest.items,it)end}
function run(n)for i=1,n do now=now+1600 tick()end end
local loadClient=dofile
function dofile(path) return loadClient("client/cavebot_1.4"..path) end
dofile("/main.lua")
dofile=loadClient
w=item(3) q.items={item(5,100)} buttons['Learn bow + arrows']()
w=item(4) q.items={item(6,100)} buttons['Learn xbow + Spectral']()
p.items={item(3)} for i=1,5 do table.insert(p.items,item(5,100))end
active=true buttons['Learn xbow + Spectral']() assert(msg=='Saved Boss: Crossbow') blocked=true buttons['Hunt / Boss']() run(5) assert(msg=='Blocked: equip' and q.items[1].getId()==6)
blocked=false buttons.Retry() run(8) assert(msg=='Hunt 500/500' and w.getId()==3)
buttons['Hunt / Boss']() function say(s)assert(s=='exevo gran con vis') print(s)end run(8) assert(w.getId()==4 and q.items[1].getId()==6) print('PASS')
buttons['Hunt / Boss']()
p.items={item(3)}
q.items={}
local casts=0
function say(s)assert(s=='exevo gran con hur') casts=casts+1 if casts==5 then table.insert(p.items,item(5,100)) end end
for i=1,260 do now=now+250 tick() end
assert(casts==5 and #q.items==1)
hppercent=function()return 50 end
run(30) assert(casts==5)
hppercent=function()return 100 end
run(1) assert(casts==6)
print('retry pass')
SlotLeft=6; local extra=bag(2,'Backpack')
g_game.getContainers=function()return {p,q,extra}end
w=item(4)
q.items={} for i=1,5 do q.items[i]=item(6,100) end
function pos()return {x=2,y=2,z=7} end
local me={getPosition=pos,getMana=function()return 852 end,getMaxMana=function()return 1000 end}
local m={getId=function()return 99 end,isMonster=function()return true end,isPlayer=function()return false end,getHealthPercent=function()return 90 end,getPosition=pos}
g_game.getLocalPlayer=function()return me end
g_game.getAttackingCreature=function()return m end
function getSpectators()return {m,m}end
local out={}
function say(s)table.insert(out,s)end
for i=1,5 do now=now+2200 tick() assert(msg~='Duplicate pack ID') attack() end
print(table.concat(out,','))
assert(table.concat(out,',')=='exori gran con,exori con,exori con,exori con,exori gran con')
now=now+3000 hppercent=function()return 70 end attack() assert(#out==5)
hppercent=function()return 100 end w=item(3) area=true attack() assert(out[6]=='exevo mas san')
enabled=true area=false w=item(4) now=now+9000
for i=7,12 do now=now+2200 attack() assert(out[i]==((i==7 or i==11) and 'exori gran con' or 'exori san')) attack() assert(#out==i) end
me.getMana=function()return 319 end now=now+2500 attack() assert(#out==12)
me.getMana=function()return 320 end attack() assert(out[13]=='exori san')
me.getMana=function()return 852 end w=item(3) area=true now=now+3000 attack() assert(out[14]=='exevo mas san')
enabled=false area=false w=item(4) now=now+3000 attack() assert(out[15]=='exori gran con')
print('Holy tests passed')
w=item(3) p.items={} extra.items={item(4),item(6,100)} q.items={item(5,100)}
g_game.getContainers=function()return {q,p,extra} end
function moveToSlot(it) assert(it==extra.items[1]); w,extra.items[1]=it,w end
g_game.move=function(it,dest,n)
 for _,c in ipairs({q,p,extra})do
 for i,v in ipairs(c.items) do if v==it then table.remove(c.items,i) table.insert(dest.items,it) return end end end
 error('lost item')
end
buttons['Learn bow + arrows']()
buttons['Hunt / Boss']()
run(3)
assert(w.getId()==4 and q.items[1].getId()==6 and p.items[1].getId()==5)
print("Second bag swap and load pass")
q.items={item(77,100)}
buttons['Learn xbow + Spectral']()
assert(storage.rpSets["2"].ammo==77 and storage.rpMode==2)
extra.items={item(3),item(77,100)}
run(1)
assert(#q.items==2)
print('Relearn while enabled pass')
area=true enabled=true
function getSpectators()return {m} end
now=now+9000 attack() assert(out[#out]=='exevo mas san')
local n=#out
now=now+2300 attack() assert(#out==n)
now=now+2300 attack() assert(#out==n+1 and out[n+1]=='exevo mas san')
now=now+5000 me.getMana=function()return 459 end attack() assert(#out==n+1)
me.getMana=function()return 852 end
function getSpectators()return {m,{isPlayer=function()return true end,getId=function()return 45 end}} end
me.getId=function()return 1 end
attack() assert(#out==n+1)
area=false attack() assert(out[n+2]=='exori gran con')
print('AoE tests passed')
auto=true area=false enabled=false
local name='Werefox'
m.getName=function()return name end
me.getName=function()return 'Test' end
local second=setmetatable({getId=function()return 101 end},{__index=m})
local group={m}
function getSpectators()return group end
w=item(4)
now=now+10000
local function step(d)
 local i=#out attack() assert(#out==i+1)
 local word=out[#out]
 if d then
  receive(0,'You lose 900 hitpoints due to an attack by a werefox.')
  receive(0,'A demon loses 5000 hitpoints due to your attack.')
  receive(0,'A '..name..' loses '..d[word]..' hitpoints due to your attack.')
 end
 now=now+2200
 return word
end
local hits={['exori gran con']=290,['exori con']=160,['exori san']=500,['exevo mas san']=200}
for i=1,65 do local word=step(hits) if i>53 then print(i,word)end end
for k,p in pairs(storage.rpOutcomes)do for i=1,4 do local v=p[tostring(i)] assert(v and v.n>=3 and v.avg<501)end end
group={m,second}
name='Golden Servant Replica'
for i=1,9 do local word=step(nil) assert(word=='exori gran con' or word=='exori con') end
name='Soul Scourge'
assert(step(nil)=='exevo mas san')
print("pass")
buttons["Reset hit totals"]()
receive(0,"A Soul Scourge loses 1,200 hit points due to your attack.")
receive(0,"You lose 600 hitpoints due to an attack by a soul scourge.")
receive(0,"You deal 52 damage to a soul scourge.")
receive(0,"A demon loses 12 hitpoints due to your attack.")
meterTick()
assert(msg=="1252 / 2 hits",msg)
print("PASS: species totals")
