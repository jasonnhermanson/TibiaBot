-- Independent of module load order. Access 1.3 globals only from callbacks.
setDefaultTab("Main")
HuntPaused = false
local status = UI.Label("Checking engines")
local function ready()
  return CaveBot and CaveBot.isOn and TargetBot and TargetBot.isOn
end
local function flags()
  return CaveBot.isOn() and 1 or 0, TargetBot.isOn() and 1 or 0
end
local function pause()
  HuntPaused = true
  if FieldKit and FieldKit.disarm then FieldKit.disarm("Paused") end
  if not ready() then return end
  if Rookstayer and Rookstayer.active() then Rookstayer.stopChase() end
  CaveBot.setOff()
  TargetBot.setOff()
  CaveBot.resetWalking()
  TargetBot.walkTo(nil)
  local me = g_game.getLocalPlayer()
  if me and me.stopAutoWalk then me:stopAutoWalk() end
  local enemy = g_game.getAttackingCreature()
  if enemy and enemy:isMonster() then g_game.cancelAttack() end
end
PauseHunt17=pause
UI.Button("Pause hunt", pause)
local function startBoth()
  if not ready() then return end
  if CaveBot.Recorder and CaveBot.Recorder.isOn() then
    status:setText("Finish recording")
    return
  end
  HuntPaused = false
  TargetBot.setOn()
  CaveBot.setOn()
end
UI.Button("Start both",startBoth)
local function targetOnly()
  if not ready() then return end
  if CaveBot.Recorder and CaveBot.Recorder.isOn() then return status:setText("Finish recording") end
  CaveBot.setOff()
  CaveBot.resetWalking()
  HuntPaused = false
  TargetBot.setOn()
end
UI.Button("Target only",targetOnly)
HuntCommands191={start=startBoth,pause=pause,target=targetOnly}
if DashboardSections191 then
  local toggle=UI.Button("Targeting",function()HuntCommands191.toggle()end)
  function HuntCommands191.toggle()
    if not ready() then return end
    if TargetBot.isOn() then
      if Rookstayer and Rookstayer.active() then Rookstayer.stopChase() end
      TargetBot.setOff()
    elseif not (CaveBot.Recorder and CaveBot.Recorder.isOn()) then
      HuntPaused=false
      TargetBot.setOn()
    end
  end
  macro(1000,function()
    if not ready() or not toggle then return end
    local on=TargetBot.isOn()
    toggle:setText(on and "Targeting ON" or "Targeting OFF")
    if toggle.setColor then toggle:setColor(on and "#77ff99" or "#ff8585") end
  end)
end

-- Optional, one-way telemetry. No names, coordinates, chat or credentials.
-- Require an explicit opt-in after every reload.
UI.Separator()
local closeSection=HuntSection and HuntSection("Monitor") or function()end
UI.Label("Monitor slot 1-99")
local slot, exporting, seq = tonumber(storage.monitorSlot) or 1, false, 0
function HuntCommands191.slot() return slot end
UI.Label("Profile slot "..slot)
local note = UI.Label("Export off")
UI.TextEdit(tostring(slot), function(_,value)
  exporting = false
  slot = tonumber(value)
  if not slot or slot < 1 or slot > 99 or slot ~= math.floor(slot) then
    slot = nil
    note:setText("Invalid slot")
    return
  end
  storage.monitorSlot = slot
  note:setText("Export off")
end)
UI.Button("Export on / off", function()
  if not slot then return end
  exporting = not exporting
  note:setText(exporting and "Starting" or "Export off")
end)
local function snapshot(c,t)
  if not g_resources or not g_resources.writeFileContents then return false end
  seq = seq + 1
  local path = "/tibiabot_" .. slot .. ".status"
  local line = table.concat({"TB1",slot,seq,math.floor(hppercent()),math.floor(manapercent()),c,t},"|")
  return g_resources.writeFileContents(path,line) ~= false
end
macro(1000,function()
  if not ready() or not g_game.getLocalPlayer() then return end
  local c,t = flags()
  if c+t>0 then HuntPaused=false end
  status:setText("Cave "..(c==1 and "on" or "off").." / Aim "..(t==1 and "on" or "off"))
  if exporting then
    local ok, written = pcall(snapshot,c,t)
    if not ok or not written then
      exporting=false
      note:setText("Export unavailable")
    else
      note:setText("Slot "..slot.." / "..seq)
    end
  end
end)

closeSection()
