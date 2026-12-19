package.path="desktop/?.lua;"..package.path
local lines={}
local function noop()end
local clock=0
love={graphics={newFont=noop,setBackgroundColor=noop,setFont=noop,setColor=noop,
 rectangle=noop,print=function(s)lines[s]=true end},timer={getTime=function()return clock end}}
local files={}
io.open=function(path,mode)
 assert(mode=="rb")
 return {read=function()return files[path] end,close=noop}
end
dofile("desktop/main.lua")
love.load()
for i=1,2 do
 local path="tibiabot_"..i..".status"
 files[path]="TB1|"..i.."|1|70|30|1|1"
 love.filedropped({getFilename=function()return path end})
 files[path]="TB1|"..i.."|2|7"..i.."|30|1|1"
end
clock=1 love.update(1) love.draw()
assert(lines["71%"] and lines["72%"] and lines.Live)
lines={} clock=7 love.update(6) love.draw()
assert(lines.Stale and not lines["71%"])
love.mousepressed(832,167,1)
love.draw()
assert(lines["1 connected files"])
print("PASS: multi-client display, stale data and detach")
