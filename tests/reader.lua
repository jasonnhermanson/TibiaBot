local root=arg[1] or "client/cavebot_1.4"
local load=dofile
function dofile(n) return load(root..n) end
dofile("/collection/index.lua")
dofile("/collection/books24.lua")
dofile("/collection/areas25.lua")
dofile("/dashboard/reader.lua")
local seen,regions={},{}
local chapters,origins=0,0
for i,row in ipairs(QuestAreas25) do
  local name=row[1]
  assert(not seen[name] and #row>1 and QuestPlaces25[i])
  seen[name]=true
  if (QuestIndex1912[name] or {})[5] then origins=origins+1 end
  dofile("/collection/books/"..QuestBooks24[name]..".lua")
  assert(QuestBook24.id==QuestBooks24[name])
  for _,ch in ipairs(QuestBook24) do assert(#ch>=3) chapters=chapters+1 end
  for j=2,#row do regions[row[j]]=true end
end
local n=0 for _ in pairs(regions) do n=n+1 end
for k in pairs(QuestBooks24) do assert(seen[k]) end
assert(n==35 and #QuestAreas25==390 and chapters==4902 and origins==13)
local widgets,search={},nil
local function widget(kind)
  local v={kind=kind,text="",width=0,height=0}
  for _,field in ipairs({"Width","Height","Text","Color","BackgroundColor","MarginLeft","MarginTop","Tooltip","ImageSource"}) do
    local key=field:lower()
    v["set"..field]=function(self,x) self[key]=x end
    v["get"..field]=function(self) return self[key] end
  end
  function v:hide() self.visible=false end
  function v:show() self.visible=true end
  function v:raise() end
  if kind=="AtlasSearch" then search=v end
  widgets[#widgets+1]=v
  return v
end
function importStyle(file) assert(io.open(root..file)):close() end
UI={createWidget=widget}
local w=widget("window")
w.width=906 w.height=750 w.foot=widget("foot")
local p={routes1912={},guideChecks24={}}
local owner=p
Collections18={library=function() if owner then return {p=owner,commit=function()end} end end}
local home
local s=QuestReader25(w,function(v) home=v end)
local function find(str)
  for _,v in ipairs(widgets) do if v.visible and v.text:sub(1,#str)==str then return v end end
  error(str.." missing, "..w.foot.text)
end
local function click(str) find(str).onClick() end
local function query(str) search:setText(str) search.onTextChange() end
s.open("Knight")
find("QUESTS     390")
click("Origins") find("QUESTS     13")
click("All regions")
s.turn(1)
click("Yalahar  (")
find("Blood Brothers")
click("All") query("Vengoth") find("Blood Brothers")
local opened
g_platform={openUrl=function(url) opened=url end}
click("Map") assert(opened=="https://tibiamaps.io/map#32953,31487,6:2")
click("Check step 1")
assert(p.reader25["Blood Brothers"][QuestBook24[1][1]].step1)
assert(not next(p.routes1912) and not next(p.guideChecks24))
click("Focus") assert(not search.visible)
click("1 / 27") click("2   ") find("2 / 27")
click("Browse") query("zzzzzzzzz") find("No matches")
query("") click("Classic") assert(not home and not s.visible)
s.open("Knight") click("Active") find("QUESTS     1 /")
w.width=540 w.height=430 s.refresh()
assert(s.total>1)
for i=1,15 do s.turn(1) assert(s.visible,w.foot.text) end
owner={routes1912={}} s.refresh() assert(home and not s.visible)
s.open("Druid") click("Active") find("No matches")
owner=nil s.refresh() assert(not s.visible)
print("PASS: 390 guides, 35 regions, search, Origins, chapters, step isolation, focus, paging and logout")
owner=p
s.open("Knight","The Pits of Inferno")
find("The Pits of Inferno")
s.close()
