-- main tab
VERSION = "1.9.15"
setDefaultTab("Main")

UI.Label("Config version: " .. VERSION)

UI.Separator()
UI.Separator()

do

setDefaultTab("Main")
local closeSection=HuntSection and HuntSection("Stake") or function()end
local demons=macro(1000,"Stake Demons",function() end)
local vampires=macro(1000,"Stake Vampires",function() end)
local approach=macro(1000,"Stake Walk",function() end)
local label=UI.Label("Staking idle")
local stake=5942
local types={[4097]=demons,[4137]=vampires,[8738]=vampires,[18958]=vampires}
local records,focus={},nil
local nextStep,nextUse,tries=0,0,0
local function pause()
  if CaveBot and CaveBot.delay then CaveBot.delay(650) end
end
local function scan(p,walking)
  local list={}
  local rx,ry=1,1
  if walking then rx,ry=7,5 end
  for x=p.x-rx,p.x+rx do
    for y=p.y-ry,p.y+ry do
      local at={x=x,y=y,z=p.z}
      local tile=g_map.getTile(at)
      if tile then
        for _,it in ipairs(tile:getItems()) do
          local id=it:getId()
          if types[id] and types[id]:isOn() and it:isContainer() then
            local r=records[it]
            if not r then
              r={item=it,attempts=0,due=0}
              records[it]=r
            end
            r.seen=now
            r.at=at
            r.d=math.max(math.abs(p.x-x),math.abs(p.y-y))
            if r.attempts<2 and now>=r.due then list[#list+1]=r end
          end
        end
      end
    end
  end
  for it,r in pairs(records) do
    if now-r.seen>30000 then records[it]=nil end
  end
  table.sort(list,function(a,b)
    if a.d<=1 or b.d<=1 then return a.d<b.d end
    if a==focus or b==focus then return a==focus and a~=b end
    return a.d<b.d
  end)
  return list
end

macro(250,function()
  if HuntPaused or (Rookstayer and Rookstayer.active()) then return end
  if not demons:isOn() and not vampires:isOn() then
    focus=nil label:setText("Staking off") return
  end
  local me=g_game.getLocalPlayer()
  if not me then return end
  if not findItem(stake) then focus=nil label:setText("Open stake bag") return end
  local busy=g_game.getAttackingCreature() or
    (TargetBot and TargetBot.isActive and TargetBot.isActive())
  local walking=approach:isOn() and not busy and hppercent()>=80
  if walking and CaveBot and CaveBot.isOn and CaveBot.isOn() and not CaveBot.delay then
    walking=false
  end
  if not walking then focus=nil end
  local p=pos()
  local list=scan(p,walking)
  for _,r in ipairs(list) do
    if r.d<=1 then
      focus=nil
      if not busy then pause() end
      if now<nextUse then return end
      r.attempts=r.attempts+1
      r.due=now+3000
      nextUse=now+950
      tries=tries+1
      label:setText("Stake tries: "..tries)
      useWith(stake,r.item)
      return
    end
    if walking then
      if focus~=r then
        focus=r
        r.untilTime=now+7000
        r.lastMove=now
        r.x,r.y=p.x,p.y
      end
      if p.x~=r.x or p.y~=r.y then r.lastMove=now r.x,r.y=p.x,p.y end
      if now>=r.untilTime or now-r.lastMove>=2200 then
        r.due=now+15000 focus=nil
      else
        if now<nextStep or me:isWalking() then pause() return end
        local path=findPath(p,r.at,12,{precision=1,ignoreCreatures=false,
          ignoreNonPathable=false,allowUnseen=false})
        if path and path[1] and #path<=12 then
          pause()
          if CaveBot and CaveBot.resetWalking then CaveBot.resetWalking() end
          nextStep=now+300
          label:setText("Corpse: "..r.d.." tiles")
          walk(path[1])
          return
        end
        r.due=now+15000 focus=nil
      end
    end
  end
  focus=nil
  label:setText(busy and "Hold in combat" or "Stake tries: "..tries)
end)

closeSection()
end
UI.Separator()
dofile("/classes/paladin.lua")
