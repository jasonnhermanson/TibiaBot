local closePaladin=HuntSection and HuntSection("Paladin") or function()end
-- Tibia Origins / Cavebot 1.4. Keep the equipped backpack and quiver open.
UI.Separator()
local spells = {"exevo gran con hur", "exevo gran con vis"}
local names = {"Hunt: Bow", "Boss: Crossbow"}
storage.rpSets = storage.rpSets or {}
local sets = storage.rpSets
local mode = storage.rpMode == 2 and 2 or 1
local status = UI.Label(names[mode])
local note=UI.Label("Ammo ready")
local function show(s) status:setText(s) end
local nextMove, nextAmmo, nextHit, caldera, strong = 0,0,0,0,0
local attempts, last, misses, before = 0,"",0,0
local function reset()
  attempts,last,misses,before = 0,"",0,0
  nextAmmo=0
  nextMove = now + 1200
end

-- Only use open bags. Never send gear or ammunition to a corpse or depot.
local requested=false
local P={}
Paladin=P
local cfg=storage.paladin165 or {}
storage.paladin165=cfg
local function validGoal(n)
  return type(n)=="number" and n>=1 and n<=500 and n==math.floor(n)
end
local goals={validGoal(cfg.arrows) and cfg.arrows or 500,validGoal(cfg.bolts) and cfg.bolts or 500}
local function parseNames(text)
  local list,count={},0
  for line in text:gmatch("[^\r\n]+") do
    local name=line:lower():match("^%s*(.-)%s*$")
    if name~="" and not list[name] then
      if #name>64 or name:find("[*?]") or count>=64 then return end
      list[name]=true
      count=count+1
    end
  end
  return list,count
end
local bosses,num=parseNames(cfg.names or "")
if not bosses then bosses,num={},0 end
local auto,spacing
local candidate,since
local function clearCandidate() candidate,since=nil,nil end
local function controls()
  auto=UI.Button("Boss swap OFF",function()
    if num==0 then return show("Edit boss names") end
    cfg.auto=not cfg.auto
    clearCandidate()
    requested=false
    auto:setText(cfg.auto and "Boss swap ON" or "Boss swap OFF")
  end)
  if auto then auto:setText(cfg.auto and "Boss swap ON" or "Boss swap OFF") end
  UI.Button("Edit boss names",function()
    UI.MultilineEditorWindow(cfg.names or "",{title="Crossbow targets",description="One exact monster name per line. Clear to disable."},function(text)
      local list,count=parseNames(text)
      if not list then return show("Check boss names") end
      cfg.names,bosses,num=text,list,count
      cfg.auto=false
      requested=false
      clearCandidate()
      auto:setText("Boss swap OFF")
      show(count.." names saved")
    end)
  end)
  UI.Button("Ammo goals",function()
    UI.MultilineEditorWindow(table.concat(goals,","),{title="Quiver targets",description="Diamond arrows, Spectral bolts (1 to 500 each)"},function(text)
      local a,b=text:match("^%s*(%d+)%s*,%s*(%d+)%s*$")
      a,b=tonumber(a),tonumber(b)
      if not validGoal(a) or not validGoal(b) then return show("Use 1-500 each") end
      cfg.arrows,cfg.bolts=a,b
      goals={a,b}
      show(a.." arrows / "..b.." bolts")
    end)
  end)
  local labels={"Range: profile","Range: hold","Range: 2-3","Range: 3-4"}
  if not labels[cfg.range] then cfg.range=1 end
  spacing=UI.Button(labels[cfg.range],function()
    cfg.range=cfg.range%4+1
    spacing:setText(labels[cfg.range])
  end)
end

