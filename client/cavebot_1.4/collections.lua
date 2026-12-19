-- Local observations are deliberately separate from server-confirmed progress.
setDefaultTab("Main")
dofile("/collection/regions.lua")
local C={}
Collections18=C
local profiles=storage.collections18 or {}
storage.collections18=profiles
local function clean(s)
  return (s:lower():gsub("^%s+",""):gsub("%s+$",""):gsub("%s+"," "))
end
local function valid(s)
  return #s>0 and #s<=80 and not s:find("[|,%c*?]") and not s:find("%.%.") and not s:find("…",1,true)
end
local function number(s)
  local n=s and s:match("^%d+$") and tonumber(s)
  if n and n<=10000000 then return n end
end
local function clock()
  if os and os.time then return os.time() end
end
local function keys(t)
  local names={}
  for n in pairs(t) do names[#names+1]=n end
  table.sort(names)
  return names
end
local function split(s,sep)
  local fields={}
  for f in (s..sep):gmatch("([^"..sep.."]*)"..sep) do fields[#fields+1]=clean(f) end
  return fields
end
local profile,owner,session,total,filter,allowed,protected,dirty,latest
local function current()
  local me=g_game.getLocalPlayer()
  local name=me and me:getName()
  if not name or clean(name)=="" then owner=nil filter=false return end
  name=clean(name)
  if name~=owner then
    owner=name
    profiles[name]=profiles[name] or {kills={},book={},tasks={},items={},bosses={},spots={},timers={}}
    profile=profiles[name]
    session,total,filter,allowed,protected,dirty,latest={},0,false,{}, {},true,"Waiting for loot"
  end
  return profile
end
local function rebuild()
  allowed,protected={},{}
  for name,r in pairs(profile.bosses) do
    if r.done<r.goal then allowed[name]=true end
  end
  for _,r in pairs(profile.tasks) do
    if r.done<r.goal then for _,n in ipairs(r.names) do allowed[n]=true end end
  end
  for _,r in pairs(profile.items) do
    if r.banked<r.goal then
      protected[r.id]=true
      for _,n in ipairs(r.names) do allowed[n]=true end
    end
  end
  dirty=false
end
function C.protect(id)
  if not current() then return true end
  if dirty then rebuild() end
  return protected[id]==true
end
function C.skip(name)
  if not filter or not name then return false end
  if not current() or not filter then return false end
  if dirty then rebuild() end
  local key=clean(name)
  local r=profile.book[key]
  return r~=nil and r.done>=r.goal and not allowed[key]
end
local logs=type(onTextMessage)=="function"
if logs then
  onTextMessage(function(_,msg)
    if type(msg)~="string" then return end
    local name=msg:lower():match("^%s*loot of ([^:\r\n]+):")
    if not name then return end
    name=clean(name):gsub("^an? ","")
    if not valid(name) or not current() then return end
    local p=profile
    p.kills[name]=(p.kills[name] or 0)+1
    session[name]=(session[name] or 0)+1
    total=total+1
    latest=name.." +"..session[name]
    for _,kind in ipairs({"book","bosses"}) do
      local r=p[kind][name]
      if r then r.seen=r.seen+1 end
    end
    local boss=p.bosses[name]
    if boss and boss.minutes>0 and clock() then p.timers[name]=clock()+boss.minutes*60 end
    for _,r in pairs(p.tasks) do
      if r.done<r.goal then
        for _,n in ipairs(r.names) do
          if n==name then r.seen=r.seen+1 break end
        end
      end
    end
  end)
end

local function show(title,lines)
  if #lines==0 then lines[1]="No entries yet." end
  UI.MultilineEditorWindow(table.concat(lines,"\n"),{title=title,description="Snapshot. Edits here are discarded."},function()end)
end
local finish=HuntSection("Collections")
local count=UI.Label("Session 0")
local last=UI.Label("Waiting for loot")
local note=UI.Label("See guide")
local switch
local function refresh()
  if not current() then return count:setText("Offline") end
  if dirty then rebuild() end
  count:setText(logs and ("Session "..total) or "No loot log API")
  last:setText(latest:sub(1,21))
  if switch then
    switch:setText(filter and "Skip done ON" or "Skip done OFF")
    if switch.setColor then switch:setColor(filter and "#77ff99" or "#ff8585") end
  end
end
local function button(title,fn)
  return UI.Button(title,function()
    if not current() then return note:setText("Offline") end
    local ok=pcall(fn)
    if not ok then note:setText("Read unavailable") end
  end)
end
local function editor(title,desc,initial,fn)
  local source=owner
  UI.MultilineEditorWindow(initial,{title=title,description=desc},function(raw)
    if not current() or source~=owner then return note:setText("Profile changed") end
    if type(raw)~="string" or #raw>60000 then return note:setText("Check input") end
    local ok,msg=fn(raw)
    note:setText(msg or (ok and "Saved" or "Check input"))
    if ok then dirty=true refresh() end
  end)
end
local function namesOf(value)
  local names=split(value,",")
  if #names>64 then return end
  for _,n in ipairs(names) do if not valid(n) then return end end
  return names
end
local function row(kind,f)
  local name=f[1]
  if not valid(name) then return end
  if kind=="spots" then
    local names=#f==2 and namesOf(f[2])
    if names then return name,{names=names} end
    return
  end
  if kind=="items" then
    local id,goal,banked=number(f[2]),number(f[3]),number(f[4])
    if (#f~=4 and #f~=5) or not id or id<1 or id>65535 or not goal or goal<1 or not banked then return end
    local names={}
    if f[5] then names=namesOf(f[5]) end
    if names then return name.."|"..id,{label=name,id=id,goal=goal,banked=banked,names=names} end
    return
  end
  local done,goal=number(f[2]),number(f[3])
  if not done or not goal or goal<1 then return end
  local r={done=done,goal=goal,seen=0}
  if kind=="tasks" and #f==4 then
    r.names=namesOf(f[4])
    if not r.names then return end
  elseif kind=="bosses" and #f==4 then
    r.minutes=number(f[4])
    if not r.minutes or r.minutes>525600 then return end
  elseif kind~="book" or #f~=3 then return end
  return name,r
end
local function encode(kind,n,r)
  local f
  if kind=="items" then f={r.label,r.id,r.goal,r.banked}
  elseif kind=="spots" then f={n}
  else f={n,r.done,r.goal} end
  if r.names and #r.names>0 then f[#f+1]=table.concat(r.names,",") end
  if r.minutes then f[#f+1]=r.minutes end
  return table.concat(f,"|")
end
local function configure(kind,title,desc)
  button(title,function()
    local lines={}
    for _,n in ipairs(keys(profile[kind])) do lines[#lines+1]=encode(kind,n,profile[kind][n]) end
    editor(title,desc,table.concat(lines,"\n"),function(raw)
      local out,i={},0
      for line in raw:gmatch("[^\r\n]+") do
        if line:find("%S") then
          i=i+1
          local key,r=row(kind,split(line,"|"))
          if not key or out[key] or i>600 then return false,"Check row "..i end
          local old=profile[kind][key]
          if old and encode(kind,key,old)==encode(kind,key,r) then r.seen=old.seen end
          out[key]=r
        end
      end
      if kind=="bosses" then
        for n in pairs(profile.timers) do
          if not out[n] or out[n].minutes~=profile.bosses[n].minutes then profile.timers[n]=nil end
        end
      end
      profile[kind]=out
      return true,i.." saved"
    end)
  end)
end
local function progress(r)
  local estimate=r.done+r.seen
  local state=r.done>=r.goal and "done" or (estimate>=r.goal and "verify" or ("~"..(r.goal-estimate).." left"))
  return r.done.."/"..r.goal.." confirmed, +"..r.seen.." observed, "..state
end
local function timer(n)
  local due=profile.timers[n]
  if not clock() then return "clock unavailable" end
  if not due then return "no timer" end
  local minutes=math.ceil((due-clock())/60)
  if minutes<=0 then return "timer elapsed" end
  return math.floor(minutes/60).."h "..(minutes%60).."m left"
end
local function report(kind,title)
  button(title,function()
    local lines={}
    for _,n in ipairs(keys(profile[kind])) do
      local r=profile[kind][n]
      local extra=kind=="bosses" and (" | "..timer(n)) or ""
      if kind=="book" and C.skip(n) then extra=" | skip" end
      if kind=="tasks" then extra=" | "..table.concat(r.names,", ") end
      lines[#lines+1]=n.."  "..progress(r)..extra
    end
    show(title,lines)
  end)
end
button("Kill log",function()
  local lines={"Session / all observed loot lines"}
  for _,n in ipairs(keys(profile.kills)) do
    lines[#lines+1]=(session[n] or 0).." / "..profile.kills[n].."  "..n
  end
  show("Observed kills",lines)
end)
button("New session",function() session,total,latest={},0,"Waiting for loot" refresh() end)
configure("book","Edit Bestiary","creature|confirmed|goal  e.g. mammoth|120|500")
report("book","Bestiary report")
switch=button("Skip done OFF",function()
  filter=not filter
  note:setText(filter and "New targets only" or "All targets")
  refresh()
end)
configure("tasks","Grizzly tasks","task|confirmed|goal|monster,monster")
report("tasks","Task report")
configure("items","Outfit materials","outfit and part|item ID|need|stored outside bags|optional monster,monster")
button("Material report",function()
  Inventory17.refresh()
  local s=Inventory17.snapshot()
  local lines,goals,stock={},{},{}
  for _,key in ipairs(keys(profile.items)) do
    local r=profile.items[key]
    local have=math.max(0,r.goal-r.banked)
    local spare=stock[r.id]
    if spare==nil and s and s.bags>0 then spare=Inventory17.count(r.id,"bags") end
    local take=spare and math.min(spare,have) or 0
    if spare then stock[r.id]=spare-take end
    lines[#lines+1]=r.label.." ["..r.id.."] need "..r.goal..", stored "..r.banked..
      (spare and (", allocated "..take..", short "..(have-take)) or ", bags unknown")
    goals[r.id]=(goals[r.id] or 0)+have
  end
  for _,id in ipairs(keys(goals)) do
    if stock[id]~=nil then
      local n=Inventory17.count(id,"bags")
      lines[#lines+1]="ID "..id.." open bags "..n..", combined shortage "..math.max(0,goals[id]-n)
    end
  end
  show("Outfit materials",lines)
end)
configure("bosses","Edit bosses","boss|confirmed|goal|cooldown minutes. Zero disables timer.")
report("bosses","Boss report")
button("Set boss timer",function()
  editor("Boss timer","boss|minutes remaining. Zero clears the timer.","",function(raw)
    local f=split(raw,"|")
    local mins=number(f[2])
    if #f~=2 or not profile.bosses[f[1]] or not mins or mins>525600 or not clock() then return false end
    profile.timers[f[1]]=mins>0 and clock()+mins*60 or nil
    return true
  end)
end)
configure("spots","My hunt spots","location|monster,monster. One location per line.")

-- A merge never deletes unrelated goals. Only an explicit save changes completion.
local function reconcile(initial)
  editor("Confirm progress","One per line: book|name|actual|goal or task / boss instead of book. Save only verified rows.",initial,function(raw)
    local changes,used={},{}
    for line in raw:gmatch("[^\r\n]+") do
      if line:find("%S") then
        local f=split(line,"|")
        local k=({book="book",task="tasks",boss="bosses"})[f[1]]
        local name,done,goal=f[2],number(f[3]),number(f[4])
        local key=f[1].."|"..(name or "")
        if #f~=4 or not k or not valid(name) or not done or not goal or goal<1 or used[key] or
          (k~="book" and not profile[k][name]) then return false,"Check row "..(#changes+1) end
        used[key]=true
        changes[#changes+1]={k,name,done,goal}
      end
    end
    for _,v in ipairs(changes) do
      local r=profile[v[1]][v[2]] or {}
      r.done,r.goal,r.seen=v[3],v[4],0
      profile[v[1]][v[2]]=r
    end
    return true,#changes.." confirmed"
  end)
end
button("Confirm progress",function()reconcile("")end)
local function readTracker()
  if not g_ui or not g_ui.getRootWidget then return note:setText("Use Confirm") end
  local result,conflicts={},{}
  local function add(n,value)
    local have,goal=value:match("^(%d+)%s*/%s*(%d+)$")
    if not have or tonumber(goal)==0 or not valid(n) or not n:find("%a") or n:find("%d") then return end
    local line="book|"..n.."|"..have.."|"..goal
    if result[n] and result[n]~=line then conflicts[n]=true end
    result[n]=line
  end
  local limit=1800
  local function visit(w,depth,inside)
    limit=limit-1
    if limit<0 or depth>16 or (w.isVisible and not w:isVisible()) then return end
    local id=w.getId and clean(tostring(w:getId() or "")) or ""
    local title=w.getClassName and w:getClassName():find("Window",1,true)
    local name=(inside or title or id:find("bestiary",1,true)) and w.getText and clean(w:getText() or "") or ""
    inside=inside or name=="bestiary tracker" or id:find("bestiarytracker",1,true)
    local children=w.getChildren and w:getChildren() or {}
    if inside then
      local n,p=name:match("^(.-)%s+(%d+%s*/%s*%d+)$")
      if n then add(n,p) end
      local label,ratio,ambiguous
      for _,child in ipairs(children) do
        if child.getText and (not child.isVisible or child:isVisible()) then
          local t=clean(child:getText() or "")
          if t:match("^%d+%s*/%s*%d+$") then
            if ratio then ambiguous=true end
            ratio=t
          elseif t~="" then
            if label then ambiguous=true end
            label=t
          end
        end
      end
      if label and ratio and not ambiguous then add(label,ratio) end
    end
    for _,child in ipairs(children) do
      if limit<=0 then break end
      visit(child,depth+1,inside)
    end
  end
  visit(g_ui.getRootWidget(),0,false)
  local lines={}
  for _,n in ipairs(keys(result)) do if not conflicts[n] then lines[#lines+1]=result[n] end end
  if #lines==0 then return note:setText("Use Confirm") end
  reconcile(table.concat(lines,"\n"))
end
button("Read tracker",readTracker)

-- Score distinct goals, not duplicate species within the same task.
local locations={
  ["Laguna Islands"]={"tortoise","thornback tortoise","blood crab","toad","tiger","wasp","parrot","butterfly","crab","crocodile","seagull","orchid frog","azure frog","crimson frog","coral frog","green frog"},
  ["Edron Vampire Crypt"]={"vampire","vampire bride","vampire viscount","bonebeast","demon skeleton"},
  ["Mintwallin"]={"minotaur","minotaur mage","minotaur guard","minotaur archer","general murius"},
  ["Mother of Scarabs"]={"ancient scarab","bonebeast","scarab","larva","mummy","necromancer"},
  ["Carlin Cults"]={"cult scholar","cult enforcer","cult believer","vile grandmaster"},
  ["Elf Fortress"]={"elf","elf scout","elf arcanist","demon skeleton"},
  ["Svargrond barbarian camps"]={"barbarian bloodwalker","barbarian brutetamer","barbarian headsplitter","barbarian skullhunter","mammoth","winter wolf","polar bear"},
  ["Okolnir"]={"frost dragon","frost dragon hatchling","penguin","ice horror"},
  ["Inukaya"]={"chakoya windcaller","chakoya tribewarden","chakoya toolshaper","penguin","polar bear","winter wolf"},
  ["Helheim"]={"undead dragon","lost soul","betrayed wraith","bonebeast","bonelord","braindeath","crypt shambler","demon skeleton","ghoul","mummy","skeleton"},
  ["Hrodmir Quara Scout Caves"]={"quara constrictor scout","quara hydromancer scout","quara mantassin scout","quara pincher scout","quara predator scout"},
  ["Sea Serpent Area"]={"young sea serpent","sea serpent","deepsea blood crab","leviathan"},
  ["Formorgar Glacier"]={"crystal spider","frost giant","frost giantess","ice golem","ice witch","mammoth","penguin","polar bear","silver rabbit","winter wolf"},
  ["Formorgar Mines"]={"demon","destroyer","ice witch","juggernaut","plaguesmith","nightmare","hellspawn","twisted shaper","shaper matriarch","yakchal"}
}
local function recommend()
  local wants={}
  local function want(n,key)
    wants[n]=wants[n] or {}
    wants[n][key]=true
  end
  for n,r in pairs(profile.book) do
    if r.done<r.goal then want(n,"book "..n) end
  end
  for n,r in pairs(profile.tasks) do
    if r.done<r.goal then for _,mob in ipairs(r.names) do want(mob,"task "..n) end end
  end
  for n,r in pairs(profile.bosses) do
    if r.done<r.goal and (not profile.timers[n] or (clock() and profile.timers[n]<=clock())) then want(n,"boss "..n) end
  end
  local needs={}
  for _,r in pairs(profile.items) do needs[r.id]=(needs[r.id] or 0)+math.max(0,r.goal-r.banked) end
  if #keys(needs)>0 then Inventory17.refresh() end
  for _,r in pairs(profile.items) do
    if r.banked<r.goal and needs[r.id]>(Inventory17.count(r.id,"bags") or 0) then
      for _,mob in ipairs(r.names) do want(mob,"item "..r.id) end
    end
  end
  if #keys(wants)==0 then return note:setText("No open goals") end
  local found,lines={},{}
  local function rank(title,places)
    local rows={}
    for location,monsters in pairs(places) do
      local distinct,matches={},{}
      for _,n in ipairs(monsters) do
        if wants[n] then
          matches[n],found[n]=true,true
          for key in pairs(wants[n]) do distinct[key]=true end
        end
      end
      if #keys(distinct)>0 then rows[#rows+1]={location,#keys(distinct),table.concat(keys(matches),", ")} end
    end
    table.sort(rows,function(a,b) if a[2]==b[2] then return a[1]<b[1] end return a[2]>b[2] end)
    lines[#lines+1]=title
    for _,r in ipairs(rows) do lines[#lines+1]=r[2].." goals | "..r[1].." | "..r[3] end
  end
  local spots,regions={},{}
  for name,list in pairs(locations) do spots[name]=list end
  for name,r in pairs(profile.spots) do spots["My spot - "..name]=r.names end
  for name,list in pairs(CollectionRegions18) do regions[name]=split(list,",") end
  rank("Hunt suggestions",spots)
  rank("Regional leads (may span multiple caves)",regions)
  for _,n in ipairs(keys(wants)) do if not found[n] then lines[#lines+1]="Unmapped: "..n end end
  show("Goal matches",lines)
end
button("Suggest hunts",recommend)
button("Collection guide",function()
  show("Collections",{
    "Kill log counts English Loot of messages. Party credit, no-loot kills and bonuses may differ.",
    "Enter your current server counts in Edit Bestiary. Example: mammoth|120|500",
    "Read tracker drafts visible rows for your review. Confirm progress merges only the rows you save.",
    "Example: book|mammoth|500|500. Use task or boss for existing records.",
    "Skip done applies only to new TargetBot choices. Existing attacks and area damage can still hit them.",
    "Task example: Sea hunt|0|100|sea serpent,young sea serpent",
    "Outfit example: Addon|1234|100|20|demon. Replace 1234 with the ID in Inventory. Stored excludes open bags.",
    "Boss example: Lloyd|0|5|0. Set your own cooldown in minutes. Timers are estimates.",
    "My hunt spots adds server-specific matches. Suggest hunts ranks distinct open goals.",
    "All examples are editable. List editors replace the list. Keep existing rows to preserve them."
  })
end)
macro(1000,refresh)
refresh()
finish()
