function setDefaultTab()end
now=0
local switches={}
function macro(t,n,f)if not f then tick=n return end switches[n]=true return {isOn=function()return switches[n] end}end
storage={} UI={Button=function()end,Separator=function()end,Label=function()return {setText=function()end}end}
local x,hp,busy,has,steps,used,pauses=0,100,false,true,0,0,0
function pos()return{x=x,y=0,z=7}end
function hppercent()return hp end
function findItem(id)return has and id==5942 end
CaveBot={delay=function()pauses=pauses+1 end}
g_game={getLocalPlayer=function()return {isWalking=function()return false end} end,getAttackingCreature=function()return busy end}
local function body(i)return {getId=function()return i end,isContainer=function()return true end}end
local bodies={[5]=body(4097),[-3]=body(8738),[2]=body(8888)}
g_map={getTile=function(p)assert(p.z==7)if p.y==0 and bodies[p.x] then return {getItems=function()return {bodies[p.x]} end} end end}
local block=false
function findPath(p,t,limit,opts)assert(opts.precision==1)if not block then return {t.x>x and 1 or -1} end end
function walk(d)steps=steps+1 x=x+d end
function useWith(s,b)assert(s==5942) for k,v in pairs(bodies)do if v==b then assert(math.abs(k-x)<=1) used=used+1 if remove then bodies[k]=nil end return end end error('stale')end
local loadClient=dofile
function dofile(path) return loadClient("client/cavebot_1.4"..path) end
dofile("/main.lua")
dofile=loadClient
assert(switches['Stake Walk'] and switches['Stake Demons'] and switches['Stake Vampires'] and switches['Smart Damage'])
local function run(n)for i=1,n do now=now+250 tick()end end
switches['Stake Vampires']=false
busy=true run(3) busy=false hp=70 run(3) hp=100 has=false run(3) has=true
switches['Stake Walk']=false run(3) assert(steps==0)
switches['Stake Walk']=true run(1) assert(x==1)
busy=true run(8) assert(x==1) busy=false run(40) assert(x==4 and used==2)
local old=pauses run(5) assert(pauses==old)
remove=true switches['Stake Vampires']=true run(25) assert(used==3 and x==-2)
block=true bodies[1]=body(4137) run(15) assert(x==-2)
bodies[-6]=body(18958) block=false run(15) assert(used==4 and x==-5)
print('PASS')