-- Own movement only when the user explicitly overrides the target profile.
local nextStep=0
function P.position(mob,looting)
  if not Combat15 or not Combat15.paladin() or cfg.range==1 then return false end
  if g_game.setChaseMode and g_game.getChaseMode and g_game.getChaseMode()~=0 then g_game.setChaseMode(0) end
  if looting or HuntPaused or cfg.range==2 or now<nextStep or player:isWalking()
    or hppercent()<Combat15.hpFloor() or not mob:isMonster() or mob:getHealthPercent()<=0 then return true end
  local here,target=player:getPosition(),mob:getPosition()
  if not here or not target or here.z~=target.z then return true end
  local function dist(p,q) return math.max(math.abs(p.x-q.x),math.abs(p.y-q.y)) end
  local d=dist(here,target)
  local low=cfg.range-1
  if d>=low and d<=low+1 or d>6 then return true end
  nextStep=now+450
  local threats={}
  for _,c in ipairs(getSpectators()) do
    local p=c:getPosition()
    if p and p.z==here.z and c:isMonster() and c:getHealthPercent()>0 and dist(p,here)<=3 then
      threats[#threats+1]=p
    end
  end
  local function risk(p)
    local score=0
    for _,q in ipairs(threats) do if dist(p,q)<=1 then score=score+1 end end
    return score
  end
  local limit=risk(here)
  local best,score
  for _,v in ipairs({{1,0},{-1,0},{0,1},{0,-1},{1,1},{1,-1},{-1,1},{-1,-1}}) do
    local p={x=here.x+v[1],y=here.y+v[2],z=here.z}
    local r=dist(p,target)
    if (d<low and r>d) or (d>low+1 and r<d) then
      local tile=g_map.getTile(p)
      local n=risk(p)
      if n<=limit and (not score or n<score) and tile and tile:isWalkable(false)
        and (not tile.isPathable or tile:isPathable()) then
        local path=getPath(here,p,1,{precision=0})
        if path and #path==1 then best,score=p,n end
      end
    end
  end
  if best then TargetBot.walkTo(best,1,{precision=0}) end
  return true
end

local function containers()
  local r,b=getRight(),getBack()
  local q,primary
  local bags={}
  for _,c in pairs(g_game.getContainers()) do
    local it=c:getContainerItem()
    local name=c:getName():lower()
    if r and it and it:getId()==r:getId() and name:find("quiver",1,true) then
      if q then return nil,nil,"Close extra quiver" end
      q=c
    elseif it and not name:find("quiver",1,true) and
       not name:find("corpse",1,true) and not name:find("depot",1,true) and
       not name:find("inbox",1,true) and not name:find("shopping",1,true) and
       not name:find("dead ",1,true) then
      local main=b and it:getId()==b:getId()
      if main or name:find("backpack",1,true) or name:find("bag",1,true) then
        bags[#bags+1]=c
        if main and not primary then primary=c end
      end
    end
  end
  if not q then return nil,nil,"Open worn quiver" end
  return q,primary or bags[1],nil,bags
end

local manager
local function manual()
  cfg.auto=false
  if auto then auto:setText("Boss swap OFF") end
  clearCandidate()
end
local function learn(i)
  manual()
  requested=false
  local q,p,msg=containers()
  if not q then return show(msg) end
  local w=getLeft()
  if not w then return show("Equip weapon") end
  local id
  for _,it in ipairs(q:getItems()) do
    if id and id~=it:getId() then return show("Mixed ammo") end
    id=it:getId()
  end
  if not id then return show("Add ammo first") end
  local other=sets[tostring(3-i)]
  if other and (other.ammo==id or other.weapon==w:getId()) then
    return show("Check both IDs")
  end
  sets[tostring(i)]={weapon=w:getId(),ammo=id}
  storage.rpMode=i
  mode=i
  reset()
  show("Saved "..names[i])
end
UI.Button("Learn bow + arrows",function() learn(1) end)
UI.Button("Learn xbow + Spectral",function() learn(2) end)
UI.Button("Hunt / Boss",function()
  if not sets[tostring(3-mode)] then return show("Learn other set") end
  manual()
  requested=true
  mode=3-mode
  storage.rpMode=mode
  reset()
  show(names[mode])
end)
controls()
UI.Button("Retry",function() reset() show(names[mode]) end)

local function find(bags,id,unique)
  local found
  for _,bag in ipairs(bags) do
    for _,it in ipairs(bag:getItems()) do
      if it:getId()==id then
        if found and unique then return nil,"Two matching weapons" end
        found=it
        if not unique then return it end
      end
    end
  end
  return found,"Open spare gear bag"
end
local function move(key,it,dest,n)
  if last==key then attempts=attempts+1 else last,attempts=key,1 end
  if attempts>3 then
    if dest then attempts=0 nextMove=now+6000 end
    return show("Blocked: "..key:match("^%a+")) end
  nextMove=now+1500
  if dest then
    g_game.move(it,dest,n)
  elseif moveToSlot and SlotLeft then
    moveToSlot(it,SlotLeft,1)
  else
    g_game.move(it,getLeft():getPosition(),1)
  end
end
local function room(c)
  return c:getItemsCount()<c:getCapacity()
end
local function tail(c) return c:getSlotPosition(c:getItemsCount()) end
local function partial(c,id)
  for _,it in ipairs(c:getItems()) do
    if it:getId()==id and it:getCount()<100 then return it end
  end
end
local function transfer(key,c,it,n)
  local small=partial(c,it:getId())
  if small and (not room(c) or last~=key or attempts~=1) then
    return move(key,it,small:getPosition(),math.min(n,100-small:getCount()))
  end
  if not room(c) then return show("Need free slot") end
  move(key,it,tail(c),n)
end

-- Check the current floor independently of battle list UI filters.
local function present(m)
  if not m or not m:isMonster() or m:getHealthPercent()<=0 then return false end
  local p=m:getPosition()
  if not p or p.z~=pos().z then return false end
  for _,c in ipairs(getSpectators()) do
    if c:getId()==m:getId() and c:getHealthPercent()>0 then return true end
  end
  return false
end
local gone, goneSince
macro(200,"Clear stale target",function()
  local m=g_game.getAttackingCreature()
  if not m or not m:isMonster() or present(m) then gone=nil return end
  if gone~=m:getId() then gone,goneSince=m:getId(),now return end
  if now-goneSince>=800 then
    gone=nil
    g_game.cancelAttack()
  end
end)

local damage,aoe,holy,smart
local reserveUntil=0
local combat=UI.Label("Damage idle")
local function info(t) combat:setText(t) end
manager=macro(250,"Gear + Ammo",function()
  if Shop175 and Shop175.busy() then return end
  if (Bags172 and Bags172.busy()) or (StashBusy172 and StashBusy172()) then return end
  if Combat15 and not Combat15.paladin() then return end
  if HuntPaused then clearCandidate() return note:setText("Hunt paused") end
  note:setText("")
  if cfg.auto and num>0 and sets["1"] and sets["2"] then
    local m=g_game.getAttackingCreature()
    if present(m) then
      local desired=bosses[(m:getName() or ""):lower()] and 2 or 1
      if desired~=candidate or now-since.last>750 then
        candidate,since=desired,{start=now,last=now}
      end
      since.last=now
      if desired~=mode and now-since.start>=(desired==2 and 1000 or 4000) then
        mode,storage.rpMode,requested=desired,desired,true
        reset()
        show(names[mode])
      end
    else clearCandidate() end
  end
  local held=getLeft()
  if held and not requested then
    for i=1,2 do
      local saved=sets[tostring(i)]
      if saved and saved.weapon==held:getId() then
        mode=i
        storage.rpMode=i
      end
    end
  end
  local goal=goals[mode]
  local set=sets[tostring(mode)]
  local other=sets[tostring(3-mode)]
  if not set then return show("Learn gear first") end
  local q,p,msg,bags=containers()
  if not q then return show(msg) end
  if not p then return show("Open ammo bag") end
  local w=held
  if not w then return show("Equip bow/xbow") end
  if w:getId()==set.weapon then requested=false end
  local total,old=0,nil
  for _,it in ipairs(q:getItems()) do
    if it:getId()==set.ammo then total=total+it:getCount()
    elseif other and it:getId()==other.ammo then old=it
    else return show("Unknown quiver item") end
  end
  local function display()
    show((mode==1 and "Hunt " or "Boss ")..total.."/"..goal)
  end
  if now<nextMove then
    if last:sub(1,4)=="load" then display() note:setText("Loading / retry") end
    return
  end
  if w:getId()~=set.weapon then
    if not other or w:getId()~=other.weapon then return show("Unknown weapon") end
    local swap,why=find(bags,set.weapon,true)
    if not swap then return show(why) end
    show("Equip "..names[mode])
    return move("equip"..mode,swap,nil,1)
  end
  if old then
    show("Stowing old ammo")
    local count=0
    for _,v in ipairs(q:getItems()) do
      if v:getId()==old:getId() then count=count+v:getCount() end
    end
    if not room(p) then
      for _,c in ipairs(bags) do
        if room(c) or partial(c,old:getId()) then p=c break end
      end
    end
    return transfer("stow"..count,p,old,old:getCount())
  end
  display()
  if total>before then misses=0 end
  before=total
  local hp=hppercent()
  if total<goal then
    local src=find(bags,set.ammo)
    if src then
      misses=0
      note:setText("Loading from pack")
      return transfer("load"..total,q,src,math.min(src:getCount(),goal-total))
    end
    if not room(q) and not partial(q,set.ammo) then return show("Quiver full") end
    if not room(p) then return show("Free pack space") end
    if hp<80 then note:setText("Waiting: HP <80%") return end
    if manapercent()<30 then note:setText("Waiting: MP <30%") return end
    if now>=nextAmmo then
      if Combat15 then
        Combat15.reserve(now+400)
        local hold=Combat15.reason(true)
        if hold then return note:setText(hold) end
        Combat15.sent(2100)
      end
      misses=math.min(3,misses+1)
      nextAmmo=now+(misses>=3 and 20000 or 10000)
      nextHit=now+2100
      note:setText("Summoning")
      return say(spells[mode])
    end
    local wait=nextAmmo-now
    note:setText("Ammo retry "..math.ceil(wait/1000).."s")
    if wait<=2100 then
      reserveUntil=nextAmmo+300
      if Combat15 then Combat15.reserve(reserveUntil) end
      return
    end
  else
    misses=0
    note:setText("Ammo ready")
  end
  last,attempts="",0
end)

-- Reference damage taken %, physical then holy. Edit for known OT overrides.
local refs={
  ["minotaur cult follower"]={100,90},
  ["minotaur cult prophet"]={100,90},
  ["minotaur cult zealot"]={100,90},
  ["lloyd"]={90,90},
  ["werefox"]={95,110},
  ["black vixen"]={100,100},
  ["soul scourge"]={70,100},
  ["lady tenebris"]={100,99},
  ["cult scholar"]={80,70},
  ["cult enforcer"]={90,100},
  ["cult believer"]={100,90},
  ["vile grandmaster"]={80,50},
  ["renegade knight"]={85,50},
  ["broken shaper"]={90,80},
  ["iron servant replica"]={100,80},
  ["golden servant replica"]={100,0},
  ["diamond servant replica"]={100,115},
  ["schiach"]={100,120},
  ["percht"]={100,90},
  ["baleful bunny"]={100,100},
  ["animated snowman"]={100,100},
  ["the percht queen"]={10,20},
  ["minotaur"]={100,90},
  ["minotaur mage"]={100,90},
  ["minotaur guard"]={100,90},
  ["behemoth"]={90,70},
  ["giant spider"]={100,100},
  ["hydra"]={105,70},
  ["bonebeast"]={100,125},
  ["ancient scarab"]={90,100},
  ["iron servant"]={100,80},
  ["golden servant"]={100,0},
  ["diamond servant"]={100,115},
  ["bonelord"]={100,100},
  ["demon skeleton"]={100,125},
  ["ghoul"]={100,125},
  ["dragon"]={100,100},
  ["snake"]={100,100},
  ["dog"]={100,100},
  ["the false god"]={90,100},
}
local function clean(n)
  return (n:lower():gsub("^the ",""):gsub("^an ",""):gsub("^a ",""))
end
local function species(c)
  return clean(c:getName())
end
local function factors(n)
  return refs[n] or refs["the "..n] or {100,100}
end
local W={"exori gran con","exori con","exori san","exevo mas san"}
local short={"Strong","Spear","Holy","AoE"}
local stats=UI.Label("Waiting for hits")
local resist=UI.Label("P/H: reference")
storage.rpOutcomes=storage.rpOutcomes or {}
local db=storage.rpOutcomes
local window,profile
local decision="Ref"
local logs=type(onTextMessage)=="function"
local function field(k)
  if not db[k] then
    local count,oldest,low=0,nil,math.huge
    for key,v in pairs(db) do
      count=count+1
      if v.used<low then low=v.used oldest=key end
    end
    if count>=160 and oldest then db[oldest]=nil end
    db[k]={used=0,turn=0}
  end
  storage.rpClock=(storage.rpClock or 0)+1
  db[k].used=storage.rpClock
  return db[k]
end
-- All outgoing hits, regardless of attack source. Session only, bounded by species.
local totals,order={},{}
local meter=UI.Label(logs and "Hits: waiting" or "Hit log unavailable")
UI.Button("Reset hit totals",function()
  totals,order={},{}
  meter:setText("Hits: reset")
end)
if logs then
  onTextMessage(function(_,text)
    if type(text)~="string" then return end
    local t=text:lower():gsub(",","")
    local n,h=t:match("^(.+) loses (%d+) hit%s*points? due to your attack")
    if not n then h,n=t:match("^you deal (%d+) damage to (.-)%.?$") end
    if not n or not tonumber(h) then return end
    n=clean(n)
    if not totals[n] then
      if #order>=256 then totals[table.remove(order,1)]=nil end
      order[#order+1]=n
      totals[n]={hits=0,total=0}
    end
    local x=totals[n]
    x.hits=x.hits+1
    x.total=x.total+tonumber(h)
    if window and now-window.start<2000 and window.names[n] then
      window.sum=window.sum+tonumber(h)
      window.lines=window.lines+1
    end
  end)
  macro(500,function()
    local m=g_game.getAttackingCreature()
    if not m or not m:isMonster() then return end
    local x=totals[species(m)]
    meter:setText(x and (x.total.." / "..x.hits.." hits") or "Hits: waiting")
  end)
end
local function finish()
  local w=window
  if not w or now-w.start<2000 then return end
  window=nil
  if w.lines==0 then stats:setText("No hit log") return end
  local weapon=getLeft()
  if not weapon or weapon:getId()~=w.id then return end
  local p=field(w.key)
  local k=tostring(w.spell)
  local r=p[k] or {n=0,avg=0}
  p[k]=r
  r.n=r.n+1
  r.avg=r.avg+(w.sum-r.avg)/math.min(12,r.n)
  stats:setText(short[w.spell].." "..math.floor(r.avg+0.5).."/2s n"..r.n)
end
UI.Button("Reset this sample",function()
  if profile then db[profile]=nil end
  window=nil
  stats:setText("Sample cleared")
end)

-- Compare total outgoing damage in like-for-like groups, including arrow hits.
local function selectSpell(mob,weapon,distance,me,budget,allowHoly)
  local name=species(mob)
  local f=factors(name)
  local ref=refs[name] or refs["the "..name]
  resist:setText(ref and ("Ref P"..f[1].." H"..f[2]) or "P/H unknown")
  local names={[name]=true}
  local seen,group={},{}
  local sum,safe=0,true
  for _,c in ipairs(getSpectators()) do
    if c:isPlayer() and c:getId()~=me:getId() then safe=false end
    if c:isMonster() and c:getHealthPercent()>0 and distance(c)<=3 and not seen[c:getId()] then
      seen[c:getId()]=true
      local n=species(c)
      names[n]=true
      group[#group+1]=n
      sum=sum+factors(n)[2]
    end
  end
  table.sort(group)
  local who=me:getName() or "paladin"
  local key=who.."|"..weapon:getId().."|"..name.."|"..table.concat(group,",")
  profile=key
  local p=field(key)
  local choices={}
  local function add(i,weight)
    local r=p[tostring(i)] or {n=0,avg=0}
    choices[#choices+1]={i=i,weight=weight,n=r.n,avg=r.avg}
  end
  -- Relative starting weights, not predicted damage or server spell formulas.
  if now>=strong and budget>=55 and f[1]>0 then add(1,1.45*f[1]) end
  if budget>=25 and f[1]>0 then add(2,f[1]) end
  if budget>=20 and f[2]>0 then add(3,(allowHoly and 1.02 or 0.96)*f[2]) end
  if safe and #group>0 and now>=caldera and budget>=160 and sum>0 then add(4,0.90*sum) end
  local best,trial,measured
  for _,x in ipairs(choices) do
    if not best or x.weight>best.weight then best=x end
    if not trial or x.n<trial.n or (x.n==trial.n and x.weight>trial.weight) then trial=x end
    if x.n>=3 and (not measured or x.avg>measured.avg) then measured=x end
  end
  if not best then return end
  p.turn=p.turn+1
  local pick=best
  decision="Ref"
  if logs then
    if trial.n>=3 then
      decision="Avg"
      pick=measured
      if p.turn%16==0 then pick=trial decision="Test" end
    elseif (best.n>0 and p.turn%2==0) or best.n>=3 then
      decision="Test"
      pick=trial
    end
    window={start=now,key=key,id=weapon:getId(),spell=pick.i,names=names,sum=0,lines=0}
  else stats:setText("No log API") end
  if pick.i==1 then strong=now+8100 end
  if pick.i==4 then caldera=now+4100 end
  return W[pick.i]
end

-- Separate combat from container management. Use the actual equipped weapon.
damage=macro(200,"Auto Damage",function()
  if HuntPaused or (Rookstayer and Rookstayer.active()) then return end
  finish()
  if Combat15 then
    if not Combat15.paladin() or Combat15.isCustom() then return info("Main > Combat") end
    local hold=Combat15.reason()
    if hold then return info(hold) end
  end
  local weapon=getLeft()
  if not weapon then return info("No weapon") end
  local boss=sets["2"] and weapon:getId()==sets["2"].weapon
  local hunt=sets["1"] and weapon:getId()==sets["1"].weapon
  local area=aoe and aoe:isOn()
  local adaptive=not area and smart and smart:isOn() and (hunt or boss)
  if area and not (hunt or boss) then return info("AoE: learn gear") end
  if not boss and not hunt then boss=true end
  local tag=area and "AoE " or (adaptive and "Smart " or (boss and "Boss " or "Hunt "))
  local hpMin=Combat15 and Combat15.hpFloor() or 80
  if hppercent()<hpMin then return info(tag.."HP <"..hpMin.."%") end
  if now<reserveUntil then return info(tag.."ammo first") end
  if now<nextHit then return end
  local mob=g_game.getAttackingCreature()
  if not present(mob) then return info(tag.."no target") end
  local me=g_game.getLocalPlayer()
  local here=me:getPosition()
  local function distance(c)
    local t=c:getPosition()
    if not t or t.z~=here.z then return 99 end
    return math.max(math.abs(t.x-here.x),math.abs(t.y-here.y))
  end
  if distance(mob)>5 then return info(tag.."range >5") end
  local budget=me:getMana()-(Combat15 and Combat15.mpReserve() or 0.30)*me:getMaxMana()
  local words
  -- Smart estimates group damage by counting distinct nearby monsters.
  -- AoE Only always wins when both switches are on.
  if adaptive then
    words=selectSpell(mob,weapon,distance,me,budget,boss and holy and holy:isOn())
    if not words then return info("Smart MP / immune") end
  elseif area then
    local reason
    if now<caldera then reason="AoE cooldown"
    elseif budget<160 then reason="AoE MP reserve"
    else
      local seen,count={},0
      for _,c in ipairs(getSpectators()) do
        if c:isPlayer() and c:getId()~=me:getId() then
          reason="AoE player near"
          break
        end
        if c:isMonster() and c:getHealthPercent()>0 and distance(c)<=3 and not seen[c:getId()] then
          seen[c:getId()]=true
          count=count+1
        end
      end
      if not reason and count<(area and 1 or 2) then reason="AoE range >3" end
    end
    if not reason then
      words="exevo mas san"
      caldera=now+4100
    elseif area then return info(reason) end
  end
  if not words then
    if now>=strong and budget>=55 then
      words="exori gran con"
      strong=now+8100
    elseif boss and holy and holy:isOn() and budget>=20 then
      words="exori san"
    elseif budget>=25 then
      words="exori con"
    end
  end
  if not words then return info(tag.."MP reserve") end
  nextHit=now+2100
  if adaptive then tag=decision.." " end
  info(tag..(words=="exori san" and "Holy" or words=="exevo mas san" and "Caldera" or words=="exori gran con" and "Strong" or "Spear"))
  if Combat15 then Combat15.sent(2100) end
  say(words)
end)

holy=macro(1000,"Boss Holy DD",function() end)
smart=macro(1000,"Smart Damage",function() end)
aoe=macro(1000,"AoE Only",function() end)
UI.Separator()

closePaladin()
