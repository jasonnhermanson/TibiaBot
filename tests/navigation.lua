local rows,actions,buttons={},{},{}
local here={x=20,y=20,z=7}
local map,casts,walks={},0,0
local function key(p)return p.x..","..p.y..","..p.z end
local function tile(p,id)
 local x={getId=function()return id end,isItem=function()return true end,getPosition=function()return p end}
 map[key(p)]={getGround=function()return x end,getTopUseThing=function()return x end}
 return x
end
local poll,change,onTool,manual,focus
function onPlayerPositionChange(f)change=f end
function onUse(f)manual=f end
function onUseWith(f)onTool=f end
function macro(_,f)poll=f end
local function move(x,y,z)
 local prev=here
 here={x=x,y=y,z=z}
 change(here,prev)
end
local have=true
function findItem()return have end
function findPath()return {1}end
function useWith(id,obj)
 casts=casts+1
 onTool({x=65535},id,obj)
end
function idle() poll() now=now+900 poll() end
storage={} now=0
player={getPosition=function()return here end,isWalking=function()return false end,getDirection=function()return 1 end}
g_game={getAttackingCreature=function()end}
g_map={getTile=function(p)return map[key(p)]end}
local function noop()end
UI={Label=function()return {setText=noop}end,Button=function(k,f)buttons[k]=f end,TextEdit=noop}
CaveBot={registerAction=function(k,_,f)actions[k]=f end,
 actionList={getChildren=function()return rows end,focusChild=function(_,r)focus=r end,ensureChildVisible=noop},
 addAction=function(a,v)rows[#rows+1]={action=a,value=v}end,
 isOn=function()return false end,setOff=noop,save=noop,delay=noop,
 walkTo=function()walks=walks+1 end,Editor={ui={autoRecording={setOn=noop}}}}
dofile('client/cavebot_1.4/cavebot/recorder.lua')
local R=CaveBot.Recorder
R.panel()
R.enable()
tile(here,386)
idle()
assert(casts==1 and #rows==1)
move(20,21,6)
assert(rows[2].action=="rope" and rows[2].value=="3003,20,20,7,386,0,20,21,6")
local lip=here
local hole={x=21,y=21,z=6}
tile(hole,593)
idle()
assert(casts==2)
tile(hole,594) poll() move(21,21,7)
assert(rows[4].action=="dig" and rows[4].value=="3457,21,21,6,593,594,21,21,7")
R.disable()
local v=rows[4].value
here=lip
assert(actions.dig(v,0)=="retry" and walks==1 and casts==2)
here=hole
here={x=21,y=21,z=7}
assert(actions.dig(v,1)==true)
R.nearest() assert(focus==rows[5])
here=lip tile(hole,593)
have=false assert(actions.dig(v,0)=="pause")
have=true
for i=0,2 do assert(actions.dig(v,i)=="retry")end
assert(actions.dig(v,3)=="pause")
tile(hole,999) assert(actions.dig(v,0)=="pause")
here={x=20,y=20,z=7}
assert(actions.rope(rows[2].value,0)=="retry")
here=lip assert(actions.rope(rows[2].value,1)==true)
rows={} R.enable() move(20,21,5) R.disable()
for _,r in ipairs(rows)do assert(r.action=="goto")end
rows={} here=lip R.enable()
local before=casts
local obj=tile(hole,593)
buttons['Auto tools on/off']() idle() assert(casts==before)
onTool({x=65535},3457,obj) now=now+13000 poll() R.disable()
assert(#rows==1)
rows={} R.enable()
onTool({x=65535},3457,obj) move(21,21,7)
assert(rows[2].action=="dig")
R.disable()
print('PASS: rope, shovel, open/closed hole, manual, stairs, retries, nearest')
-- Exercise the real goto action on a blocked same-floor tile.
dofile('client/cavebot_1.4/cavebot/actions.lua')
function regexMatch()return {{'30,20,7','30','20','7','0'}} end
function g_map.getMinimapColor()return 0 end
function findPath()return nil end
local skip=false
CaveBot.Config={get=function(k)return k=='skipBlocked' and skip end}
local go=CaveBot.Actions['goto'].callback
for i=0,5 do assert(go('30,20,7',i)=='retry') end
assert(go('30,20,7',6)=='pause')
skip=true assert(go('30,20,7',0)==false)
print('PASS: blocked tile retry and skip')
