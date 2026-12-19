-- No-vocation combat policy. The slot number is stable across 1.6.x.
local R={}
Rookstayer=R
local cfg=storage.rook16 or {chase=false,rest=true}
storage.rook16=cfg
local resting=false
function R.active()
  return storage.combat15 and storage.combat15.slot==6
end
function R.hold()
  if not R.active() or not cfg.rest then resting=false return false end
  local hp=hppercent()
  if hp<=40 then resting=true elseif hp>=70 then resting=false end
  return resting
end
function R.range()
  if cfg.chase and not R.hold() then return 4 end
  return 1
end
function R.walk(creature)
  if R.range()==1 or player:isWalking() then return end
  local q=creature:getPosition()
  if not q then return end
  local p=player:getPosition()
  if p.z~=q.z or math.max(math.abs(p.x-q.x),math.abs(p.y-q.y))<=1 then return end
  TargetBot.walkTo(q,4,{precision=1,ignoreNonPathable=false})
end
setDefaultTab("Main")
local finish=HuntSection("Rookstayer")
local mode=UI.Label("")
local health=UI.Label("")
local function refresh()
  mode:setText(cfg.chase and "Chase up to 4" or "Adjacent only")
  health:setText(not cfg.rest and "Rest off" or (resting and "Rest until 70%" or "Rest at 40%"))
end
UI.Button("Toggle short chase",function()cfg.chase=not cfg.chase refresh()end)
UI.Button("Toggle HP rest",function()cfg.rest=not cfg.rest resting=false refresh()end)
UI.Label("Weapon attacks")
refresh()
macro(250,function()
  local was=resting
  if g_game.getLocalPlayer() then R.hold() end
  if health.setText and (was~=resting or R.active()) then refresh() end
end)
finish()
