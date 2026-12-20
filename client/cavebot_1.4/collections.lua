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
-- String ID keys survive storage JSON round trips. Keep stash estimates separate
-- from quantities a user has already assigned to individual goals.
local function stored(id)
  return (profile.stashCounts or {})[tostring(id)] or 0
end
local function stashShares()
  local left,shares={},{}
  for _,key in ipairs(keys(profile.items)) do
    local r=profile.items[key]
    local available=left[r.id] or stored(r.id)
    local take=math.min(available,math.max(0,r.goal-r.banked))
    left[r.id]=available-take
    shares[key]=take
  end
  return shares
end
function C.stashOwner()
  if current() then return owner end
end
function C.recordDeposit(name,id,n)
  if not current() or name~=owner or not id or not n or n<=0 then return false end
  profile.stashCounts=profile.stashCounts or {}
  profile.stashCounts[tostring(id)]=stored(id)+n
  dirty=true
  -- Discard pre-transfer bag totals before the next dashboard redraw.
  if Inventory17 and Inventory17.refresh then pcall(Inventory17.refresh) end
  return true
end
local function rebuild()
  allowed,protected={},{}
  for name,r in pairs(profile.bosses) do
    if r.done<r.goal then allowed[name]=true end
  end
  for _,r in pairs(profile.tasks) do
    if r.done<r.goal then for _,n in ipairs(r.names) do allowed[n]=true end end
  end
  local shares=stashShares()
  for key,r in pairs(profile.items) do
    if r.banked<r.goal then protected[r.id]=true end
    if r.banked+shares[key]<r.goal then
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
  if OpenCards1914 and #lines>0 then
    local copy={}
    for i,line in ipairs(lines)do copy[i]=line end
    if title:match("^Preview ") and copy[#copy]:match("^Total ") then
      local total=table.remove(copy)
      table.insert(copy,1,total)
    end
    if OpenCards1914(10,{title=title,lines=copy,shop=false}) then return end
  end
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
local cardLinks={["Suggest hunts"]=8,["Grizzly tasks"]=4,["Task report"]=4,["Edit Bestiary"]=2,
  ["Bestiary report"]=2,["Collection guide"]=1,["Outfit materials"]=5,["Material report"]=5,
  ["Edit bosses"]=3,["Boss report"]=3}
local function button(title,fn)
  return UI.Button(title,function()
    if not current() then return note:setText("Offline") end
    if cardLinks[title] and OpenCards1914 and OpenCards1914(cardLinks[title]) then return end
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
  local shares=stashShares()
  for _,key in ipairs(keys(profile.items)) do
    local r=profile.items[key]
    local have=math.max(0,r.goal-r.banked-shares[key])
    local spare=stock[r.id]
    if spare==nil and s and s.bags>0 then spare=Inventory17.count(r.id,"bags") end
    local take=spare and math.min(spare,have) or 0
    if spare then stock[r.id]=spare-take end
    lines[#lines+1]=r.label.." ["..r.id.."] need "..r.goal..", set aside "..r.banked..", stash est. "..shares[key]..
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
-- Read only visible native Quest Log rows. No quest protocol requests.
local function readQuestLog(review)
  local root=(g_ui and g_ui.getRootWidget and g_ui.getRootWidget()) or rootWidget
  if not root then return nil,"Quest Log UI unavailable" end
  if not QuestIndex1912 then dofile("/collection/index.lua") end
  local lookup={}
  for name in pairs(QuestIndex1912)do lookup[clean(name)]=name end
  for label,key in pairs({
    ["dawnport"]="Dawnport Quest",["ferumbras' ascendant"]="Ferumbras' Ascension Quest",
    ["oramond"]="Oramond (Quest)",["the ice islands quest"]="The Ice Islands",
    ["the liquid black quest"]="Liquid Black"
  }) do lookup[label]=key end
  local function read(w,method)
    if w[method] then
      local ok,v=pcall(w[method],w)
      if ok then return v end
    end
  end
  local missions,labels={},{}
  for parent,entries in pairs(QuestMission23 or {})do
    for _,m in ipairs(entries)do
      local key=m[1].." "..clean(m[2])
      if labels[key] then labels[key].ambiguous=true
      else labels[key]={parent=parent,id=tostring(m[1])} end
    end
  end
  local seen,insideLog,budget={},false,4500
  local function visit(w,depth,inside)
    budget=budget-1
    if budget<0 or depth>18 or read(w,"isVisible")==false then return end
    local id=clean(tostring(read(w,"getId") or ""))
    local class=clean(tostring(read(w,"getClassName") or ""))
    if id=="questtracker" or class:find("edit",1,true) then return end
    local text=clean(tostring(read(w,"getText") or "")):gsub("’","'"):gsub("…","...")
    if text:find("^tibiabot ") then return end
    if not inside then
      inside=id=="questlog" or id=="questlogwindow" or
        (text=="quest log" and (class:find("window",1,true) or id:find("questlog",1,true)))
      if inside then insideLog=true end
    elseif text~="" then
      local name,done=text:gsub("%s*%(completed%)$","")
      local key=lookup[name]
      if key then
        local state=done==1 and "done" or "listed"
        if seen[key] and seen[key]~=state then state="conflict" end
        seen[key]=state
      else
        local num,title=name:match("^mission%s+0*(%d+)%s*[:%-]%s*(.+)$")
        if review and not num and #name>2 and #name<=90 and name:find("%a") and
          not name:find("^show ") and name~="quest log" and name~="close" and name~="cancel" and name~="missions" then
          review[name]=true
        end
        local m=num and labels[num.." "..title]
        if m and not m.ambiguous then
          local group=missions[m.parent] or {}
          missions[m.parent]=group
          local state=done==1 and "done" or "listed"
          if group[m.id] and group[m.id]~=state then state="conflict" end
          group[m.id]=state
        end
      end
    end
    for _,child in ipairs(read(w,"getChildren") or {}) do
      if budget<=0 then break end
      visit(child,depth+1,inside)
    end
  end
  visit(root,0,false)
  if budget<=0 then return nil,"Quest Log scan incomplete" end
  if not insideLog then return nil,"Open the game Quest Log" end
  local result={done=0,owner=owner}
  for _,key in ipairs(keys(seen)) do
    if seen[key]~="conflict" then
      result[#result+1]={name=key,complete=seen[key]=="done",missions=missions[key]}
      if seen[key]=="done" then result.done=result.done+1 end
    end
  end
  if #result==0 then return nil,"No readable quest rows" end
  return result
end
function C.reviewTitles24()
  if not current() then return nil,"Offline" end
  local review={}
  local ok,rows,err=pcall(readQuestLog,review)
  if not ok then return nil,"Cannot read Quest Log" end
  if not rows and err~="No readable quest rows" then return nil,err end
  return keys(review)
end
function C.readLog()
  if not current() then return nil,"Offline" end
  local ok,rows,msg=pcall(readQuestLog)
  if not ok then return nil,"Cannot read Quest Log" end
  return rows,msg
end
-- Poll only for a character who opted in. Require two consistent observations.
-- A listed title is evidence of visibility, never evidence of mission credit.
local observed,confirmed,scannedOwner,logHint={},{},nil,nil
function C.logStatus(n)
  if scannedOwner~=owner then return end
  if n then return confirmed[n] end
  return logHint
end
function C.pollLog()
  local p=current()
  if not p or not p.autoLog23 or scannedOwner~=owner then
    observed,confirmed,scannedOwner,logHint={},{},owner,nil
    if not p or not p.autoLog23 then return end
  end
  local rows,err=C.readLog()
  if not rows or rows.owner~=owner then
    observed,confirmed,logHint={},{},err or "No visible log"
    return
  end
  local found,stable,count={},{},0
  p.routes1912=p.routes1912 or {}
  for _,v in ipairs(rows)do
    local n=v.name
    local state=v.complete and "Log complete" or "Log listed"
    found[n]=state
    for id,status in pairs(v.missions or {})do
      local key=n.."#"..id
      if status~="conflict" then
        found[key]=status
        if observed[key]==status and observed[n]==state then
          stable[key]=status
          if status=="done" then
            p.missionLog23=p.missionLog23 or {}
            if not p.missionLog23[key] then p.missionLog23[key]=true dirty=true end
          end
        end
      end
    end
    if observed[n]==state then
      stable[n]=state
      count=count+1
      if v.complete then
        local r=p.routes1912[n] or {}
        if not r.logSeen23 then
          r.logSeen23=true
          r.started,r.finished=true,true
          p.routes1912[n]=r
          dirty=true
        end
      end
    end
  end
  observed,confirmed=found,stable
  logHint=count.." stable / "..#rows.." visible"
end
local function readTracker(draft)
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
  if draft==true then return lines end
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
local function recommend(cards)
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
  local needs,shares={},stashShares()
  for key,r in pairs(profile.items) do needs[r.id]=(needs[r.id] or 0)+math.max(0,r.goal-r.banked-shares[key]) end
  if #keys(needs)>0 then Inventory17.refresh() end
  for key,r in pairs(profile.items) do
    if r.banked+shares[key]<r.goal and needs[r.id]>(Inventory17.count(r.id,"bags") or 0) then
      for _,mob in ipairs(r.names) do want(mob,"item "..r.id) end
    end
  end
  local browse=type(cards)=="table"
  local rook=storage.combat15 and storage.combat15.slot==6
  if not browse and not next(wants) then return note:setText("No open goals") end
  local placesSeen={}
  local function explore(name,mobs)
    if placesSeen[name] then return end
    placesSeen[name]=true
    local recent,other={},{}
    for _,mob in ipairs(mobs)do
      local bucket=session[mob] and recent or other
      bucket[#bucket+1]=mob
    end
    local info=(#recent>0 and "Session matches: "..table.concat(recent,", ")..". " or "")..
      "Creatures: "..table.concat(other,", ",1,math.min(7,#other))..(#other>7 and "..." or "")
    cards[#cards+1]={name,0,info,#recent,mobs}
  end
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
    if browse then
      for _,r in ipairs(rows) do
        r[3]="Goal matches: "..r[3]
        r[5]=places[r[1]]
        cards[#cards+1]=r placesSeen[r[1]]=true
      end
    end
    for _,r in ipairs(rows) do lines[#lines+1]=r[2].." goals | "..r[1].." | "..r[3] end
  end
  local spots,regions={},{}
  for name,list in pairs(locations) do spots[name]=list end
  for name,r in pairs(profile.spots) do spots["My spot - "..name]=r.names end
  for name,list in pairs(CollectionRegions18) do regions[name]=split(list,",") end
  if rook and regions.Rookgaard then
    spots.Rookgaard=regions.Rookgaard
    regions.Rookgaard=nil
  end
  rank("Hunt suggestions",spots)
  rank("Regional leads (may span multiple caves)",regions)
  for _,n in ipairs(keys(wants)) do if not found[n] then lines[#lines+1]="Unmapped: "..n end end
  if browse then
    local hit=#cards>0
    for name,mobs in pairs(spots)do explore(name,mobs) end
    for name,mobs in pairs(regions)do explore(name,mobs) end
    table.sort(cards,function(a,b)
      if rook and (a[1]=="Rookgaard")~=(b[1]=="Rookgaard") then return a[1]=="Rookgaard" end
      if a[2]~=b[2] then return a[2]>b[2] end
      if (a[4] or 0)~=(b[4] or 0) then return (a[4] or 0)>(b[4] or 0) end
      return a[1]<b[1]
    end)
    cards.hint=hit and "Matches use tracked goals. Browse cards are examples. No automatic travel." or
      (next(wants) and "No mapped goals. Browse locations or change your tracked creatures." or
      "Browsing only. Track a Bestiary or Grizzly goal for matches. No quest log sync.")
  else show("Goal matches",lines) end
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
local scanTicks=0
macro(1000,function()
  refresh()
  scanTicks=scanTicks+1
  if scanTicks>=4 then scanTicks=0 C.pollLog() end
end)
refresh()
-- The dashboard only keeps the selected view. Journal data follows the logged-in character.
dofile("/collection/guide.lua")
local guide=HuntGuide1910
dofile("/collection/wiki.lua")
dofile("/collection/walks.lua")
if not QuestIndex1912 then dofile("/collection/index.lua") end
dofile("/collection/catalog.lua")
dofile("/collection/field.lua")
dofile("/collection/routes23.lua")
dofile("/collection/books24.lua")
local view,focus,query,journalOwner,revision="home",nil,"",nil,0
local feedback=""
local function navigate(v,n)
  view,focus,query=v,n,""
  revision=revision+1
end
function C.resetView() navigate("home") feedback="" end
function C.version()
  current()
  if owner~=journalOwner then journalOwner=owner C.resetView() end
  return revision
end
local function journalEdit(title,desc,initial,save)
  editor(title,desc,initial,function(raw)
    local ok,msg=save(raw)
    feedback=msg or (ok and "Saved" or "Check input")
    revision=revision+1
    return ok,msg
  end)
end
local function filterList(add)
  add(query=="" and "Search" or "Find: "..query,function()
    journalEdit("Search","Type part of a name or item. Clear for all.",query,function(raw)
      query=clean(raw):sub(1,48)
      return true
    end)
  end)
end
local function matches(s)return s:lower():find(query,1,true)~=nil end
local function editTask(name,spec)
  local r=profile.tasks[name]
  local init=r and encode("tasks",name,r) or table.concat({name,0,spec[1],spec[3] or name},"|")
  journalEdit("Grizzly Adams"..(spec and spec[2] and (" / "..spec[2]) or ""),
    "Name | confirmed | goal | species. Verify with NPC. Changing confirmed resets observations.",init,function(raw)
    local k,nextRow=row("tasks",split(raw,"|"))
    if k~=name or not nextRow then return false,"Check name and counts" end
    if r and r.done==nextRow.done then nextRow.seen=r.seen end
    profile.tasks[k]=nextRow
    return true,"Tracking "..name
  end)
end
local function taskList(add)
  add("Task library",function()navigate("library")end)
  add("My tasks",function()navigate("tasks")end)
  filterList(add)
  local library=view=="library"
  for _,key in ipairs(keys(library and guide.tasks or profile.tasks)) do
    local n=key
    local spec=guide.tasks[n]
    if matches(n.." "..(spec and ((spec[2] or "").." "..(spec[3] or "")) or "")) then
      add(function()
        local r=profile.tasks[n]
        if not r then return n.."  "..spec[1] end
        local est=r.done+r.seen
        return n.." "..(r.done>=r.goal and "done" or est>=r.goal and "verify" or
          ((r.seen>0 and "~" or "")..est.."/"..r.goal))
      end,function()editTask(n,spec)end,"Click to edit. "..(spec and spec[2] and ("Boss: "..spec[2]) or "Check Origins task details."))
    end
  end
  add("Task details",function()
    local lines={}
    for _,n in ipairs(keys(profile.tasks)) do
      local r,spec=profile.tasks[n],guide.tasks[n]
      lines[#lines+1]=n.." | "..progress(r).." | "..table.concat(r.names,", ")..(spec and spec[2] and (" | "..spec[2]) or "")
    end
    show("Grizzly Adams",lines)
  end)
end
local function editQuest(name)
  local old=name and profile.quests[name]
  local lines={name or ""}
  for _,step in ipairs(old or {}) do lines[#lines+1]=(step.done and "[x] " or "[ ] ")..step.label end
  journalEdit("Quest checklist","Title on line one, then one step per line. [x] marks finished steps.",table.concat(lines,"\n"),function(raw)
    local title,steps=nil,{}
    for line in raw:gmatch("[^\r\n]+") do
      line=line:match("^%s*(.-)%s*$")
      if line~="" then
        if not title then title=line
        else
          local label=line:gsub("^%[[xX ]%]%s*","")
          if #label==0 or #label>150 or #steps>=80 then return false,"Check steps" end
          steps[#steps+1]={label=label,done=line:match("^%[[xX]%]")~=nil}
        end
      end
    end
    if not title or #title>64 or #steps==0 or (name~=title and profile.quests[title]) then return false,"Check title and steps" end
    if name then profile.quests[name]=nil end
    profile.quests[title]=steps
    navigate("quest",title)
    return true,title
  end)
end
local function questList(add)
  if view=="quest" then
    local n=focus
    add("All quests",function()navigate("quests")end)
    add("Edit steps",function()editQuest(n)end)
    for _,entry in ipairs(profile.quests[n]) do
      local step=entry
      add(function()return (step.done and "[x] " or "[ ] ")..step.label end,
        function()step.done=not step.done end,step.label)
    end
  else
    add("New quest",function()editQuest()end)
    for _,key in ipairs(keys(profile.quests)) do
      local n,done=key,0
      for _,step in ipairs(profile.quests[n]) do if step.done then done=done+1 end end
      add(n.." "..done.."/"..#profile.quests[n],function()navigate("quest",n)end)
    end
  end
end
local function allocated()
  local totals,left,shares={},{},stashShares()
  local snap=Inventory17 and Inventory17.snapshot()
  for _,k in ipairs(keys(profile.items)) do
    local r=profile.items[k]
    local spare=left[r.id]
    if spare==nil and snap and snap.bags>0 then spare=Inventory17.count(r.id,"bags") end
    local take=math.min(spare or 0,math.max(0,r.goal-r.banked-shares[k]))
    if spare then left[r.id]=spare-take end
    totals[r.label]={have=r.banked+shares[k]+take,goal=r.goal,unknown=not spare,stash=shares[k]}
  end
  return totals
end
local inventory={}
function C.prepare()
  if view=="outfit" and current() then
    local ok,result=pcall(allocated)
    inventory=ok and result or {}
  end
end
local function saveMaterial(label,item,have,goal,id,prev)
  local defaults={["demon dust"]={"demon"},["vampire dust"]={"vampire","vampire bride","vampire viscount"},
    ["bear paw"]={"bear"},["wolf paw"]={"wolf"},["turtle shell"]={"tortoise","thornback tortoise"},
    ["hardened bone"]={"bonebeast"},["perfect behemoth fang"]={"behemoth"},["holy orchid"]={"elf arcanist"},
    ["ape fur"]={"kongra","merlkin","sibang"},["banana staff"]={"merlkin"},["chicken feather"]={"chicken"}}
  local sources=prev and profile.items[prev] and profile.items[prev].names or defaults[item] or {}
  if prev then profile.items[prev]=nil end
  if id then
    profile.items[label.."|"..id]={label=label,id=id,banked=have,goal=goal,names=sources}
    profile.manual[label]=nil
  else profile.manual[label]={have=have,goal=goal} end
end
local function outfitList(add)
  if view=="outfits" then
    filterList(add)
    for _,key in ipairs(keys(guide.outfits)) do
      local n=key
      if matches(n.." "..table.concat(guide.outfits[n]," ")) then
        add((profile.finished[n] and "[x] " or "")..n,function()navigate("outfit",n)end)
      end
    end
    return
  end
  local n=focus
  local info=guide.outfits[n]
  add("All outfits",function()navigate("outfits")end)
  add(function()return profile.finished[n] and "Mark unfinished" or "Mark outfit done" end,
    function()profile.finished[n]=not profile.finished[n] end,"Personal marker only. Existing material locks are unchanged.")
  add(n.." guide",function()
    local lines={info[1],"Standard Tibia reference. Verify Origins requirements."}
    for i=2,#info do lines[#lines+1]=info[i]:gsub("|","\n  ") end
    show(n,lines)
  end)
  add("Missing items",function()
    C.prepare()
    local lines={}
    for i=2,#info do
      local group=split(info[i],"|")
      for j=2,#group do
        local amount,item=group[j]:match("^(%d+) (.+)$")
        local key=clean(n.." "..group[1].." "..item)
        local r=inventory[key] or profile.manual[key]
        if not r then lines[#lines+1]=group[1].." | "..item.." | need "..amount..", uncounted"
        elseif r.have<r.goal then
          lines[#lines+1]=group[1].." | "..item.." | "..r.have.."/"..r.goal.." | short "..(r.goal-r.have)..(r.unknown and " (bags unknown)" or "")
        end
      end
    end
    if #lines==0 then lines[1]="All recorded material targets met. Check the NPC requirements." end
    show(n.." shopping list",lines)
  end)
  for i=2,#info do
    local group=split(info[i],"|")
    add(group[1])
    for j=2,#group do
      local amount,item=group[j]:match("^(%d+) (.+)$")
      local label=clean(n.." "..group[1].." "..item)
      add(function()
        local r=inventory[label] or profile.manual[label]
        if not r then return amount.." x "..item end
        local missing=math.max(0,r.goal-r.have)
        return item.." "..(missing==0 and ((r.stash or 0)>0 and "ready ~" or "ready") or missing..(r.unknown and " left*" or " left"))
      end,function()
        local old=profile.manual[label] or {have=0,goal=tonumber(amount)}
        local prev
        for key,r in pairs(profile.items) do
          if r.label==label then
            if prev then return note:setText("Duplicate labels") end
            prev=key
            old={have=r.banked,goal=r.goal,id=r.id}
          end
        end
        journalEdit(item,"Set aside | need | optional ID. With ID exclude bags and tracked stash.",
          old.have.."|"..old.goal..(old.id and ("|"..old.id) or ""),function(raw)
          local f=split(raw,"|")
          local have,goal,id=number(f[1]),number(f[2]),number(f[3])
          if (#f~=2 and #f~=3) or not have or not goal or goal==0 or (#f==3 and (not id or id<1 or id>65535)) then return false end
          saveMaterial(label,item,have,goal,id,prev)
          return true,"Saved "..item
        end)
      end,label.." | Default "..amount..". Edit counts or link an item ID. * Open bags unavailable.")
    end
  end
end
-- Draft only exact item quantities from a uniquely identified, visible stash.
-- A filtered or paged window cannot establish that missing IDs have zero stock.
local function visibleStash()
  local root=g_ui and g_ui.getRootWidget and g_ui.getRootWidget()
  if not root then return end
  local result,seen={},{}
  local windows,budget=0,2500
  local function visit(w,depth,inside)
    if not w.isVisible or not w:isVisible() then return end
    budget=budget-1
    assert(depth<=20 and budget>=0)
    if not inside then
      local id=clean(tostring(w.getId and w:getId() or ""))
      local isWindow=w.getClassName and tostring(w:getClassName()):find("Window",1,true)
      local title=isWindow and clean(w.getText and w:getText() or "") or ""
      if title=="supply stash" or title=="stash" or id=="stashwindow" or id=="supplystashwindow" then
        windows=windows+1
        inside=true
      end
    end
    if inside and w.getItem then
      local it=w:getItem()
      if it and it.getId and it.getCount then
        local id,n=it:getId(),it:getCount()
        if type(id)=="number" and id>0 and id<=65535 then
          local k=tostring(id)
          if not seen[k] and type(n)=="number" and n>0 and n<=10000000 and n%1==0 then result[k]=n
          else result[k]=nil end
          seen[k]=true
        end
      end
    end
    for _,child in ipairs(w.getChildren and w:getChildren() or {}) do visit(child,depth+1,inside) end
  end
  visit(root,0,false)
  if windows==1 and next(result) then return result end
end
local function stashEditor(readWindow)
  local function busy()return StashBusy172 and StashBusy172() end
  if busy() then feedback="Finish stashing first" revision=revision+1 return end
  local snapshot,lines={},{}
  for id,n in pairs(profile.stashCounts or {}) do snapshot[id]=n end
  for _,r in pairs(profile.items) do snapshot[tostring(r.id)]=stored(r.id) end
  local draft=snapshot
  if readWindow then
    local ok,counts=pcall(visibleStash)
    if not ok or not counts then
      feedback="No readable stash. Open Stash or use Stash counts."
      revision=revision+1
      return
    end
    draft=counts
  end
  for _,id in ipairs(keys(draft)) do lines[#lines+1]=id.."|"..draft[id] end
  journalEdit(readWindow and "Review visible stash" or "Stash counts (estimated)",
    readWindow and "Verify ID | total. Save replaces listed counts. Remove uncertain lines." or
      "Item ID | stash total. Set 0 to clear. Omitted IDs stay unchanged.",table.concat(lines,"\n"),function(raw)
    if busy() then return false,"Finish stashing first" end
    local changes={}
    for line in raw:gmatch("[^\r\n]+") do
      if line:find("%S") then
        local f=split(line,"|")
        local id,n=number(f[1]),number(f[2])
        if #f~=2 or not id or id<1 or id>65535 or not n or changes[id] then return false,"Check stash rows" end
        if stored(id)~=(snapshot[tostring(id)] or 0) then return false,"Stash changed. Reopen counts." end
        changes[id]=n
      end
    end
    profile.stashCounts=profile.stashCounts or {}
    for id,n in pairs(changes) do profile.stashCounts[tostring(id)]=n>0 and n or nil end
    return true,"Stash counts saved"
  end)
end

local function overview()
  local lines={"GRIZZLY ADAMS"}
  for _,n in ipairs(keys(profile.tasks)) do
    lines[#lines+1]=n.." | "..progress(profile.tasks[n])
  end
  lines[#lines+1]=""
  lines[#lines+1]="QUESTS / NEXT STEP"
  for _,n in ipairs(keys(profile.quests)) do
    local steps,done,nextStep=profile.quests[n],0,nil
    for _,step in ipairs(steps) do
      if step.done then done=done+1 elseif not nextStep then nextStep=step.label end
    end
    lines[#lines+1]=n.." "..done.."/"..#steps.." | "..(nextStep or "complete")
  end
  lines[#lines+1]=""
  lines[#lines+1]="MATERIALS / TRACKED ONLY"
  local function list(t)
    for _,k in ipairs(keys(t)) do
      local r=t[k]
      lines[#lines+1]=k.." | "..r.have.."/"..r.goal.." | short "..math.max(0,r.goal-r.have)..(r.unknown and " (bags unknown)" or "")
    end
  end
  list(profile.manual)
  list(allocated())
  lines[#lines+1]=""
  lines[#lines+1]="BOSSES"
  for _,n in ipairs(keys(profile.bosses)) do
    lines[#lines+1]=n.." | "..progress(profile.bosses[n]).." | "..timer(n)
  end
  show("My progress",lines)
end
function C.dashboard(add)
  C.version()
  if not owner then add("Offline") return "Waiting for character" end
  local p=profile
  p.quests,p.manual,p.finished=p.quests or {},p.manual or {},p.finished or {}
  local function control(label,fn,tip)
    if not fn then return add(label) end
    add(label,function()
      if current()~=p then C.resetView() return end
      feedback=""
      fn()
    end,tip)
  end
  if view=="home" then
    control("My progress",overview)
    control("Read stash",function()stashEditor(true)end,"Open the game stash first. Review the visible totals before saving.")
    control("Stash counts",stashEditor,"Estimated Stash All totals. Correct manual deposits or withdrawals by ID.")
    control("Outfit guide",function()navigate("outfits")end)
    control("Grizzly Adams",function()navigate("tasks")end)
    control("Quest log",function()navigate("quests")end)
    return "Collections",true,feedback~="" and feedback or nil
  end
  control("Collections home",C.resetView)
  if view=="tasks" or view=="library" then taskList(control)
  elseif view=="quest" or view=="quests" then questList(control)
  else outfitList(control) end
  local titles={tasks="My tasks",library="Grizzly Adams",quests="Quest log",outfits="Outfit guide"}
  return focus or titles[view],false,feedback~="" and feedback or
    ((view=="quest" or view=="quests") and "Click a step to mark it complete or reopen it." or "Reference goals may differ on Origins. Click an entry to edit.")
end
button("Edit stash totals",stashEditor)
finish()

-- The card view and the sidebar share a single character journal.
function C.library()
  if not current() then return end
  profile.quests,profile.finished,profile.manual=profile.quests or {},profile.finished or {},profile.manual or {}
  profile.routes1912=profile.routes1912 or {}
  local p=profile
  return {p=p,session=session,guide=guide,keys=keys,split=split,valid=valid,number=number,clean=clean,
    allocated=allocated,material=saveMaterial,timer=timer,clock=clock,stored=stored,skip=filter,
    toggle=function()filter=not filter end, tracker=function()return readTracker(true)end,stash=visibleStash,
    hunts=function()local rows={} recommend(rows) return rows end,
    commit=function()dirty=true refresh()end}
end
