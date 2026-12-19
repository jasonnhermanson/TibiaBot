TargetBot.Looting = {}
TargetBot.Looting.list = {}

local ui
local items = {}
local containers = {}
local itemsById = {}
local containersById = {}
local dontSave = false

local cheeseId = 3607
local cheeseLimit = 10

local waitTill = 0
local waitingForContainer = nil
local status = ""
local lastFoodConsumption = 0

TargetBot.Looting.setup = function()
  ui = UI.createWidget("TargetBotLootingPanel")
  UI.Container(TargetBot.Looting.onItemsUpdate, true, nil, ui.items)
  UI.Container(TargetBot.Looting.onContainersUpdate, true, nil, ui.containers)

  ui.everyItem.onClick = function()
    ui.everyItem:setOn(not ui.everyItem:isOn())
    TargetBot.save()
  end

  ui.maxDangerPanel.value.onTextChange = function()
    local value = tonumber(ui.maxDangerPanel.value:getText())
    if not value then
      ui.maxDangerPanel.value:setText(0)
    end
    if dontSave then return end
    TargetBot.save()
  end

  ui.minCapacityPanel.value.onTextChange = function()
    local value = tonumber(ui.minCapacityPanel.value:getText())
    if not value then
      ui.minCapacityPanel.value:setText(0)
    end
    if dontSave then return end
    TargetBot.save()
  end
end

TargetBot.Looting.onItemsUpdate = function()
  if dontSave then return end
  TargetBot.save()
  TargetBot.Looting.updateItemsAndContainers()
end

TargetBot.Looting.onContainersUpdate = function()
  if dontSave then return end
  TargetBot.save()
  TargetBot.Looting.updateItemsAndContainers()
end

TargetBot.Looting.update = function(data)
  dontSave = true
  TargetBot.Looting.list = {}
  ui.items:setItems(data["items"] or {})
  ui.containers:setItems(data["containers"] or {})
  ui.everyItem:setOn(data["everyItem"])
  ui.maxDangerPanel.value:setText(data["maxDanger"] or 10)
  ui.minCapacityPanel.value:setText(data["minCapacity"] or 100)
  TargetBot.Looting.updateItemsAndContainers()
  dontSave = false
end

TargetBot.Looting.save = function(data)
  data["items"] = ui.items:getItems()
  data["containers"] = ui.containers:getItems()
  data["maxDanger"] = tonumber(ui.maxDangerPanel.value:getText())
  data["minCapacity"] = tonumber(ui.minCapacityPanel.value:getText())
  data["everyItem"] = ui.everyItem:isOn()
end

TargetBot.Looting.updateItemsAndContainers = function()
  items = ui.items:getItems()
  containers = ui.containers:getItems()
  itemsById = {}
  containersById = {}

  for _, item in ipairs(items) do
    itemsById[item.id] = true
  end

  for _, container in ipairs(containers) do
    containersById[container.id] = true
  end
end

TargetBot.Looting.getStatus = function()
  return status
end

-- Count cheese in equipment slots and visible bags.
-- Exclude the corpse being looted and other bot-opened loot sources.
local function remainingCheeseRoom(source)
  local carried = 0

  for slot = InventorySlotFirst, InventorySlotLast do
    local item = getInventoryItem(slot)
    if item and item:getId() == cheeseId then
      carried = carried + item:getCount()
    end
  end

  for _, bag in pairs(g_game.getContainers()) do
    if bag ~= source and not bag.lootContainer then
      for _, item in ipairs(bag:getItems()) do
        if item:getId() == cheeseId then
          carried = carried + item:getCount()
        end
      end
    end
  end

  return math.max(0, cheeseLimit - carried)
end

TargetBot.Looting.process = function(targets, dangerLevel)
  if (not items[1] and not ui.everyItem:isOn()) or not containers[1] then
    status = ""
    return false
  end

  if dangerLevel > tonumber(ui.maxDangerPanel.value:getText()) then
    status = "High danger"
    return false
  end

  if player:getFreeCapacity() < tonumber(ui.minCapacityPanel.value:getText()) then
    status = "No cap"
    TargetBot.Looting.list = {}
    return false
  end

  local loot = TargetBot.Looting.list[1]
  if not loot then
    status = ""
    return false
  end

  if waitTill > now then
    return true
  end

  local openContainers = g_game.getContainers()
  local lootContainers = TargetBot.Looting.getLootContainers(openContainers)

  if not lootContainers[1] then
    status = "No space"
    return false
  end

  status = "Looting"

  for _, container in pairs(openContainers) do
    if container.lootContainer then
      TargetBot.Looting.lootContainer(lootContainers, container)
      return true
    end
  end

  local pos = player:getPosition()
  local dist = math.max(math.abs(pos.x - loot.pos.x), math.abs(pos.y - loot.pos.y))

  if loot.tries > 30 or loot.pos.z ~= pos.z or dist > 20 then
    table.remove(TargetBot.Looting.list, 1)
    return true
  end

  local tile = g_map.getTile(loot.pos)
  if dist >= 3 or not tile then
    loot.tries = loot.tries + 1
    TargetBot.walkTo(loot.pos, 20, {
      ignoreNonPathable = true,
      precision = 2
    })
    return true
  end

  local corpse = tile:getTopUseThing()
  if not corpse or not corpse:isContainer() then
    table.remove(TargetBot.Looting.list, 1)
    return true
  end

  g_game.open(corpse)
  waitTill = now + 1000
  waitingForContainer = corpse:getId()
  loot.tries = loot.tries + 10
  return true
