local base="client/cavebot_1.4"
local loadFile=dofile
function dofile(path) return loadFile(base..path) end
storage={}
local character="Pally"
g_game={getLocalPlayer=function()return {getName=function()return character end}end}
function setDefaultTab()end
function macro()end
function HuntSection()return function()end end
function onTextMessage()end
UI={Label=function()return {setText=function()end}end,Button=function()return {setText=function()end}end}
dofile("/collections.lua")
dofile("/collection/routes23.lua")
local rows={}
rootWidget={getId=function()return "questlogwindow" end,getChildren=function()return rows end}
local function setRows(...)
 rows={}
 for i,label in ipairs({...}) do
   local text=label
   rows[i]={getText=function()return text end}
 end
end
local C=Collections18
local name="Blood Brothers"
local mission="Mission 1: Gaining Trust (completed)"
local done=name.." (completed)"
setRows(done)
C.pollLog() C.pollLog()
local p=storage.collections18.pally
p.routes1912=p.routes1912 or {}
assert(not p.routes1912[name],"Auto log should start disabled")
p.autoLog23=true
local r={m1=true}
p.routes1912[name]=r
setRows(mission)
C.pollLog() C.pollLog()
assert(not p.missionLog23 or not p.missionLog23[name.."#1"])
setRows(name,mission)
C.pollLog() C.pollLog()
assert(p.missionLog23[name.."#1"] and not r.started and r.m1)
setRows(name,done)
C.pollLog() C.pollLog()
assert(not r.finished)
setRows(done)
C.pollLog()
assert(not r.finished)
C.pollLog()
assert(r.finished and r.m1)
r.finished=false
C.pollLog() C.pollLog()
assert(not r.finished and r.m1)
character="Knight"
C.pollLog() C.pollLog()
assert(not (storage.collections18.knight.routes1912 or {})[name])
print("PASS",base)
