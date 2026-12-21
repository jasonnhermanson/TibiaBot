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

-- Tibia Origins / TargetBot 1.3. Modes apply to all profiles in this storage.
-- Edit the tier names here if your world uses different labels.
local tiers = {normal=0, common=0.5, uncommon=1, rare=2, epic=3,
               legendary=4, mythic=5, mythical=5, divine=6}
-- Only add numeric mappings after verifying them in your client.
local numeric = {}
local modes = {"Rare+", "Rare only", "Any roll", "List + rolls", "Original", "List + Rare+"}
local mode = storage.rareLootMode or 6
if not modes[mode] then mode = 6 end
local pending, nextLook, readout = nil, 0, nil

local function field(item, key)
  local function read()
    local f = item[key]
    if type(f) == "function" then return f(item) end
  end
  if not pcall then return read() end
  local ok, value = pcall(read)
  if ok then return value end
end

local function stripTime(s)
  return (s:gsub("^%s*%d%d?:%d%d:%d%d%s+", ""):gsub("^%s*%d%d?:%d%d%s+", ""))
end

local function parse(text)
  if type(text) ~= "string" then return end
  local s = text:lower():gsub("<[^>]+>", ""):gsub("{([^{}|]+)|[^{}]+}", "%1")
  local label = s:match("%f[%a]rarity%s*[:=]?[ %[%(%-]*([%a]+)")
  if label and tiers[label] then return label end
  for tag in s:gmatch("%[([%a]+)%]") do
    if tiers[tag] then return tag end
  end
  for line in s:gmatch("[^\r\n]+") do
    local clean = stripTime(line):gsub("^%s+", ""):gsub("^you see%s+", ""):gsub("^an?%s+", "")
    local word = clean:match("^([%a]+)%f[^%a]")
    if tiers[word] then return word end
    local suffix = clean:match("%((%a+)%)%.?%s*$")
    if tiers[suffix] then return suffix end
    break
  end
end

local function rarity(item)
  for _, key in ipairs({"getRarityName","getRarity","getTooltip","getDescription","getName"}) do
    local value = field(item, key)
    local label = numeric[value] or parse(value)
    if label then return label end
  end
end

-- Read available metadata only. Never request a Look while sorting bags.
function TargetBot.Looting.visibleTier(item)
  local label=rarity(item)
  return label and tiers[label],label
end

local function report(item, result)
  if readout then readout:setText(item:getId() .. " | " .. result) end
end

-- Look messages have no unique request ID. Only wait for one item at a time.
local canLook = type(onTextMessage) == "function" and type(g_game.look) == "function"
if canLook then
  onTextMessage(function(_, text)
    local p = pending
    if not p or p.done or now >= p.deadline or type(text) ~= "string" then return end
    local s = stripTime(text:lower())
    if not s:match("^%s*you see%s") then return end
    local name = field(p.item,"getName")
    if type(name) == "string" and #name > 0 then
      local line = s:match("[^\r\n]+") or ""
      local key = name:lower():gsub("([^%w])","%%%1")
      if not line:find("%f[%w]" .. key .. "%f[%W]") and not (name:find("^%W") and line:find(name:lower(),1,true)) then return end
    end
    -- Origins: "You see a legendary scarf (Arm:1)." Bonus lines are not tiers.
    p.result, p.done = parse(s:match("[^\r\n]+")) or parse(s:match("[Rr]arity%s*[:=][^\r\n]*")), true
  end)
end

local function inspect(source, item, slot)
  if item.rareChecked then return item.rareLabel end
  local label = rarity(item)
  if not label and canLook then
    if pending and (pending.item ~= item or pending.source ~= source or pending.slot ~= slot) then
      nextLook = math.max(nextLook, pending.deadline)
      pending = nil
    end
    if not pending then
      if now < nextLook then return nil, true end
      pending = {item=item, source=source, slot=slot, deadline=now+1100}
      nextLook = now + 350
      if pcall then
        local ok, result = pcall(g_game.look, item)
        if not ok or result == false then pending.done = true end
      else
        g_game.look(item)
      end
      return nil, true
    end
    if not pending.done and now < pending.deadline then return nil, true end
    label = pending.result
    if not pending.done then nextLook = now + 400 end
  end
  pending = nil
  item.rareChecked, item.rareLabel = true, label
  report(item, label or "No tier detected")
  return label
end

local function syncEveryItem()
  if ui and ui.everyItem.setEnabled then ui.everyItem:setEnabled(mode == 5) end
end

local function rarePanel()
  local button
  button = UI.Button("Loot: " .. modes[mode], function()
    mode = mode % #modes + 1
    storage.rareLootMode = mode
    pending = nil
    button:setText("Loot: " .. modes[mode])
    syncEveryItem()
  end)
  if button and button.setTooltip then button:setTooltip("Cycle loot modes. Only Original uses Loot every item. List + Rare+ keeps your item list and adds rare or better gear.") end
  readout = UI.Label("Last rarity check")
end

TargetBot.Looting.setup = function()
  rarePanel()
  ui = UI.createWidget("TargetBotLootingPanel")
  UI.Container(TargetBot.Looting.onItemsUpdate, true, nil, ui.items)
  UI.Container(TargetBot.Looting.onContainersUpdate, true, nil, ui.containers)

  syncEveryItem()
  ui.everyItem.onClick = function()
    if mode ~= 5 then return end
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
  pending = nil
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
  if (mode == 5 and not items[1] and not ui.everyItem:isOn()) or not containers[1] then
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

  for slot, item in ipairs(source:getItems()) do
    local id = item:getId()
    local listed = (mode == 4 or mode == 5 or mode == 6) and itemsById[id]
    local collect = listed or (mode == 5 and ui.everyItem:isOn() and not item:isContainer())
    if not collect and mode ~= 5 and not item:isContainer() and not item:isStackable() then
      local label, waiting = inspect(source, item, slot)
      if waiting then return end
      local rank = tiers[label] or 0
      collect = (mode == 2 and rank == 2) or ((mode == 3 or mode == 4) and rank > 0)
             or ((mode == 1 or mode == 6) and rank >= 2)
    end
    if collect and FieldKit and FieldKit.allowLoot and not item:isContainer() then
      local ok,allow=pcall(FieldKit.allowLoot,item,tiers[item.rareLabel or rarity(item)] or -1)
      if ok and not allow then collect=false end
    end
    if item:isContainer() and not listed then
      nextContainer = item
    elseif collect then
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

  pending = nil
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