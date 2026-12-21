local base=arg[1] or "client/cavebot_1.4"
local role,slot=arg[2] or "Paladin",tonumber(arg[3]) or 1
local load=dofile
local c,t=true,true
function setDefaultTab()end
function importStyle()end
UI={Button=function()end}
function dofile(path)
  if path=="/cavebot/cavebot.lua" then
    CaveBot={isOn=function()return c end,setOff=function()c=false end,Recorder={panel=function()end}}
  elseif path=="/targetbot/target.lua" then
    TargetBot={isOn=function()return t end,setOff=function()t=false end}
  end
end
load(base.."/cavebot.lua")
assert(not c and not t)
function dofile(path)return load(base..path)end
storage={}
function macro()return {isOn=function()return false end}end
local function widget()return {setText=function()end}end
UI.Label=widget UI.TextEdit=widget UI.Separator=widget
HuntSection=nil DashboardSections191=nil
dofile("/control.lua")
dofile("/fieldkit.lua")
local F=FieldKit
Combat15={className=function()return role end,isCustom=function()return F.running() end}
Knight={active=function()return false end}
Shop175={armed=function()return false end,busy=function()return false end}
g_game={getContainers=function()return {{}}end,getLocalPlayer=function()return {getName=function()return "Tester" end}end,getAttackingCreature=function()end}
function hppercent()return 100 end
function manapercent()return 90 end
function isInPz()return true end
assert(HuntCommands191.slot()==slot)
local count,lines=F.inspect()
assert(count==0,table.concat(lines," / "))
local page={}
function OpenCards1914(_,r)r.draw(function(k,v)page[k]=v or true end)end
VERSION="1.9.39"
UI.MultilineEditorWindow=function(s)assert(s:find(role) and not s:find("Tester"))end
F.open("Origins checks") assert(page["Idle checks passed"]) page["View report"]()
role="Other" t=true isInPz=nil g_game.getContainers=function()error("missing")end
assert(F.inspect()==4)
F.toggle("Test",function()error("unsafe cast")end)
assert(F.running()) F.turn() assert(not F.running())
F.toggle("Test",function()error("unsafe cast")end)
CaveBot.resetWalking=function()end TargetBot.walkTo=function()end
page["Pause hunt"]() assert(HuntPaused and not F.running() and not t)
print("PASS: restored engines, checks, API failures, report and immediate disarm")
