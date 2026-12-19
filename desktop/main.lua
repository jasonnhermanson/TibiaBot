local Feed=require("feed")
local g=love.graphics
local rows,fonts={},{}
local hint="Drop a tibiabot_N.status file here to add a client."
local clock,first=0,1
local ink={.91,.94,.97}
local muted={.59,.68,.75}
local mint={.33,.86,.72}
local red={1,.46,.41}
local function text(s,x,y,size,color)
  g.setFont(fonts[size or 15])
  g.setColor(color or ink)
  g.print(s,x,y)
end
local function box(x,y,w,h,color,r)
  g.setColor(color)
  g.rectangle("fill",x,y,w,h,r or 7,r or 7)
end
local function bar(x,y,n,color)
  box(x,y,120,7,{.19,.24,.30},3)
  if n>0 then box(x,y,1.2*n,7,color,3) end
  text(n.."%",x,y-24,15)
end
function love.load()
  for _,s in ipairs({13,15,19,30}) do fonts[s]=g.newFont(s) end
  g.setBackgroundColor(.046,.07,.10)
end
local function read(path)
  local f=io.open(path,"rb")
  if not f then return nil end
  local raw=f:read(97)
  f:close()
  return raw
end
function love.filedropped(file)
  local path=file:getFilename()
  local slot=tonumber(path:match("tibiabot_(%d+)%.status$"))
  if not slot then hint="Choose a tibiabot_N.status file." return end
  local raw=read(path)
  local sample=Feed.parse(raw)
  if not sample or slot~=sample.slot then hint="Invalid snapshot. Check the client export." return end
  for _,row in ipairs(rows) do
    if row.slot==slot then hint="Slot already present. Select a different slot in the client." return end
  end
  local row={path=path,slot=slot}
  Feed.update(row,raw,love.timer.getTime())
  rows[#rows+1]=row
  first=math.max(1,#rows-4)
  hint="Drop another slot to add a client. Scroll to see more."
end
function love.update(dt)
  clock=clock+dt
  if clock<.5 then return end
  clock=0
  for _,r in ipairs(rows) do Feed.update(r,read(r.path),love.timer.getTime()) end
end
function love.wheelmoved(_,y)
  first=math.max(1,math.min(math.max(1,#rows-4),first-math.floor(y)))
end
function love.mousepressed(x,y,b)
  if b~=1 or x<814 or x>859 or y<150 then return end
  local offset=math.floor((y-150)/79)
  local i=first+offset
  if offset<5 and rows[i] and (y-150)%79<69 then
    table.remove(rows,i)
    first=math.max(1,math.min(first,#rows-4))
    hint="Removed from view. Client settings are unchanged."
  end
end
function love.draw()
  text("TIBIABOT    /    1.4",32,24,13,mint)
  text("Client monitor",30,47,30)
  text(#rows.." connected files",708,58,15,muted)
  for _,h in ipairs({{"SLOT",48},{"HEALTH",176},{"MANA",344},{"CAVE",518},{"TARGET",606},{"FEED",710}}) do
    text(h[1],h[2],119,13,muted)
  end
  if #rows==0 then
    box(30,150,840,385,{.08,.12,.16})
    text("Waiting for a client",353,288,19)
    text("Enable Export in Main, then drag the status file into this window.",217,328,15,muted)
  end
  for i=first,math.min(#rows,first+4) do
    local r=rows[i]
    local a,y=r.sample,150+(i-first)*79
    box(30,y,840,69,{.08,.12,.16})
    text(string.format("%02d",r.slot),49,y+22,19)
    if r.state=="Live" then
      bar(176,y+45,a.hp,a.hp<35 and red or mint)
      bar(344,y+45,a.mp,{.40,.65,1})
      text(a.walk and "On" or "Off",519,y+25)
      text(a.aim and "On" or "Off",607,y+25)
    else text("No current sample",176,y+25,15,muted) end
    text(r.state,710,y+25,15,r.state=="Live" and mint or red)
    text("x",831,y+21,19,muted)
  end
  text(hint,32,562,15,muted)
  text("READ ONLY",773,565,13,mint)
end
