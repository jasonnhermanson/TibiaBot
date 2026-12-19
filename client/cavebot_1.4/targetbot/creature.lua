TargetBot.Creature = {}
TargetBot.Creature.configsCache = {}
TargetBot.Creature.cached = 0

TargetBot.Creature.resetConfigs = function()
  TargetBot.targetList:destroyChildren()
  TargetBot.Creature.resetConfigsCache()
end

-- Names are literals except * (any sequence) and ? (zero or one byte).
-- Avoid generating a huge regular expression for comma-separated names.
local C = TargetBot.Creature
local exact, patterns
local function clean(s) return s:gsub("^%s+",""):gsub("%s+$",""):lower() end
function C.caption(name)
  if #name <= 60 then return name end
  return name:sub(1,54) .. "..."
end

local function matches(pattern, name)
  if pattern == "*" then return true end
  local ok = {[0]=true}
  for i=1,#pattern do
    local ch = pattern:sub(i,i)
    if ch == "*" then
      for j=1,#name do ok[j] = ok[j] or ok[j-1] end
    elseif ch == "?" then
      for j=#name,1,-1 do ok[j] = ok[j] or ok[j-1] end
    else
      for j=#name,1,-1 do ok[j] = ok[j-1] and ch == name:sub(j,j) end
      ok[0] = false
    end
  end
  return ok[#name]
end

function C.resetConfigsCache()
  exact,patterns=nil,nil
  C.configsCache={}
  C.cached=0
end

local function build()
  exact,patterns={},{}
  for i,widget in ipairs(TargetBot.targetList:getChildren()) do
    local row={config=widget.value,order=i}
    for token in widget.value.name:gmatch("[^,]+") do
      local key=clean(token)
      if key:find("[*?]") then
        patterns[#patterns+1]={key=key,row=row}
      elseif key~="" then
        local bucket=exact[key] or {}
        bucket[#bucket+1]=row
        exact[key]=bucket
      end
    end
  end
end

function C.getConfigs(creature)
  if not creature then return {} end
  local name=clean(creature:getName())
  if name=="" then return {} end
  if not exact then build() end
  if C.configsCache[name] then return C.configsCache[name] end
  local rows,seen,result={},{},{}
  local function add(row)
    if not seen[row] then rows[#rows+1]=row seen[row]=true end
  end
  for _,row in ipairs(exact[name] or {}) do add(row) end
  for _,p in ipairs(patterns) do
    if not seen[p.row] and matches(p.key,name) then add(p.row) end
  end
  table.sort(rows,function(a,b)return a.order<b.order end)
  for i,row in ipairs(rows) do result[i]=row.config end
  if C.cached>=512 then C.configsCache={} C.cached=0 end
  C.configsCache[name]=result
  C.cached=C.cached+1
  return result
end

function C.validList(data)
  if type(data)~="table" or type(data.targeting)~="table" then return false end
  local size,wild=0,0
  if #data.targeting>256 then return false end
  for _,row in ipairs(data.targeting) do
    if type(row)~="table" or type(row.name)~="string" or not row.name:find("[^,%s]") then return false end
    size=size+#row.name
    if size>262144 then return false end
    for token in row.name:gmatch("[^,]+") do
      if token:find("[*?]") then
        wild=wild+1
        if wild>128 or #token>96 then return false end
      end
    end
  end
  return true
end

TargetBot.Creature.addConfig = function(config, focus)
  if type(config) ~= 'table' or type(config.name) ~= 'string' then
    return error("Invalid targetbot creature config (missing name)")
  end
  TargetBot.Creature.resetConfigsCache()

  config.regex=nil
  config.priority=tonumber(config.priority) or 1
  config.danger=tonumber(config.danger) or 1
  config.maxDistance=tonumber(config.maxDistance) or 5

  local widget = UI.createWidget("TargetBotEntry", TargetBot.targetList)
  widget:setText(C.caption(config.name))
  widget.value = config

  widget.onDoubleClick = function(entry) -- edit on double click
    schedule(20, function() -- schedule to have correct focus
      TargetBot.Creature.edit(entry.value, function(newConfig)
        entry:setText(C.caption(newConfig.name))
        entry.value = newConfig
        TargetBot.Creature.resetConfigsCache()
        TargetBot.save()
      end)
    end)
  end

  if focus then
    widget:focus()
    TargetBot.targetList:ensureChildVisible(widget)
  end
  return widget
end

TargetBot.Creature.calculateParams = function(creature, path)
  local configs = TargetBot.Creature.getConfigs(creature)
  local priority = 0
  local danger = 0
  local selectedConfig = nil
  for _, config in ipairs(configs) do
    local config_priority = TargetBot.Creature.calculatePriority(creature, config, path)
    if config_priority > priority then
      priority = config_priority
      danger = TargetBot.Creature.calculateDanger(creature, config, path)
      selectedConfig = config
    end
  end
  return {
    config = selectedConfig,
    creature = creature,
    danger = danger,
    priority = priority
  }
end

TargetBot.Creature.calculateDanger = function(creature, config, path)
  -- config is based on creature_editor
  return config.danger
end
