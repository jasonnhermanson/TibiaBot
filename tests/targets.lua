local root='client/cavebot_1.4/targetbot/'
local entries={}
TargetBot={targetList={getChildren=function()return entries end,destroyChildren=function()entries={}end}}
UI={createWidget=function()
  local w={setText=function(_,s)assert(#s<=60)end}
  entries[#entries+1]=w
  return w
end}
g_game={getAttackingCreature=function()end}
dofile(root..'creature.lua')
dofile(root..'creature_priority.lua')
dofile(root..'creature_attack.lua')
local C=TargetBot.Creature
local function mob(n)
 return {getName=function()return n end,getHealthPercent=function()return 100 end}
end
local function lookup(n)return C.getConfigs(mob(n))end
local names={}
for i=1,10000 do names[i]='creature '..i end
local data={targeting={{name=table.concat(names,','),regex='stale'}}}
assert(C.validList(data))
C.addConfig(data.targeting[1])
for _,n in ipairs(names)do assert(#lookup(n)==1)end
assert(C.cached<=512 and #lookup('stale')==0)
C.resetConfigs()
assert(#lookup('creature 5')==0)
C.addConfig({name='Demon, * demon, rat?, a.b, demon',priority=9})
C.addConfig({name='*',priority=1,strictRange=true,maxDistance=5})
assert(#lookup(' demon ')==2 and #lookup('elite demon')==2)
assert(#lookup('rat')==2 and #lookup('rats')==2 and #lookup('rattle')==1)
assert(#lookup('a.b')==2 and #lookup('axb')==1)
assert(C.calculateParams(mob('Demon'),{1,2,3}).config.priority==9)
assert(C.calculateParams(mob('unknown'),{1,2,3,4,5}).priority>0)
assert(C.calculateParams(mob('unknown'),{1,2,3,4,5,6}).priority==0)
C.walk(mob('unknown'),lookup('unknown')[1],1)
assert(not C.validList({targeting={{name=string.rep('*,',129)}}}))
assert(not C.validList({targeting={{name=123}}}))
assert(not C.validList({targeting=string.rep('x',100)}))
entries[1].value.name='Dragon'
C.resetConfigsCache()
assert(#lookup('Demon')==1 and #lookup('Dragon')==2)
print('PASS: 10000 names, wildcard, priority, profile switching, limits')
