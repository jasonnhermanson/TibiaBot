-- In-window journal. No native game actions or editor popups.
dofile("/collection/index.lua")
local sections={"Quests","Bestiary","Bossiary","Grizzly","Outfits","Stash","Rewards","Hunts"}
local colors={"#e0b36f","#91c89f","#db8587","#90badb","#c4a0da","#68c7bd","#ecc672","#a3cc8b"}
local icons={ -- hand-drawn 9x9 silhouettes
 {"011111110","110000011","011111110","011000000","011111100","011000000","011111111","110000011","011111110"},
 {"001000100","011101110","001000100","110010011","110111011","001111100","011111110","011101110","001000100"},
 {"100010001","110111011","111111111","011111110","010010010","011111110","001010100","001111100","000101000"},
 {"000000011","000000111","000001110","010011100","001111000","000110000","001011000","110001000","110000000"},
 {"001101100","011111110","111111111","110111011","000111000","001111100","001101100","011101110","111101111"},
 {"001111100","011000110","111111111","100010001","111101111","100010001","111111111","011111110","010000010"},
 {"000111000","011111110","110010011","110111011","110010011","011111110","001111100","011000110","110000011"},
 {"000010000","001111100","010010010","010011010","110111011","010110010","010010010","001111100","000010000"}
}
colors[11]="#e0b36f" colors[9]="#e8bc69" colors[10]="#9cd0dc"
local function title(s)return (s:gsub("^%l",string.upper))end
local function parts(s)
  local a={}
  for v in s:gmatch("[^|]+") do a[#a+1]=v end
  return a
end
local function union(a,b)
  local out={}
  for n in pairs(a)do out[n]=true end
  for n in pairs(b)do out[n]=true end
  return out
end
local function fields(...)
  local f={...}
  return f
end
local species={}
for _,line in pairs(CollectionRegions18 or {})do
  for n in line:gmatch("[^,]+")do species[n]=true end
end
local function reference(n)
  local w=QuestWiki17 and QuestWiki17[n]
  if not w then return "" end
  return (w[3]~="" and "Where: "..w[3]..". " or "")..(w[4]~="" and "Rewards: "..w[4]..". " or "")..(w[5] or "")
end
local function goals(s,d)
  local p=d.p
  local list={}
  local function card(key,name,count,state,value,info,inputs,action,run,second,alt)
    local r={key=key,name=title(name),count=count,state=state,value=value,info=info,inputs=inputs or {},
      action=action,run=run,second=second,alt=alt}
    list[#list+1]=r
    return r
  end
  local function open(name)
    s.parent=name s.query="" s.page=1 s.filter=1 s.selected=nil
  end
  local function updateQuest(name)
    p.quests[name]=p.quests[name] or {}
    return p.quests[name]
  end
  local stock=s.tab==1 and d.allocated() or {}
  local function checklist(name)
    local route=p.routes1912[name] or {}
    local ref=QuestIndex1912[name] or {0,"","",""}
    local out={}
    for i,v in ipairs(QuestWalk18[name] or {})do
      out[#out+1]={"walk_"..v[1],v[2].." "..v[3],"Step "..i}
    end
    for i,v in ipairs(parts(ref[3]))do out[#out+1]={"m"..i,v,"Mission"} end
    for i,v in ipairs(parts(ref[2]))do
      local qty,item=v:match("^(%d+) x (.+)$")
      local row={"i"..i,v,"Supply / access"}
      if qty and not item:find(" or ") and not item:find(" + ",1,true) then
        row.label=d.clean(name.." "..item)
        row.item=item:lower()
        row.record=stock[row.label] or p.manual[row.label] or {goal=tonumber(qty),have=0}
      end
      out[#out+1]=row
    end
    for i,step in ipairs(p.quests[name] or {})do out[#out+1]={"s"..i,step.label,"My step",step} end
    local done=0
    for _,v in ipairs(out) do
      v.checked=v[4] and v[4].done or route[v[1]]==true or (v.record and v.record.have>=v.record.goal)
      if v.checked then done=done+1 end
    end
    return out,done,route,ref
  end
  if s.tab==1 then
    if s.parent then
      local n=s.parent
      local steps,done,r,ref=checklist(n)
      local function persist()p.routes1912[n]=r end
      local function toggle()
        r.started=not r.started
        r.finished=false persist()
      end
      local function finish()
        r.finished=not r.finished r.started=true persist()
      end
      local state=r.finished and "Complete" or r.started and "In progress" or "Not started"
      local info=reference(n).." "..(ref[5] and "Origins adjustments. " or "Reference only. Origins opens access routes. ")..
        (QuestGuide22[n] and (QuestGuide22[n].." summary. ") or QuestWalk18[n] and (QuestWalkArea19(n).." walkthrough. ") or ref[3]=="" and "No mission sequence loaded. " or "Check steps as you go. ")..
        (ref[2]=="" and "No item list loaded. " or "Supplies can include alternatives. ").."Mark complete after claiming the reward."
      card("summary",n,done.." / "..#steps.." checked",state,r.finished and 1 or done/math.max(#steps,1),
        info,nil,r.finished and "Reopen" or r.started and "Pause" or "Start",r.finished and finish or toggle,
        not r.finished and "Complete" or nil,finish)
      for _,entry in ipairs(steps) do
        local v=entry
        local input,save,qty,ratio
        if v.record then
          local prev,linked
          for k,r in pairs(p.items)do if r.label==v.label then prev=k linked=r end end
          input=fields("Set aside",linked and linked.banked or v.record.have,"Need",v.record.goal,"Item ID",linked and linked.id or "")
          qty=v.record.have.." / "..v.record.goal
          ratio=math.min(1,v.record.have/v.record.goal)
          save=function(a)
            local amt,goal,id=d.number(a[1]),d.number(a[2]),d.number(a[3])
            if not amt or not goal or goal<1 or (a[3]~="" and (not id or id<1 or id>65535)) then return "Check quantities and ID." end
            if #v.label>80 or not d.valid(v.label) then return "Use Check for this entry." end
            d.material(v.label,v.item,amt,goal,id,prev)
            r[v[1]]=nil r.started=true r.finished=false persist()
          end
        end
        local short=v[2]
        if v[3]=="Mission" then short=short:match("^([^:]+):") or short end
        if short=="Greet A Strange Chalice, chalice / daughter / story / disguised / thirsty / learned" then short="A Strange Chalice" end
        if short=="Fire" and v[2]:find("Ivalisse") then short="Fire: Ivalisse" end
        if short=="Fire" and v[2]:find("Zyrtarch") then short="Fire: Zyrtarch" end
        card(v[1],short,qty or (v[3]=="Mission" and "Mission "..v[1]:sub(2) or v[3]),v.checked and "Complete" or "Outstanding",v.checked and 1 or ratio or 0,n.." / "..v[3].." / "..v[2],
         input,r[v[1]] and "Undo" or v.checked and not input and "Undo" or "Check",function()
          if v[4] then v[4].done=not v.checked else r[v[1]]=not v.checked end
          if v[1]:match("^walk_") and r.finished then persist() return end
          r.started=true r.finished=false persist()
         end,save and "Save" or nil,save)
      end
      card("add","Add step","Personal note","Customize",0,"Add an Origins requirement or mission to this checklist.",fields("Step",""),"Add",function(a)
        if not a[1]:find("%S") or #a[1]>150 or #(p.quests[n] or {})>=80 then return "Enter a step of 1 to 150 characters." end
        table.insert(updateQuest(n),{label=a[1],done=false})
        r.finished=false persist()
      end)
    else
      for _,key in ipairs(d.keys(union(QuestIndex1912,p.quests)))do
        local n=key
        local steps,done,r,ref=checklist(n)
        local custom=p.quests[n] and not QuestIndex1912[n]
        local complete=r.finished or (custom and r.started==nil and #steps>0 and done==#steps)
        local state=complete and "Complete" or (r.started or (custom and r.started==nil)) and "In progress" or "Not started"
        if not complete and state=="Not started" then state=Collections18.logStatus(n) or state end
        local row=card(n,n,#steps>0 and (done.." / "..#steps.." checked") or "Manual progress",state,
          complete and 1 or done/math.max(1,#steps),
          (ref[5] and "Origins" or custom and "My quest" or ref[4]~="" and "Tibia "..ref[4] or "Version unverified")..
          (ref[1]>0 and "  /  Level "..ref[1] or "").."  /  "..(#steps==0 and "Add your steps inside." or steps[1][2]),
          nil,"Details",function()open(n)end,complete and "Reopen" or state=="In progress" and "Pause" or "Start",function()
            r.started=complete or state~="In progress" r.finished=false p.routes1912[n]=r
          end)
        row.rook=ref[6]
        row.search=reference(n).." "..(ref[6] and "rookgaard " or "")..ref[2].." "..ref[3]..(ref[5] and " origins" or "")
      end
    end
  elseif s.tab<=4 then
    local kind=({"","book","bosses","tasks"})[s.tab]
    local set=p[kind]
    local catalog=s.tab==2 and union(union(species,p.kills),s.read or {}) or s.tab==3 and OriginBossTiers or d.guide.tasks
    for _,key in ipairs(d.keys(union(catalog,set)))do
      local n=key
      local rec=set[n]
      local spec=kind=="tasks" and catalog[n]
      local amount=rec and rec.done+rec.seen or 0
      local goal=rec and rec.goal or spec and spec[1] or 0
      local state=not rec and "Not started" or rec.done>=goal and "Complete" or amount>=goal and "Verify" or "In progress"
      local info=kind=="bosses" and ((catalog[n] and "Origins tier "..catalog[n].." / " or "")..d.timer(n)) or
        kind=="book" and ("Session "..(d.session[n] or 0).." / Observed overall "..(p.kills[n] or 0)) or
        ((spec and spec[2] and "Boss: "..spec[2].." / " or "")..(rec and table.concat(rec.names,", ") or spec[3] or n))
      if spec then info="Level "..spec.level.." / "..spec.points.." points / "..info end
      local link=kind=="bosses" and d.guide.bossInfo[n]
      if link then info="Level "..link[1].." / "..link[2].." / "..info end
      if p.once16 and p.once16[kind] and p.once16[kind][n] then info="Done once / "..info end
      local input=fields("Confirmed",rec and rec.done or 0,"Goal",goal>0 and goal or "")
      if kind=="bosses" then input[5]="Cooldown min" input[6]=rec and rec.minutes or 0 end
      if kind=="tasks" and rec then input[5]="Species" input[6]=rec and table.concat(rec.names,",") or spec[3] or n end
      local draft=s.tab==2 and s.read and s.read[n]
      if draft then
        input[2]=draft[1] input[4]=draft[2]
        info="Visible tracker: "..draft[1].." / "..draft[2]..". Review before saving."
        state="Verify"
      end
      local function apply(a)
        if not d.valid(n) then return "Check creature name." end
        local actual,target=d.number(a[1]),d.number(a[2])
        if not actual or not target or target==0 then return "Enter confirmed kills and a positive goal." end
        local next={done=actual,goal=target,seen=0}
        if kind=="bosses" then
          next.minutes=d.number(a[3])
          if not next.minutes or next.minutes>525600 then return "Check cooldown minutes." end
        elseif kind=="tasks" then
          next.names=d.split(rec and a[3] or spec[3] or n,",")
          for _,v in ipairs(next.names) do if not d.valid(v) then return "Check species names." end end
        end
        set[n]=next
        if s.read then s.read[n]=nil end
      end
      local label=goal>0 and ((rec and rec.seen>0 and "~" or "")..amount.." / "..goal) or
        (kind=="bosses" and (catalog[n] and "Tier "..catalog[n] or "Custom") or (p.kills[n] or 0).." observed")
      card(n,n,label,state,goal>0 and math.min(1,amount/goal) or 0,info..(rec and (" / "..rec.seen.." observed. Save confirms your count and clears estimates.") or " / Verify local targets."),
        input,rec and "Confirm" or "Track",apply)
    end
  elseif s.tab==5 then
    local stock=d.allocated()
    local links={}
    for k,r in pairs(p.items)do if links[r.label]~=nil then links[r.label]=false else links[r.label]=k end end
    for _,key in ipairs(d.keys(d.guide.outfits))do
      local n=key
      if not s.parent or s.parent==n then
        local data=d.guide.outfits[n]
        local done,total,tracked=0,0,false
        for i=2,#data do
          local group=parts(data[i])
          for j=2,#group do
            local qty,item=group[j]:match("^(%d+) (.+)$")
            local label=d.clean(n.." "..group[1].." "..item)
            local r=stock[label] or p.manual[label]
            local prev=links[label]
            local linked=p.items[prev]
            local have,need=r and r.have or 0,r and r.goal or tonumber(qty)
            if have>=need then done=done+1 end
            total=total+1 tracked=tracked or r
            if s.parent then
              local info=group[1].." / "..math.max(0,need-have).." left / "..(r and ("Stash estimate "..(r.stash or 0)..". ") or "").."With ID, exclude open bags and stash from Set aside."
              card(label,item,group[1].."   "..have.." / "..need,have>=need and "Complete" or r and "In progress" or "Not started",
                math.min(1,have/need),info,fields("Set aside",linked and linked.banked or have,"Need",need,"Item ID",linked and linked.id or ""),"Save",function(a)
                local amt,goal,id=d.number(a[1]),d.number(a[2]),d.number(a[3])
                if prev==false or not amt or not goal or goal<1 or (a[3]~="" and (not id or id<1 or id>65535)) then return "Check counts, item ID or duplicate labels." end
                d.material(label,item,amt,goal,id,prev)
              end,prev==nil and (have<need and "Fill" or "Clear") or nil,function()
                if prev~=nil then return "Use Save for linked items." end
                d.material(label,item,have<need and need or 0,need)
              end)
            end
          end
        end
        if s.parent and total==0 then
          card("npc","Elizabeth","Speak to NPC","No materials",0,data[1])
        elseif not s.parent then
          local row=card(n,n,total==0 and "Speak to NPC" or done.." / "..total.." ready",p.finished[n] and "Complete" or tracked and "In progress" or "Not started",
          p.finished[n] and 1 or done/math.max(1,total),data[1],nil,"Materials",function()open(n)end,p.finished[n] and "Reopen" or "Complete",function()p.finished[n]=not p.finished[n]end)
          row.search=table.concat(data," ")
        end
      end
    end
  elseif s.tab==6 then
    local ids=union(p.stashCounts or {},s.draft or {})
    local labels={}
    for _,r in pairs(p.items) do ids[tostring(r.id)]=true labels[tostring(r.id)]=r.label end
    for _,key in ipairs(d.keys(ids))do
      local id=key
      local q=d.stored(id)
      local pending=s.draft and s.draft[id]
      card(id,"ID "..id,q.." stored",pending and "Verify" or "Estimated",0,labels[id] or "Only enter the amount in the stash.",
        fields("Stash total",pending or q),"Save",function(a)
          local v=d.number(a[1])
          if not v or (StashBusy172 and StashBusy172()) or d.stored(id)~=q or s.originalCount~=q.." stored" then return "Check quantity or refresh after deposits." end
          p.stashCounts=p.stashCounts or {} p.stashCounts[id]=v>0 and v or nil
          if s.draft then s.draft[id]=nil end
        end)
    end
  elseif s.tab==7 then
    for _,key in ipairs(d.keys(OriginRewards))do
      local n=key
      local ap=OriginRewards[n]
      local got=(p.ap1912 or {})[n] or 0
      card(n,n,got.." / "..ap.." AP",got==ap and "Complete" or got>0 and "In progress" or "Not started",got/ap,
       "Origins attribute points. Count only rewards already received on this character. Some totals span multiple chests.",
       fields("AP claimed",got),"Save",function(a)
        local v=d.number(a[1])
        if not v or v>ap then return "Enter 0 to "..ap.." points." end
        p.ap1912=p.ap1912 or {} p.ap1912[n]=v
       end)
    end
  elseif s.tab==8 then
    if s.parent then
      for _,speciesName in ipairs(s.location or {})do
        local mob=speciesName
        local entry=p.book[mob]
        card(mob,mob,(d.session[mob] or 0).." this session",entry and "Tracked" or "Browse",0,
          "Open this creature in Bestiary to confirm progress or set a goal. Regional lists may cover several caves.",
          nil,"View goal",function()
            s.tab=2 s.parent=nil s.selected=nil s.query=mob s.page=1 s.filter=1 s.read=nil
          end)
      end
    else
      for _,r in ipairs(s.hunts or {})do
        local location,mobs=r[1],r[5]
        local count=r[2]>0 and r[2].." goals" or r[4]>0 and r[4].." seen species" or #mobs.." species"
        local row=card(location,location,count,r[2]>0 and "Matched" or "Browse",0,r[3],nil,"Creatures",function()
          s.location=mobs open(location)
        end)
        row.search=table.concat(mobs," ")
      end
    end
  elseif s.tab==9 then
    Shop175.cards(card,fields)
  elseif s.tab==11 then
    local rows=s.report
    if not rows or rows.owner~=s.owner then error("Quest Log character changed") end
    local function apply(v)
      local route=p.routes1912[v.name] or {}
      route.started=true
      if v.complete then route.finished=true end
      p.routes1912[v.name]=route
    end
    if rows.done>0 then
      card("summary","Quest Log",#rows.." matched",rows.done.." completed",rows.done/#rows,
        "Apply done marks only rows labelled (completed). Other quests and existing checks stay unchanged.",
        nil,"Apply done",function()
          for _,v in ipairs(rows)do if v.complete then apply(v) end end
          s.report.applied=true
        end)
    end
    for _,entry in ipairs(rows)do
      local v=entry
      local route=p.routes1912[v.name] or {}
      local label=route.finished and "Complete" or route.started and "Tracking" or "Not tracked"
      local canApply=not route.finished and (v.complete or not route.started)
      card(v.name,v.name,v.complete and "Log complete" or "Listed",label,route.finished and 1 or 0,
        v.complete and "The game marks this quest completed. Save updates your local journal only." or
        "No completion label. Track locally if you want to follow this quest. This does not accept it in game.",
        nil,canApply and (v.complete and "Save done" or "Track") or nil,function()apply(v)end,
        "Details",function()s.tab=1 open(v.name)end)
    end
  elseif s.tab==10 then
    for i,text in ipairs(s.report.lines)do
      local line=tostring(text)
      local id=tonumber(line:match("^%a+ %d+ x (%d+)") or line:match("^%a+ (%d+) .* @ "))
      local key=line:match("^Total ") and line or id and "Item "..id or "Entry "..i
      local row=card(i,key,s.report.title,"Review",0,line)
      row.itemId=id
    end
  end
  return list
end
local function show(w,b) if b then w:show() else w:hide() end end
local function place(w,x,y,width,height)
  w:setMarginLeft(x) w:setMarginTop(y) w:setWidth(width) w:setHeight(height)
end
local function paint(w,v)
  v=tostring(v or "")
  if w:getText()~=v then w:setText(v) end
end
-- Atlas numbered left to right. Boundaries follow the gutters in journal.png.
local xs={0,252,501,750,999,1254}
local ys={0,250,496,743,985,1239}
local subjects={
 {15,"hydra"},{24,"tortoise","turtle"},{12,"spider","arachn","tarantula"},
 {11,"wolf","wolves","hound","warg"},{13,"orc ","^orc$","orc$","troll","goblin"},
 {5,"zyrtarch","dragon","drake","wyrm"},{14,"demon","devil","hell","infernal"},
 {4,"chalice","goblet","wine"},{2,"halls of hope","portal","gate","temple"},
 {25,"potion","vial","flask","blood","phial"},{6,"energy","lightning","thunder","lloyd"},
 {7,"death","dead","skull","bone","skeleton","undead","vampir","ghost","crypt","tenebris"},
 {8,"ice","frost","frozen","crystal","glacier","snow","svargrond"},
 {9,"earth","tree","forest","root","wood","thorn","plant","jungle"},
 {10,"holy","light ","sun","angel","divine"},{3,"fire","flame","lava","burn"},
 {23,"king","queen","royal","crown","noble","prince","emperor"},
 {19,"knight","warrior","guard","helmet","armor","armour","shield","barbarian"},
 {20,"wizard","witch","magic","mage","druid","sorcer","jester","shaman"},
 {18,"hunter","assassin","ranger","hood","archer","rogue","thief"},
 {16,"sword","weapon","blade","axe","arena","battle","spear","war "},
 {21,"treasure","gold","chest","coin","jewel","riches","vault"},
 {22,"map","island","journey","travel","explor","expedition","desert","cave","path"},
 {1,"tome","book","knowledge","library","spell"},{17,"bag","pack","supplies"}
}
local defaults={1,11,23,16,18,17,21,22,21,1,1}
local function picture(s,row)
  local n=row.name:lower()
  local item=row.itemId or s.tab==6 and tonumber(row.key) or
    (row.inputs[5]=="Item ID" and tonumber(row.inputs[6]))
  local fallback=defaults[s.tab]
  if s.tab==1 and s.parent and row.key:sub(1,1)=="i" or s.tab==5 and s.parent then fallback=17 end
  for _,match in ipairs(subjects)do
    for i=2,#match do
      if n:find(match[i]) then return match[1],item end
    end
  end
  return fallback,item
end
local function atlasPath()
  local folder="cavebot_1.4"
  local ok,current=pcall(function()return modules.game_bot.contentsPanel.config:getCurrentOption().text end)
  if ok and type(current)=="string" and current:match("^[%w_. %-]+$") then folder=current end
  local file="/bot/"..folder.."/dashboard/journal.png"
  if g_resources and g_resources.fileExists and not g_resources.fileExists(file) then
    file="/bot/cavebot_1.4/dashboard/journal.png"
    if not g_resources.fileExists(file) then return nil end
  end
  return file
end
local sightings={}
local function observe()
  for _,mob in ipairs(getSpectators()) do
    if mob:isMonster() then
      local outfit=mob:getOutfit()
      if outfit and type(outfit.type)=="number" and outfit.type>0 then
        sightings[mob:getName():lower()]=outfit
      end
    end
  end
end
local function illustrate(a,parent,id,item,w,h,outfit)
  local side=math.min(w-16,h-80,112)
  if side<24 then return false end
  local function center(v,d)
    place(v,math.floor((w-d)/2),24+math.floor((h-70-d)/2),d,d)
    v:show()
  end
  if outfit and side>=48 then
    local ok=pcall(function()
      a.mob=a.mob or UI.createWidget("JournalCreature",parent)
      if a.mob:setOutfit(outfit)==false then return end
      center(a.mob,math.min(88,side))
      a.displayed=true
    end)
    if ok and a.displayed then return true end
    if a.mob then a.mob:hide() end
  end
  if item and item>0 and item<=65535 and side>=32 then
    local ok=pcall(function()
      if g_things and g_things.isValidDatId and not g_things.isValidDatId(item,0) then return end
      a.item=a.item or UI.createWidget("JournalItem",parent)
      if a.item:setItemId(item)==false then return end
      center(a.item,32)
      a.displayed=true
    end)
    if ok and a.displayed then return true end
    if a.item then a.item:hide() end
  end
  if not a.image then
    local path=atlasPath()
    if not path then return false end
    a.image=UI.createWidget("JournalPicture",parent)
    a.image:hide()
    if a.image:setImageSource(path)==false then return false end
    a.loaded=true
  end
  if not a.loaded then return false end
  local x,y=(id-1)%5+1,math.floor((id-1)/5)+1
  local clip={x=xs[x],y=ys[y],width=xs[x+1]-xs[x],height=ys[y+1]-ys[y]}
  if a.image:setImageClip(clip)==false then return false end
  center(a.image,side)
  return true
end
local function emblem(card,idx,w,h,s,row)
  local scale=math.min(7,math.floor((h-70)/9))
  local a=card.art
  local id,item=picture(s,row)
  local outfit=(s.tab==2 or s.tab==3) and sightings[row.name:lower()]
  local key=table.concat({idx,w,h,id,item or 0,outfit and outfit.type or 0},":")
  if a.last==key then return end
  a.last=key
  a.displayed=false
  if a.item then a.item:hide() end
  if a.mob then a.mob:hide() end
  if a.image then a.image:hide() end
  local ok,drawn=pcall(illustrate,a,card.w,id,item,w,h,outfit)
  if ok and drawn then
    for i=1,#a do a[i]:hide() end
    return
  end
  local used=0
  if scale>=2 then
    for y,line in ipairs(icons[idx])do
      for start,run in line:gmatch("()(1+)") do
        used=used+1
        local bar=a[used] or UI.createWidget("JournalInk",card.w)
        a[used]=bar
        bar:setBackgroundColor(y<4 and "#f1dda9" or colors[idx])
        place(bar,math.floor((w-9*scale)/2)+(start-1)*scale,24+math.floor((h-70-9*scale)/2)+(y-1)*scale,#run*scale,scale)
        bar:show()
      end
    end
  end
  for i=used+1,#a do a[i]:hide() end
end
local function make(parent,style)
  return assert(UI.createWidget("Journal"..style,parent))
end
function Journal1912(window,back)
  importStyle("/dashboard/journal.otui")
  local pane=make(window,"Pane")
  local s={pane=pane,tab=1,page=1,filter=1,query=""}
  local nav,tiles,inputs,labels={},{},{},{}
  local function new(style)return make(pane,style)end
  local home,search,filter,extra,heading,empty=new("Button"),new("Input"),new("Button"),new("Button"),new("Text"),new("Text")
  local frame=new("Panel")
  local name,info,save,other=new("Text"),new("Text"),new("Button"),new("Button")
  local description=new("Text")
  local searchLabel,utility=new("Text"),new("Button")
  local modes={"All","Not started","Active","Done","Rookgaard"}
  local redraw
  local function changed()
    s.list=nil s.bound=nil s.notice=nil
  end
  local function selectTab(i)
    s.tab=i s.parent=nil s.selected=nil s.page=1 s.filter=1 s.query="" s.draft=nil s.read=nil s.new=nil
    s.location=nil s.hunts=nil changed() paint(search,"")
  end
  local function bind(w,fn)
    w.onClick=function()
      if not s.visible then return end
      local ok=pcall(function()
        if Collections18.stashOwner()~=s.owner then selectTab(1) return end
        fn()
      end)
      if not ok then s.notice="Control unavailable. Check the client or use Main." end
      redraw()
    end
  end
  local function choose(key)
    s.selected=key s.bound=nil s.notice=nil s.new=nil
  end
  local function perform(secondary)
    local r=s.row
    local fn=r and (secondary and r.alt or r.run)
    if not fn then return end
    local values={}
    for i=1,3 do values[i]=inputs[i]:getText():match("^%s*(.-)%s*$") end
    local err=fn(values)
    if err then s.notice=err return end
    s.data.commit()
    s.new=nil changed()
    paint(search,s.query)
  end
  local function addNew()
    local d=s.data
    local kind=({"quests","book","bosses","tasks"})[s.tab]
    s.new={name="New "..sections[s.tab].." entry",key=false,info="Use the exact server name. New progress starts at zero.",action="Create",
      inputs=s.tab==1 and fields("Quest name","","First step","") or s.tab==4 and fields("Name","","Goal","","Species","") or fields("Name","","Goal",""),
      run=function(a)
        local n=s.tab==1 and a[1] or d.clean(a[1])
        if not d.valid(n) or d.p[kind][n] then return "Enter a unique name." end
        if s.tab==1 then
          if QuestIndex1912[n] or a[2]=="" or #a[2]>150 then return "Choose a new title and add the first step." end
          d.p.quests[n]={{label=a[2],done=false}}
        else
          local goal=d.number(a[2])
          if not goal or goal==0 then return "Enter a positive goal." end
          local r={done=0,seen=0,goal=goal}
          if s.tab==3 then r.minutes=0 end
          if s.tab==4 then
            r.names=d.split(a[3]~="" and a[3] or n,",")
            for _,v in ipairs(r.names)do if not d.valid(v) then return "Check species names." end end
          end
          d.p[kind][n]=r
        end
        s.query=n s.selected=n s.filter=1 s.page=1
      end}
    s.bound=nil
  end
  local function tool()
    if s.parent then
      s.parent=nil s.selected=nil s.page=1 s.filter=1 s.query="" paint(search,"")
    elseif s.tab<=4 then return addNew()
    elseif s.tab==6 then
      s.draft=s.data.stash()
      if not s.draft then s.notice="Open the game stash. No readable quantities." return end
      s.filter=3 s.page=1
    elseif s.tab==8 then
      s.hunts=s.data.hunts() s.page=1 s.filter=1 s.query="" choose(nil) paint(search,"")
    elseif s.tab>=9 then selectTab(1) return
    else s.filter=3 s.page=1 end
    changed()
  end
  local function setup()
    for i,t in ipairs(sections)do
      local index=i
      nav[i]=new("Button") paint(nav[i],t)
      bind(nav[i],function()selectTab(index)end)
    end
    for i=1,8 do
      local tile={w=new("Card"),art={}}
      tiles[i]=tile
      bind(tile.w,function()if tile.row then choose(tile.row.key) end end)
    end
    for i=1,3 do inputs[i]=new("Input") labels[i]=new("Text") end
    paint(home,"Menu") bind(home,back)
    bind(filter,function()
      if s.tab==8 then s.filter=s.filter==1 and 2 or 1 s.page=1 choose(nil) return end
      s.filter=s.filter%(s.tab==1 and not s.parent and 5 or 4)+1 s.page=1 choose(nil) end)
    bind(extra,tool)
  bind(utility,function()
    if s.tab==11 then
      local rows,msg=Collections18.readLog()
      if not rows then s.notice=msg return end
      s.report=rows selectTab(11) return
    elseif s.tab==1 then
      s.filter=s.filter==5 and 1 or 5 s.page=1 choose(nil)
    elseif s.tab==2 then
      local rows=s.data.tracker()
      if not rows then s.notice="Open the Bestiary Tracker first." return end
      s.read={}
      for _,line in ipairs(rows)do
        local a=s.data.split(line,"|")
        s.read[a[2]]={a[3],a[4]}
      end
      s.filter=3 s.page=1 choose(nil) s.list=nil
    else s.filter=1 s.page=1 choose(nil) end
    s.query="" paint(search,"")
  end)
    bind(save,function()perform(false)end)
    bind(other,function()perform(true)end)
    search:setTooltip("Search names, items and notes. Clear the field to see all.")
    search.onTextChange=function()
      if s.visible and search:getText()~=s.query then
        s.query=search:getText() s.page=1 choose(nil) redraw()
      end
    end
  end
  local function render()
    if (s.tab==2 or s.tab==3) and getSpectators then pcall(observe) end
    local d=Collections18.library()
    if not d then error("Offline") end
    if s.owner~=Collections18.stashOwner() then
      s.owner=Collections18.stashOwner() selectTab(1)
    end
    s.data=d
    if s.tab==8 and not s.hunts then s.hunts=d.hunts() end
    local w,h=pane:getWidth(),pane:getHeight()
    if w<400 or h<210 then w=window:getWidth()-32 h=window:getHeight()-133 end
    local cols=3
    local detail=h>=375 and 118 or 108
    local across=math.floor((w-58)/8)
    place(home,1,1,51,25)
    for i,v in ipairs(nav)do
      place(v,55+(i-1)*across,1,across-2,25)
      v:setColor(i==s.tab and colors[i] or "#d4d2cb")
      paint(v,across<65 and ({"Quests","Beasts","Bosses","Tasks","Outfits","Stash","AP","Hunts"})[i] or sections[i])
    end
    local sw=math.min(180,math.floor(w*.24))
    local rich=w>=590
    show(searchLabel,rich)
    if rich then place(searchLabel,6,34,46,23) paint(searchLabel,"Search") end
    place(search,rich and 53 or 6,34,sw,23)
    local fx=sw+(rich and 59 or 12)
    place(filter,fx,34,92,23)
    place(utility,fx+96,34,85,23)
    paint(utility,s.tab==11 and "Rescan" or s.tab==1 and not s.parent and "Rookgaard" or s.tab==2 and "Read tracker" or "Clear")
    show(utility,s.tab~=1 or not s.parent)
    place(extra,w-102,34,96,23)
    place(heading,fx+187,34,w-fx-291,23)
    show(filter,s.tab<9 and not (s.tab==8 and s.parent))
    paint(filter,s.tab==8 and (s.filter==1 and "All places" or "Matches") or modes[s.filter].."  +")
    paint(extra,s.parent and "Return" or s.tab<=4 and "+ New" or s.tab==6 and "Read stash" or s.tab==8 and "Refresh" or s.tab>=9 and "Quests" or "Active")
    local space=h-detail-70
    local rows=space>=194 and 2 or 1
    local size=rows*cols
    local width,height=math.floor(w/cols)-5,math.floor(space/rows)-4
    local items={}
    if not s.list then
      s.list=goals(s,d)
      if s.tab==1 and not s.parent and storage.combat15 and storage.combat15.slot==6 then
        table.sort(s.list,function(a,b)
          if (a.rook or false)~=(b.rook or false) then return a.rook==true end
          return a.name<b.name
        end)
      end
    end
    local q=d.clean(s.query)
    for _,r in ipairs(s.list) do
      local match=s.filter==5 and r.rook or s.filter==1 or s.filter==2 and r.state=="Not started" or s.filter==4 and r.state=="Complete"
        or s.filter==3 and r.state~="Not started" and r.state~="Complete"
      if s.tab==8 then match=s.filter==1 or r.state=="Matched" end
      if match and (q=="" or (r.name.." "..r.info.." "..(r.search or "")):lower():find(q,1,true)) then if q~="" and r.name:lower()==q then table.insert(items,1,r) else items[#items+1]=r end end
    end
    local pages=math.max(1,math.ceil(#items/size))
    s.page=math.max(1,math.min(s.page,pages))
    paint(heading,#items.."   |   "..s.page.." / "..pages)
    heading:setColor("#ecd395")
    show(empty,#items==0)
    place(empty,12,70,w-24,38)
    paint(empty,s.tab==8 and "No matches. Clear filters or track a Bestiary or Grizzly goal." or "No results. Clear search, change the filter or add a new entry.")
    local first=(s.page-1)*size
    local active=s.new
    for i=1,size do local r=items[first+i] if not active and r and r.key==s.selected then active=r end end
    active=active or items[first+1]
    s.row=active
    for i,tile in ipairs(tiles)do
      local row=i<=size and items[first+i] or nil
      tile.row=row
      local v=tile.w
      show(v,row)
      if row then
        place(v,3+((i-1)%cols)*(width+5),64+math.floor((i-1)/cols)*(height+4),width,height)
        local label=row.name
        local max=math.floor((width-13)/7)
        if #label>max then label=label:sub(1,max-2)..".." end
        paint(v.caption,label) paint(v.count,row.count) paint(v.state,row.state)
        v.caption:setColor(row==active and "#ffdc90" or "#e6e3da")
        v.caption:setBackgroundColor(row==active and "#59472e" or "#232426")
        v.state:setColor(row.state=="Complete" and "#98de9d" or row.state=="Verify" and "#ffbc72" or "#c6c6c4")
        v:setTooltip(row.name.." / "..row.info)
        local fill=v.meter.fill
        fill:setBackgroundColor(row.value>=1 and "#72b87d" or colors[s.tab])
        show(fill,row.value>0)
        fill:setWidth(math.max(1,math.floor((width-18)*row.value)))
        local icon=s.tab
        if s.tab==1 then
          if s.parent then
            local k=row.key:sub(1,1)
            icon=k=="i" and 6 or k=="m" and (row.name:find("Fire") and 4 or row.name:find("Halls") and 8 or 3) or 1
          elseif row.name:find("Outfit") then icon=5
          elseif row.name:find("Arena") or row.name:find("Sword") then icon=4
          elseif row.rook then icon=8 end
        end
        emblem(tile,icon,width,height,s,row)
      end
    end
    local top=h-detail
    place(frame,2,top,w-4,detail-2)
    place(name,10,top+5,w-20,18)
    name:setColor(colors[s.tab])
    paint(name,(s.parent and active and active.name~=s.parent and s.parent.."   /   " or "")..(active and active.name or sections[s.tab] or (s.report and s.report.title) or "NPC shop"))
    local detailText=active and active.info or "Search by name or select a different section."
    local max=math.floor((w-25)/7)
    local firstLine=detailText:sub(1,max)
    if #detailText>max then firstLine=firstLine:match("^(.*) ") or firstLine end
    place(info,10,top+23,w-20,16) paint(info,firstLine)
    place(description,10,top+39,w-20,16) paint(description,detailText:sub(#firstLine+1))
    local fields=active and active.inputs or {}
    if active and not s.selected and not s.new then s.selected=active.key end
    local right=w-10
    for _,a in ipairs({{save,active and active.action},{other,active and active.second}})do
      show(a[1],a[2])
      if a[2] then right=right-94 place(a[1],right,h-34,90,25) paint(a[1],a[2]) end
    end
    local step=math.floor((right-12)/math.max(1,#fields/2))
    for i=1,3 do
      local label=fields[2*i-1]
      show(inputs[i],label) show(labels[i],label)
      if label then
        local x=10+(i-1)*step
        place(labels[i],x,h-51,step-4,16) paint(labels[i],label)
        place(inputs[i],x,h-34,step-5,24)
        if not active or s.bound~=active.key then paint(inputs[i],fields[2*i]) end
      end
    end
    if active and s.bound~=active.key then s.originalCount=active.count end
    s.bound=active and active.key
    paint(window.foot,s.notice or s.tab==11 and (s.report.applied and "Completed quests saved locally." or "Quest Log review. Check the matches before saving.") or s.tab==8 and s.hunts.hint or s.tab==10 and s.report.title.."  /  "..#s.report.lines.." rows. Select a card to review." or s.tab==9 and "NPC shop. Saving edits the plan only. Preview and confirm in Inventory." or (s.tab==1 and "Search by name or item. Start tracks locally. Origins opens access routes." or
      "Select a card for details. Estimates use local observations. Back and Next change pages."))
  end
  local function restore()
    pane:hide() s.visible=false
  end
  redraw=function()
    local ok,why=pcall(render)
    s.error=not ok and tostring(why):sub(-68) or nil
    if not ok then restore() back() paint(window.foot,"Journal: "..s.error) end
  end
  function s.close()restore()end
  function s.refresh()
    if s.visible then if s.tab<8 and (s.tab~=1 or s.parent) or s.owner~=Collections18.stashOwner() then s.list=nil end redraw() end
  end
  function s.turn(n)s.page=s.page+n choose(nil) redraw()end
  function s.open(section,report)
    s.report=report
    s.visible=true pane:show() if pane.raise then pane:raise() end
    s.owner=Collections18.stashOwner()
    selectTab(section or 1) redraw()
  end
  local ok,err=pcall(setup)
  if not ok then pane:destroy() error(err) end
  return s
end
