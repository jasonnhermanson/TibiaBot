-- Read-only snapshot. Never arm an action or expose names or positions.
local F=FieldKit
local title="Origins checks"
local expected,slot="Paladin",1
local function probe(fn)
  local ok,value=pcall(fn)
  if ok then return value end
end
function F.inspect()
  local lines,issues={},0
  local function check(label,ok,value)
    if not ok then issues=issues+1 end
    lines[#lines+1]=(ok and "OK  " or "CHECK  ")..label.."  "..tostring(value or "?")
  end
  local role=probe(function()return Combat15.className()end)
  local actual=probe(function()return HuntCommands191.slot()end)
  check("Class",role==expected,role)
  check("Slot",actual==slot,actual)
  for _,name in ipairs({"Cave","Target"}) do
    local on=probe(function()
      local engine=CaveBot
      if name=="Target" then engine=TargetBot end
      return engine.isOn()
    end)
    check(name,on==false,on==true and "ON" or on==false and "OFF" or "?")
  end
  local zone=probe(isInPz)
  check("Safe zone",zone==true,zone==true and "yes" or zone==false and "outside" or "?")
  local hp=probe(hppercent)
  check("HP",type(hp)=="number" and hp>0 and hp<=100,hp)
  local mp=probe(manapercent)
  check("MP",type(mp)=="number" and mp>=0 and mp<=100,mp)
  local bags=probe(function()
    local n=0
    for _ in pairs(g_game.getContainers()) do n=n+1 end
    return n
  end)
  check("Open containers",bags and bags>0,bags)
  local casting=probe(function()return not not (Combat15.isCustom() or Knight.active())end)
  local trade=probe(function()return Shop175.armed() or Shop175.busy() or false end)
  local function state(v)return v==true and "ON" or v==false and "OFF" or "?" end
  check("Spell controller",casting==false,state(casting))
  check("Shop",trade==false,state(trade))
  check("Kit modules",#F.errors==0,#F.errors==0 and "loaded" or table.concat(F.errors,", "))
  return issues,lines
end
F.register(title,"Refresh in a protection zone. Check class, slot and helpers before starting.",function(add)
  local count,lines=F.inspect()
  add(count==0 and "Idle checks passed" or count.." to review")
  add(expected.." / "..slot)
  add("Pause hunt",function()PauseHunt17() F.open(title)end)
  for _,line in ipairs(lines) do add(line) end
  add("View report",function()
    local _,rows=F.inspect()
    table.insert(rows,1,"TibiaBot "..VERSION.." / "..expected.." / "..slot)
    UI.MultilineEditorWindow(table.concat(rows,"\n"),{title=title,description="Copy for testing. Edits are discarded."},function()end)
  end)
end)
