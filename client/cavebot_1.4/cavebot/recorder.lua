-- CaveBot 1.6. A tool attempt is provisional until a matching floor change.
local R={}
CaveBot.Recorder=R
local settings=storage.navigation16 or {rope=3003,shovel=3457,auto=true}
storage.navigation16=settings
local rope={[386]=true,[421]=true,[12202]=true,[12935]=true,[14238]=true,[17238]=true,[21966]=true}
local dig={[593]=true,[606]=true,[608]=true,[867]=true}
local dirs={{0,-1},{1,0},{0,1},{-1,0}}
local enabled,last,pending,candidate,since,tried,lastEvent,notice
local function show(s) if notice then notice:setText(s) end end
local function copy(p) return {x=p.x,y=p.y,z=p.z} end
local function key(p) return p.x..","..p.y..","..p.z end
local function distance(p,q)
  if not p or not q or p.z~=q.z then return 9999 end
  return math.max(math.abs(p.x-q.x),math.abs(p.y-q.y))
end
local function ground(p)
  local tile=g_map.getTile(p)
  if not tile then return end
  local top=tile:getTopUseThing()
  local base=tile:getGround()
  if top and (dig[top:getId()] or rope[top:getId()]) then return top end
  return base or top
end
local function add(p,exact)
  if not p or p.x==65535 then return end
  local value=key(p)..(exact and ",0" or "")
  local rows=CaveBot.actionList:getChildren()
  local tail=rows[#rows]
  if not tail or tail.action~="goto" or tail.value~=value then
    CaveBot.addAction("goto",value,true)
  end
  last=copy(p)
end
local function recording() return enabled and not CaveBot.isOn() end
local function arm(kind,p,id,tileId)
  pending={kind=kind,p=copy(p),id=id,tile=tileId,expires=now+(kind=="dig" and 12000 or 4000)}
  show(kind=="dig" and "Step into hole" or "Waiting for rope")
end
local function tool(kind,id,p,obj)
  if not id or not findItem(id) then show("Missing "..kind.." tool") return false end
  local fn=useWith or usewith
  if not fn then show("No tool API") return false end
  fn(id,obj)
  return true
end
local function poll()
  if not recording() then return end
  local p=player:getPosition()
  if not p then return end
  if pending then
    local t=pending
    if now>t.expires or distance(p,t.p)>1 then pending=nil show("Attempt expired")
    else
      if t.kind=="dig" and not t.open then
        local obj=ground(t.p)
        if obj and obj:getId()~=t.tile and not dig[obj:getId()] then t.open=obj:getId() end
      end
      return
    end
  end
  if not settings.auto or player:isWalking() or g_game.getAttackingCreature() then candidate=nil return end
  local q=copy(p)
  local obj=ground(q)
  local kind="rope"
  if not obj or not rope[obj:getId()] then
    local dir=dirs[player:getDirection()+1]
    if not dir then candidate=nil return end
    q.x=q.x+dir[1] q.y=q.y+dir[2]
    obj=ground(q)
    if not obj or not dig[obj:getId()] then candidate=nil return end
    kind="dig"
  end
  local signature=kind..key(q)
  if signature~=candidate then candidate=signature since=now return end
  if now-since<800 or tried==signature then return end
  tried=signature
  local id=kind=="rope" and settings.rope or settings.shovel
  arm(kind,q,id,obj:getId())
  if not tool(kind,id,q,obj) then pending=nil end
end
local function changed(p,old)
  if not recording() or not old or not p then return end
  candidate=nil tried=nil
  if old.z~=p.z or distance(old,p)>1 then
    local t=pending
    pending=nil
    if t and now<=t.expires and distance(old,t.p)<=1 and
       p.z==old.z+(t.kind=="rope" and -1 or 1) and
       math.abs(p.x-t.p.x)<=1 and math.abs(p.y-t.p.y)<=2 then
      local val=table.concat({t.id,key(t.p),t.tile,t.open or 0,key(p)},",")
      CaveBot.addAction(t.kind,val,true)
      show(t.kind=="rope" and "Rope saved" or "Dig saved")
    else
      -- Preserve normal stairs, doors, ladders and teleports without inferring a tool.
      if not lastEvent or now-lastEvent>1800 then add(old,true) end
      show("Floor / teleport")
    end
    add(p,true)
    lastEvent=nil
  elseif not pending and distance(last,p)>=5 then add(p) end
end
local function setup()
  onPlayerPositionChange(changed)
  onUse(function(p)
    if not recording() or not p or p.x==65535 then return end
    pending=nil lastEvent=now
    CaveBot.addAction("use",key(p),true)
    last=copy(p)
  end)
  onUseWith(function(_,id,target)
    if not recording() or not target or not target:isItem() then return end
    local p=target:getPosition()
    if not p or p.x==65535 then return end
    if pending and pending.id==id and distance(pending.p,p)==0 then return end
    if id==settings.rope or id==settings.shovel then
      local kind=id==settings.rope and "rope" or "dig"
      arm(kind,p,id,target:getId())
      return
    end
    pending=nil lastEvent=now
    CaveBot.addAction("usewith",id..","..key(p),true)
    last=copy(p)
  end)
  macro(100,poll)
end
function R.isOn() return enabled==true end
function R.enable()
  CaveBot.setOff()
  if enabled==nil then setup() end
  enabled=true
  last,pending,candidate,tried,lastEvent=nil,nil,nil,nil,nil
  CaveBot.Editor.ui.autoRecording:setOn(true)
  add(player:getPosition(),true)
  show("Recording")
end
function R.disable()
  if enabled then
    if not lastEvent and distance(player:getPosition(),last)>0 then add(player:getPosition(),true) end
    enabled=false pending=nil
  end
  CaveBot.Editor.ui.autoRecording:setOn(false)
  CaveBot.save()
  show("Saved")
end

-- Playback keeps the waypoint selected on failure. Never skip to another floor.
local state
local function fail(reason)
  state=nil show(reason)
  return "pause"
end
local function crossing(kind,value,retries)
  local id,x,y,z,closed,opened,dx,dy,dz=value:match("^(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+)$")
  if not dz or tonumber(dz)~=tonumber(z)+(kind=="rope" and -1 or 1) then return fail("Bad crossing") end
  local q={x=tonumber(x),y=tonumber(y),z=tonumber(z)}
  local dest={x=tonumber(dx),y=tonumber(dy),z=tonumber(dz)}
  local p=player:getPosition()
  if distance(p,dest)<=1 then state=nil show("Crossed") return true end
  if p.z~=q.z or distance(p,q)>40 then return fail("Wrong location") end
  if retries==0 or not state or state.value~=value then state={value=value,uses=0,steps=0} end
  if retries>=32 then return fail("Crossing timeout") end
  CaveBot.delay(350)
  if player:isWalking() then return "retry" end
  if distance(p,q)>1 then
    CaveBot.walkTo(q,40,{precision=1})
    return "retry"
  end
  local obj=ground(q)
  if not obj then return fail("Tile missing") end
  local tileId=obj:getId()
  if kind=="dig" and (tileId==tonumber(opened) or (state.uses>0 and tonumber(opened)==0 and tileId~=tonumber(closed) and not dig[tileId])) then
    if state.steps>=3 then return fail("Hole blocked") end
    state.steps=state.steps+1
    CaveBot.walkTo(q,3,{precision=0,ignoreNonPathable=true})
    CaveBot.delay(900)
    return "retry"
  end
  if tileId~=tonumber(closed) then return fail("Tile changed") end
  if state.uses>=3 then return fail("Tool failed") end
  if not tool(kind,tonumber(id),q,obj) then return fail("Check tool "..id) end
  state.uses=state.uses+1
  CaveBot.delay(1200)
  return "retry"
end
CaveBot.registerAction("rope","#8fd6ff",function(v,n)return crossing("rope",v,n)end)
CaveBot.registerAction("dig","#ffca72",function(v,n)return crossing("dig",v,n)end)

function R.blocked()
  show("Blocked: retry")
end
function R.nearest()
  if enabled or CaveBot.isOn() then return show("Stop route first") end
  local p=player:getPosition()
  local best,score
  for _,row in ipairs(CaveBot.actionList:getChildren()) do
    if row.action=="goto" then
      local x,y,z=row.value:match("^(%d+),(%d+),(%d+)")
      if z then
        local q={x=tonumber(x),y=tonumber(y),z=tonumber(z)}
        local d=distance(p,q)
        if d<=15 and (not score or d<score) then
          local path=d==0 and {} or findPath(p,q,20,{precision=0,ignoreCreatures=true})
          if path and (not score or #path<score) then best=row score=#path end
        end
      end
    end
  end
  if not best then return show("No local waypoint") end
  CaveBot.actionList:focusChild(best)
  CaveBot.actionList:ensureChildVisible(best)
  show("Selected nearest")
end
function R.panel()
  notice=UI.Label("Navigation 1.6")
  local mode=UI.Label("")
  if DashboardRows191 then DashboardRows191("Recorder",{notice,mode}) end
  local function refresh()mode:setText(settings.auto and "Auto tools ON" or "Manual tools")end
  refresh()
  R.toggleTools=function()
    settings.auto=not settings.auto candidate=nil tried=nil refresh()
  end
  UI.Button("Auto tools on/off",R.toggleTools)
  UI.Button("Nearest waypoint",R.nearest)
  local function field(name,k)
    UI.Label(name)
    UI.TextEdit(tostring(settings[k]),function(_,text)
      local n=tonumber(text)
      if not n or n<1 or n>65535 or n~=math.floor(n) or n==settings[k=="rope" and "shovel" or "rope"] then
        show("Invalid ID") return
      end
      settings[k]=n tried=nil candidate=nil show("ID "..n)
    end)
  end
  field("Rope ID","rope")
  field("Shovel ID","shovel")
end
