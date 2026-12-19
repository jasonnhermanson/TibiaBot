local targetbotMacro = nil
local config = nil
local lastAction = 0
local cavebotAllowance = 0
local lureEnabled = true

-- ui
local configWidget = UI.Config()
local ui = UI.createWidget("TargetBotPanel")

ui.list = ui.listPanel.list -- shortcut
TargetBot.targetList = ui.list
TargetBot.Looting.setup()

ui.status.left:setText("Status:")
ui.status.right:setText("Off")
ui.target.left:setText("Target:")
ui.target.right:setText("-")
ui.config.left:setText("Config:")
ui.config.right:setText("-")
ui.danger.left:setText("Danger:")
ui.danger.right:setText("0")

ui.editor.debug.onClick = function()
  local on = ui.editor.debug:isOn()
  ui.editor.debug:setOn(not on)
  if on then
    for _, spec in ipairs(getSpectators()) do
      spec:clearText()
    end
  end
end

local anyMonster={name="Battle list",priority=1,danger=1,maxDistance=12}
-- main loop, controlled by config
targetbotMacro = macro(100, function()
  local pos = player:getPosition()
  -- Keep ranged targets visible in crowds. Filter by cached rules before pathfinding.
  local rook=Rookstayer and Rookstayer.active()
  local battle=rook and Rookstayer.battle()
  local creatures = rook and getSpectators() or g_map.getSpectatorsInRange(pos, false, 6, 6)
  local limit=rook and Rookstayer.range() or 7
  local highestPriority = 0
  local dangerLevel = 0
  local targets = 0
  local highestPriorityParams = nil
  local distant,blocked=false,false
  TargetBot.waitReason=nil
  for i, creature in ipairs(creatures) do
    local path
    if creature:isMonster() and creature:getHealthPercent() > 0 and
       not (Collections18 and Collections18.skip(creature:getName())) and
       (battle or #TargetBot.Creature.getConfigs(creature)>0) then
      local dest = creature:getPosition()
      if dest and dest.z == pos.z then
        if not rook or math.max(math.abs(pos.x-dest.x),math.abs(pos.y-dest.y))<=limit then
          path = findPath(pos, dest, limit, {ignoreLastCreature=true, ignoreNonPathable=not rook, ignoreCost=true})
          if not path then blocked=true end
        else
          distant=true
        end
      end
    end
    if path then
      local params
      if battle and #TargetBot.Creature.getConfigs(creature)==0 then
        params={creature=creature,config=anyMonster,danger=1,
          priority=TargetBot.Creature.calculatePriority(creature,anyMonster,path)}
      else
        params=TargetBot.Creature.calculateParams(creature,path)
      end
      if rook then params.rookStep=path[1] end
      dangerLevel = dangerLevel + params.danger
      if params.priority > 0 then
        targets = targets + 1
        if params.priority > highestPriority or (rook and params.priority==highestPriority
          and highestPriorityParams and #path<highestPriorityParams.steps) then
          params.steps=#path
          highestPriority = params.priority
          highestPriorityParams = params
        end
        if ui.editor.debug:isOn() then
          creature:setText(TargetBot.Creature.caption(params.config.name) .. "\n" .. params.priority)
        end
      end
    end
  end

  -- reset walking
  TargetBot.walkTo(nil)

  -- looting
  local looting = TargetBot.Looting.process(targets, dangerLevel)
  local lootingStatus = TargetBot.Looting.getStatus()

  ui.danger.right:setText(dangerLevel)
  if highestPriorityParams and not isInPz() then
    ui.target.right:setText(highestPriorityParams.creature:getName())
    ui.config.right:setText(TargetBot.Creature.caption(highestPriorityParams.config.name))
    TargetBot.Creature.attack(highestPriorityParams, targets, looting)
    if lootingStatus:len() > 0 then
      TargetBot.setStatus("Attack & " .. lootingStatus)
    elseif cavebotAllowance > now then
      TargetBot.setStatus("Luring using CaveBot")
    else
      TargetBot.setStatus("Attacking")
      if not lureEnabled then
        TargetBot.setStatus("Attacking (luring off)")
      end
    end
    TargetBot.walk()
    lastAction = now
    return
  end

  ui.target.right:setText("-")
  ui.config.right:setText("-")
  if looting then
    TargetBot.walk()
    lastAction = now
  end
  if lootingStatus:len() > 0 then
    TargetBot.setStatus(lootingStatus)
  else
    if distant and rook and not Rookstayer.chasing() then
      TargetBot.waitReason="Chase OFF | Target beyond melee"
    elseif blocked then TargetBot.waitReason="No path within target range"
    elseif distant then TargetBot.waitReason="Outside target range"
    else TargetBot.waitReason="Waiting for eligible target" end
    TargetBot.setStatus("Waiting")
  end
end)

-- config, its callback is called immediately, data can be nil
config = Config.setup("targetbot_configs", configWidget, "json", function(name, enabled, data)
  if not enabled and Rookstayer and Rookstayer.chasing() then Rookstayer.stopChase() end
  if not TargetBot.Creature.validList(data) then
    TargetBot.Creature.resetConfigs()
    ui.status.right:setText(data and "Check list" or "Off")
    return targetbotMacro.setOff()
  end
  TargetBot.Creature.resetConfigs()
  for _, value in ipairs(data["targeting"] or {}) do
    TargetBot.Creature.addConfig(value)
  end
  TargetBot.Looting.update(type(data.looting)=="table" and data.looting or {})

  -- add configs
  if enabled then
    ui.status.right:setText("On")
  else
    ui.status.right:setText("Off")
  end

  targetbotMacro.setOn(enabled)
  targetbotMacro.delay = nil
  lureEnabled = true
end)

-- setup ui
ui.editor.buttons.add.onClick = function()
  TargetBot.Creature.edit(nil, function(newConfig)
    TargetBot.Creature.addConfig(newConfig, true)
    TargetBot.save()
  end)
end

ui.editor.buttons.edit.onClick = function()
  local entry = ui.list:getFocusedChild()
  if not entry then return end
  TargetBot.Creature.edit(entry.value, function(newConfig)
    entry:setText(TargetBot.Creature.caption(newConfig.name))
    entry.value = newConfig
    TargetBot.Creature.resetConfigsCache()
    TargetBot.save()
  end)
end

TargetBot.dashboardAdd=ui.editor.buttons.add.onClick
TargetBot.dashboardEdit=ui.editor.buttons.edit.onClick
ui.editor.buttons.remove.onClick = function()
  local entry = ui.list:getFocusedChild()
  if not entry then return end
  entry:destroy()
  TargetBot.Creature.resetConfigsCache()
  TargetBot.save()
end

-- public function, you can use them in your scripts
TargetBot.isActive = function() -- return true if attacking or looting takes place
  return lastAction + 300 > now
end

TargetBot.isCaveBotActionAllowed = function()
  return cavebotAllowance > now
end

TargetBot.readStatus = function() return ui.status.right:getText() end

TargetBot.setStatus = function(text)
  return ui.status.right:setText(text)
end

TargetBot.isOn = function()
  return config.isOn()
end

TargetBot.isOff = function()
  return config.isOff()
end

TargetBot.setOn = function(val)
  if val == false then
    return TargetBot.setOff(true)
  end
  config.setOn()
end

TargetBot.setOff = function(val)
  if val == false then
    return TargetBot.setOn(true)
  end
  config.setOff()
end

TargetBot.delay = function(value)
  targetbotMacro.delay = now + value
end

TargetBot.save = function()
  local data = {targeting={}, looting={}}
  for _, entry in ipairs(ui.list:getChildren()) do
    table.insert(data.targeting, entry.value)
  end
  TargetBot.Looting.save(data.looting)
  config.save(data)
end

TargetBot.allowCaveBot = function(time)
  cavebotAllowance = now + time
end

TargetBot.disableLuring = function()
  lureEnabled = false
end

TargetBot.enableLuring = function()
  lureEnabled = true
end

-- attacks
local lastSpell = 0
local lastAttackSpell = 0

TargetBot.saySpell = function(text, delay)
  if type(text) ~= 'string' or text:len() < 1 then return end
  if not delay then delay = 500 end
  if lastSpell + delay < now then
    -- Rook healing already reserves a shared cooldown through Combat15.heal().
    if g_game.getProtocolVersion() < 1090 and not (Combat15 and Rookstayer and Rookstayer.active()) then
      lastAttackSpell = now
    end
    say(text)
    if Combat15 then Combat15.heal() end
    lastSpell = now
    return true
  end
  return false
end

TargetBot.sayAttackSpell = function(text, delay)
  if Combat15 and (Combat15.isCustom() or Combat15.reason()) then return false end
  if type(text) ~= 'string' or text:len() < 1 then return end
  if not delay then delay = 2000 end
  if lastAttackSpell + delay < now then
    say(text)
    if Combat15 then Combat15.sent(delay) end
    lastAttackSpell = now
    return true
  end
  return false
end

local lastItemUse = 0
local lastRuneAttack = 0

TargetBot.useItem = function(item, subType, target, delay)
  if not delay then delay = 200 end
  if lastItemUse + delay < now then
    local thing = g_things.getThingType(item)
    if not thing or not thing:isFluidContainer() then
      subType = g_game.getClientVersion() >= 860 and 0 or 1
    end
    if g_game.getClientVersion() < 780 then
      local tmpItem = g_game.findPlayerItem(item, subType)
      if not tmpItem then return end
      g_game.useWith(tmpItem, target, subType) -- using item from bp
    else
      g_game.useInventoryItemWith(item, target, subType) -- hotkey
    end
    lastItemUse = now
  end
end

TargetBot.useAttackItem = function(item, subType, target, delay)
  if not delay then delay = 2000 end
  if Combat15 and (Combat15.isCustom() or Combat15.reason()) then return false end
  if lastRuneAttack + delay < now then
    local thing = g_things.getThingType(item)
    if not thing or not thing:isFluidContainer() then
      subType = g_game.getClientVersion() >= 860 and 0 or 1
    end
    if g_game.getClientVersion() < 780 then
      local tmpItem = g_game.findPlayerItem(item, subType)
      if not tmpItem then return end
      g_game.useWith(tmpItem, target, subType) -- using item from bp
    else
      g_game.useInventoryItemWith(item, target, subType) -- hotkey
    end
    lastRuneAttack = now
    if Combat15 then Combat15.sent(delay) end
    return true
  end
end

TargetBot.canLure = function()
  return lureEnabled
end
