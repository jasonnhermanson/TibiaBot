-- A chapter is a stable hash, heading and one or more source paragraphs.
-- Pagination splits the display only. All fragments toggle the same paragraph.
local gold,mint,ink,muted="#edcc8d","#80d1bb","#dfebe9","#a0b9c1"
local function place(v,x,y,w,h)
  v:setMarginLeft(x) v:setMarginTop(y) v:setWidth(w) v:setHeight(h) v:show()
end
local function wrap(t,n)
  local lines,line={},""
  for word in t:gmatch("%S+") do
    if #line+#word+1>n and #line>0 then lines[#lines+1]=line line="" end
    while #word>n do lines[#lines+1]=word:sub(1,n) word=word:sub(n+1) end
    line=line=="" and word or line.." "..word
  end
  if line~="" or #lines==0 then lines[#lines+1]=line end
  return lines
end
local function pages(ch,width,height)
  local out={{}}
  local left=height
  for i=3,#ch do
    local lines=wrap(ch[i],math.floor((width-58)/7))
    local first=1
    while first<=#lines do
      if left<38 or (first==1 and #lines*16+18<=height and #lines*16+18>left) then
        out[#out+1]={} left=height
      end
      local last=math.min(#lines,first+math.floor((left-18)/16)-1)
      local h=math.max(38,(last-first+1)*16+18)
      local page=out[#out]
      page[#page+1]={index=i-2,text=table.concat(lines,"\n",first,last),height=h}
      left=left-h first=last+1
    end
  end
  return out
end
local styled
function QuestReader25(window,back)
  if not QuestAreas25 then dofile("/collection/areas25.lua") end
  if not styled then importStyle("/dashboard/reader.otui") styled=true end
  local regions,counts={},{}
  for _,row in ipairs(QuestAreas25) do
    for i=2,#row do
      local r=row[i]
      if not counts[r] then regions[#regions+1]=r end
      counts[r]=(counts[r] or 0)+1
    end
  end
  table.sort(regions)
  table.insert(regions,1,"All regions")
  counts[regions[1]]=#QuestAreas25
  local pane=UI.createWidget("AtlasPane",window)
  pane:hide()
  local search=UI.createWidget("AtlasSearch",pane)
  search:setTooltip("Search quest names and locations")
  local art=UI.createWidget("AtlasArt",pane)
  pcall(function()art:setImageSource("/bot/cavebot_1.4/dashboard/skyline.png")end)
  local s,p,role,draw,turn,render,stats,selected,chapter,book
  local pool,used={},{}
  local function widget(kind,x,y,w,h)
    local list=pool[kind] or {}
    pool[kind]=list
    local i=(used[kind] or 0)+1
    used[kind]=i
    list[i]=list[i] or UI.createWidget("Atlas"..kind,pane)
    place(list[i],x,y,w,h)
    return list[i]
  end
  local function label(x,y,w,h,t,color,bg)
    local v=widget("Text",x,y,w,h)
    v:setText(t) v:setColor(color or ink) v:setBackgroundColor(bg or "#00000000")
    return v
  end
  local function live()
    local d=Collections18.library()
    if d and d.p==p then return d end
  end
  local function exit(home)
    s.close() back(home)
  end
  local function button(x,y,w,h,t,fn,on,tip)
    local v=widget("Action",x,y,w,h)
    local n=math.floor((w-8)/7)
    v:setText(#t>n and t:sub(1,n-2)..".." or t)
    v:setTooltip(tip or t)
    v:setColor(on and gold or ink)
    v:setBackgroundColor(on and "#364035" or "#192f39")
    v.onClick=function()
      if not s.visible then return end
      if not live() then exit(true) return end
      fn()
      if s.visible then draw() end
    end
    return v
  end
  local function active(name)
    local r=p.routes1912[name] or {}
    local checks=(p.reader25 or {})[name] or {}
    if r.finished then return false end
    if r.started or next((p.guideChecks24 or {})[name] or {}) then return true end
    for _,v in pairs(checks) do if next(v) then return true end end
    return false
  end
  local function choose(row,i)
    selected=row chapter=i or 1 s.page=1 s.menu=nil
    local id=assert(QuestBooks24[row[1]])
    if not book or book.id~=id then
      dofile("/collection/books/"..id..".lua")
      book=assert(QuestBook24)
      assert(book.id==id)
    end
    if not book[chapter] then chapter=1 end
  end
  local function filter()
    local matches={}
    local q=search:getText():lower()
    for index,row in ipairs(QuestAreas25) do
      local name=row[1]
      local hit=s.region==regions[1]
      for j=2,#row do if row[j]==s.region then hit=true end end
      if hit and (name:lower():find(q,1,true) or QuestPlaces25[index]:find(q,1,true)) and (s.mode==1 or
        (s.mode==2 and (QuestIndex1912[name] or {})[5]) or (s.mode==3 and active(name))) then
        matches[#matches+1]=row
      end
    end
    return matches
  end
  local function toggle(i)
    local d=live()
    if not d then return end
    local name,key=selected[1],book[chapter][1]
    p.reader25=p.reader25 or {}
    local sections=p.reader25[name] or {}
    p.reader25[name]=sections
    local checks=sections[key] or {}
    sections[key]=checks
    local k="step"..i
    checks[k]=not checks[k] or nil
    p.lastReader25={name,chapter}
    d.commit()
  end
  local function menu(kind)
    s.menu=s.menu~=kind and kind or nil s.offset=1
  end
  turn=function(delta)
    if s.menu then s.offset=math.max(1,math.min(s.max,s.offset+delta))
    elseif selected then
      local nextPage=s.page+delta
      if nextPage<1 and chapter>1 then choose(selected,chapter-1) s.page=99999
      elseif nextPage>s.total and chapter<#book then choose(selected,chapter+1)
      else s.page=math.max(1,math.min(s.total,nextPage)) end
    end
  end
  local function picker(x,y,w,h)
    local area=s.menu=="region"
    local options=area and regions or book
    local size=math.max(1,math.floor((h-36)/30))
    s.max=math.ceil(#options/size)
    s.offset=math.min(s.offset,s.max)
    for k=1,size do
      local i=(s.offset-1)*size+k
      local v=options[i]
      if not v then break end
      local title=area and (v.."  ("..counts[v]..")") or (i.."   "..v[2])
      button(x,y+(k-1)*30,w,27,title,function()
        if area then s.region=v s.start=1 s.menu=nil else choose(selected,i) end
      end,area and v==s.region or not area and i==chapter)
    end
    button(x,y+h-31,60,27,"<",function()turn(-1)end)
    button(x+64,y+h-31,w-128,27,"Close  "..s.offset.."/"..s.max,function()s.menu=nil end)
    button(x+w-60,y+h-31,60,27,">",function()turn(1)end)
  end
  render=function()
    for _,list in pairs(pool) do for _,v in ipairs(list) do v:hide() end end
    used={}
    local w,h=pane:getWidth(),pane:getHeight()
    if w<400 or h<210 then w=window:getWidth()-32 h=window:getHeight()-133 end
    s.width,s.height=window:getWidth(),window:getHeight()
    local side=math.min(248,math.floor(w*.36))
    local x=s.focus and 8 or side+13
    local width=w-x-8
    local list=filter()
    local size=math.max(1,math.floor((h-177)/30))
    local found
    for i,v in ipairs(list) do if v==selected then found=i end end
    if not found then
      selected=nil s.focus=false
      if s.menu=="chapter" then s.menu=nil end
      if list[1] then choose(list[1]) end
    end
    s.start=math.min(s.start,math.floor(math.max(0,#list-1)/size)*size+1)
    if s.locate and found then s.start=math.floor((found-1)/size)*size+1 end
    s.locate=nil
    button(6,5,91,26,"Dashboard",function()exit(true)end)
    stats=label(105,5,w-299,26,"",mint)
    button(w-192,5,100,26,"Classic",function()exit(false)end,false,"Auto log, checklists, puzzles and quest controls")
    button(w-87,5,80,26,s.focus and "Browse" or "Focus",function()
      if selected then s.focus=not s.focus s.menu=nil s.locate=true end
    end,s.focus)
    if s.focus then search:hide() else
      label(8,37,side-8,22,"QUESTS     "..#list.." / "..#QuestAreas25,gold)
      label(8,62,49,25,"Search",muted)
      place(search,57,62,side-55,25)
      button(7,92,side-5,25,s.region.."  ("..counts[s.region]..")  v",function()menu("region")end,s.menu=="region")
      local a=math.floor((side-6)/3)
      for i,t in ipairs({"All","Origins","Active"}) do
        button(7+(i-1)*a,121,a-2,25,t,function()s.mode=i s.start=1 s.menu=nil end,i==s.mode)
      end
      for k=1,size do
        local v=list[s.start+k-1]
        if not v then break end
        local done=(p.routes1912[v[1]] or {}).finished
        button(7,151+(k-1)*30,side-5,27,(done and "[x] " or active(v[1]) and "+ " or "")..v[1],
          function()choose(v)end,v==selected)
      end
      button(7,h-26,38,24,"<",function()s.start=math.max(1,s.start-size)end)
      label(53,h-26,side-92,24,(#list==0 and 0 or s.start).." - "..math.min(#list,s.start+size).." / "..#list,muted)
      button(side-36,h-26,38,24,">",function()if s.start+size<=#list then s.start=s.start+size end end)
    end
    art:hide()
    window.foot:setText("Back / Next turns pages and sections. Classic opens Auto log and checklists.")
    if s.menu=="region" then picker(x,39,width,h-42) return end
    if not selected then label(x,50,width,24,"No matches. Change your filters.",muted) return end
    local name=selected[1]
    local ch=book[chapter]
    local hero=h>450 and 87 or 53
    place(art,x,37,width,hero)
    local area=s.region~=regions[1] and s.region or selected[2]
    local info=area..(#selected>2 and "  +"..(#selected-2) or "")..
      ((QuestIndex1912[name] or {})[5] and "   /   Origins notes" or "   /   Standard reference")
    label(x+9,40,width-12,hero-25,table.concat(wrap(name,math.floor((width-14)/7)),"\n"),gold)
    label(x+9,hero+11,width-12,23,info,mint)
    local y=hero+42
    button(x,y,width,27,chapter.." / "..#book.."     "..ch[2].."    v",function()menu("chapter")end,s.menu=="chapter")
    y=y+32
    if s.menu then picker(x,y,width,h-y-2) return end
    local checks=((p.reader25 or {})[name] or {})[ch[1]] or {}
    local count,first=0,nil
    for i=1,#ch-2 do
      if checks["step"..i] then count=count+1 end
    end
    local slices=pages(ch,width,h-y-42)
    s.total=#slices s.page=math.min(s.total,s.page)
    for _,row in ipairs(slices[s.page]) do
      local i=row.index
      local done=checks["step"..i]
      if not first and not done then first=i end
      local xyz=row.text:match("(%d%d%d%d%d,%d%d%d%d%d,%d+)")
      label(x,y,width,row.height-3,"",ink,i==first and "#203736" or "#132630")
      button(x+5,y+5,35,25,done and "[x]" or tostring(i),function()toggle(i)end,i==first,"Toggle step "..i):setColor(done and mint or gold)
      label(x+48,y,width-51,row.height-3,row.text,done and muted or ink)
      if xyz and row.height>=50 then
        button(x+5,y+30,35,17,"Map",function()
          pcall(g_platform and g_platform.openUrl,"https://tibiamaps.io/map#"..xyz..":2")
        end,false,"Open "..xyz.." on TibiaMaps")
      end
      y=y+row.height
    end
    label(x,h-40,width,3,"",ink,"#32454c")
    if count>0 then label(x,h-40,math.ceil(width*count/(#ch-2)),3,"",mint,mint) end
    label(x,h-34,width-123,28,count.."/"..(#ch-2).." steps    "..s.page.."/"..s.total.." pg",mint)
    if first then
      button(x+width-120,h-34,120,28,"Check step "..first,function()
        toggle(first)
        for j,part in ipairs(slices) do
          for _,row in ipairs(part) do if row.index==first+1 then s.page=j return end end
        end
      end,true)
    elseif s.page<s.total then
      button(x+width-120,h-34,120,28,"Next page",function()turn(1)end,true)
    elseif chapter<#book then
      button(x+width-120,h-34,120,28,"Next section",function()choose(selected,chapter+1)end,true)
    end
  end
  local function vitals()
    local hp=hppercent and math.floor(hppercent()) or "?"
    local mp=manapercent and math.floor(manapercent()) or "?"
    stats:setText(role.."    HP "..hp.."%    MP "..mp.."%")
  end
  draw=function()
    if not live() then exit(true) return end
    local ok,err=pcall(function()render() vitals()end)
    if not ok then exit(false) window.foot:setText("Reader unavailable. "..tostring(err):sub(-56)) end
  end
  s={}
  function s.close() s.visible=false pane:hide() end
  function s.open(class,guide)
    s.close()
    p=assert(Collections18.library()).p role=class or "Main"
    search:setText("")
    s.start,s.mode,s.region,s.focus,s.locate=1,1,regions[1],false,true
    local last=guide and {guide,1} or p.lastReader25 or {"Blood Brothers",1}
    selected=nil
    for _,row in ipairs(QuestAreas25) do if row[1]==last[1] then choose(row,last[2]) end end
    pane:show() if pane.raise then pane:raise() end s.visible=true draw()
  end
  function s.turn(delta) if live() then turn(delta) end draw() end
  function s.refresh()
    if not live() then exit(true)
    elseif window:getWidth()~=s.width or window:getHeight()~=s.height then s.locate=true draw()
    else vitals() end
  end
  search.onTextChange=function()
    if s.visible then s.start=1 s.menu=nil draw() end
  end
  return s
end
