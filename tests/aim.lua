local base="client/cavebot_1.4/"
local buttons,edit,tick={},nil,nil
local hp,role,dir,enabled=100,"Rookstayer",1,true
local steps,turns,casts={},{},{}
local function actor(id,x,y,player)
  local c={id=id,pos={x=x,y=y,z=7},hp=100}
  function c:getId()return id end
  function c:getPosition()return self.pos end
  function c:isPlayer()return player end
  function c:isMonster()return not player end
  function c:getHealthPercent()return self.hp end
  function c:getDirection()return dir end
  function c:isWalking()return false end
  function c:getMana()return 200 end
  function c:getMaxMana()return 200 end
  return c
end
local me,target=actor(1,0,0,true),actor(2,1,0)
local a,b,c=actor(3,-1,-2),actor(4,0,-2),actor(5,1,-2)
local specs={me,target,a,b,c,b}
now=2000
function hppercent()return hp end
function setDefaultTab()end
function HuntSection()return function()end end
function macro(_,fn)tick=fn end
function getSpectators()return specs end
function turn(d)turns[#turns+1]=d end
function walk(d)steps[#steps+1]=d end
function say(word)casts[#casts+1]=word end
UI={Button=function(k,f)buttons[k]=f end,Label=function()return {setText=function()end}end,
  MultilineEditorWindow=function(_,_,f)edit=f end}
storage={rook16={book={waveOn=true,wave="flame",waveRange=3,attackDelay=2100}}}
Combat15={className=function()return role end,hpFloor=function()return 80 end,
  mpReserve=function()return 0.2 end,reason=function()end,sent=function()end}
TargetBot={isOn=function()return enabled end,sayAttackSpell=function(w)say(w)return true end}
g_game={getAttackingCreature=function()return target end,getLocalPlayer=function()return me end}
local open=true
g_map={getTile=function(q)
  if q.x==0 and q.y==-1 then return {isWalkable=function()return open end,isPathable=function()return true end} end
end,isSightClear=function(_,q)return not q.blocked end}
function getPath()return {0}end
dofile(base.."classes/aim.lua")
local A=WaveAim
tick()
local spells=A.parse("flame|133|4000|30\nbolt|beam6|2100|20")
assert(#spells==2 and spells[2].shape=="111111")
for _,s in ipairs({"flame|134|2100|0","fire|beam0|1000|0","!hi|1|2100|0","ok|1|999|0","hi|1|2000|0\nhi|3|3000|0"})do assert(not A.parse(s))end
local function plan(move)return A.plan(me,target,specs,spells,move) end
local choice=plan(false)
assert(choice.dir==0 and choice.n==3 and choice.spell.word=="flame")
A.run(me,target,specs,200,2100)
assert(turns[1]==0 and #casts==0)
dir=0 now=2500
A.run(me,target,specs,200,2100) assert(casts[1]=="flame")
a.hp=0 b.pos.blocked=true c.pos.z=6
assert(plan(false).dir==1)
a.hp=100 b.pos.blocked=false c.pos.z=7
local other=actor(6,0,1,true)
specs={me,target,other} assert(not plan(true))
specs={me,target,actor(7,2,0),actor(8,4,0),actor(9,5,0)}
choice=plan(false)
assert(choice.dir==1 and choice.n==4 and choice.spell.word=="bolt")
-- A north step aligns an east beam with targets just outside the short wave.
specs={me,target,actor(10,4,-1),actor(11,5,-1),actor(12,6,-1)}
choice=plan(true)
assert(choice.step==0 and choice.n==3 and choice.dir==1)
open=false assert(not plan(true).step) open=true
specs[6]=actor(13,0,-1) assert(not plan(true).step) specs[6]=nil
specs[6]=actor(14,-1,-2) assert(not plan(true).step) specs[6]=nil
local full=specs
specs={me,target,full[3]} assert(not plan(true).step)
specs=full
buttons["Edit waves + beams"]() edit("bolt|beam6|2100|20")
buttons["Spell list OFF"]()
now=6000 dir=1
assert(not A.track(target,false))
buttons["Move to aim OFF"]()
assert(not A.track(target,true))
assert(A.track(target,false))
A.run(me,target,specs,200,2100)
assert(#steps==1 and steps[1]==0 and #casts==1)
now=6200 A.run(me,target,specs,200,2100) assert(#steps==1 and #casts==1)
me.pos.y=-1 now=6600
A.run(me,target,specs,200,2100)
assert(casts[2]=="bolt")
now=6800
A.run(me,target,specs,200,2100)
assert(#casts==2)
me.pos.y=0 now=10000 hp=70 A.track(target,false)
A.run(me,target,specs,200,2100) assert(#steps==1)
hp=100 now=12500 A.run(me,target,specs,200,2100) assert(#steps==1)
role="Druid" tick() assert(not A.listOn())
buttons["Edit waves + beams"]() edit("ice beam|beam7|4000|70")
buttons["Spell list OFF"]()
HuntPaused=true now=15000 local n=#casts tick() assert(#casts==n)
HuntPaused=false tick() assert(casts[n+1]=="ice beam")
now=17500 tick() assert(#casts==n+1)
print("PASS: four-way coverage, beam vs wave, obstacles, stationary ties, movement lease, cooldowns and role isolation")