end

TargetBot.Looting.getLootContainers = function(openContainers)
  local lootContainers = {}
  local openedContainersById = {}
  local toOpen = nil

  for _, container in pairs(openContainers) do
    local id = container:getContainerItem():getId()
    openedContainersById[id] = true

    if containersById[id] and not container.lootContainer then
      if container:getItemsCount() < container:getCapacity() then
        table.insert(lootContainers, container)
      else
        for _, item in ipairs(container:getItems()) do
          if item:isContainer() and containersById[item:getId()] then
            toOpen = {item, container}
            break
          end
        end
      end
    end
  end

  if lootContainers[1] then
    return lootContainers
  end

  if toOpen then
    g_game.open(toOpen[1], toOpen[2])
    waitTill = now + 500
    return lootContainers
  end

  for _, container in pairs(openContainers) do
    local id = container:getContainerItem():getId()
    if not containersById[id] and not container.lootContainer then
      for _, item in ipairs(container:getItems()) do
        if item:isContainer() and containersById[item:getId()] then
          g_game.open(item)
          waitTill = now + 500
          return lootContainers
        end
      end
    end
  end

  for slot = InventorySlotFirst, InventorySlotLast do
    local item = getInventoryItem(slot)
    if item and item:isContainer() and not openedContainersById[item:getId()] then
      g_game.open(item)
      waitTill = now + 500
      return lootContainers
    end
  end

  return lootContainers
end

TargetBot.Looting.lootItem = function(lootContainers, item, allowed)
  if item:isStackable() then
    local count = allowed or item:getCount()

    for _, bag in ipairs(lootContainers) do
      for slot, existing in ipairs(bag:getItems()) do
        if item:getId() == existing:getId() and existing:getCount() < 100 then
          g_game.move(item, bag:getSlotPosition(slot - 1), count)
          waitTill = now + 300
          return
        end
      end
    end
  end

  local bag = lootContainers[1]
  g_game.move(item, bag:getSlotPosition(bag:getItemsCount()), allowed or 1)
  waitTill = now + 300
end

TargetBot.Looting.lootContainer = function(lootContainers, source)
  local nextContainer = nil

  for _, item in ipairs(source:getItems()) do
    local id = item:getId()

    if item:isContainer() and not itemsById[id] then
      nextContainer = item
    elseif itemsById[id] or (ui.everyItem:isOn() and not item:isContainer()) then
      local allowed = nil
      if id == cheeseId then
        allowed = math.min(item:getCount(), remainingCheeseRoom(source))
      end

      -- At the cap, skip this cheese and continue checking the corpse.
      if allowed == nil or allowed > 0 then
        item.lootTries = (item.lootTries or 0) + 1
        if item.lootTries < 5 then
          return TargetBot.Looting.lootItem(lootContainers, item, allowed)
        end
      end
    elseif storage.foodItems and storage.foodItems[1] and lastFoodConsumption + 5000 < now then
      for _, food in ipairs(storage.foodItems) do
        if id == food.id then
          g_game.use(item)
          lastFoodConsumption = now
          return
        end
      end
    end
  end

  if nextContainer then
    nextContainer.lootTries = (nextContainer.lootTries or 0) + 1
    if nextContainer.lootTries < 2 then
      g_game.open(nextContainer, source)
      waitTill = now + 300
      waitingForContainer = nextContainer:getId()
      return
    end
  end

  source.lootContainer = false
  g_game.close(source)
  table.remove(TargetBot.Looting.list, 1)
end

onContainerOpen(function(container, previousContainer)
  if container:getContainerItem():getId() == waitingForContainer then
    container.lootContainer = true
    waitingForContainer = nil
  end
end)

onCreatureDisappear(function(creature)
  if not TargetBot.isOn() or not creature:isMonster() then
    return
  end

  local config = TargetBot.Creature.calculateParams(creature, {})
  if not config.config or config.config.dontLoot then
    return
  end

  local pos = player:getPosition()
  local mpos = creature:getPosition()
  local distance = math.max(math.abs(pos.x - mpos.x), math.abs(pos.y - mpos.y))

  if pos.z ~= mpos.z or distance > 6 then
    return
  end

  local name = creature:getName()
  schedule(20, function()
    if not containers[1] or TargetBot.Looting.list[20] then
      return
    end

    local tile = g_map.getTile(mpos)
    if not tile then return end

    local corpse = tile:getTopUseThing()
    if not corpse or not corpse:isContainer() then return end

    if not findPath(player:getPosition(), mpos, 6, {
      ignoreNonPathable = true,
      ignoreCreatures = true,
      ignoreCost = true
    }) then
      return
    end

    table.insert(TargetBot.Looting.list, {
      pos = mpos,
      creature = name,
      container = corpse:getId(),
      added = now,
      tries = 0
    })
    corpse:setMarked("#000088")
  end)
end)

-- End of looting.lua