local F=FieldKit
local title="Route inspector"
function F.route(rows)
  local out={points={},errors={},distance=0,floors=0}
  local labels,refs={},{}
  local prev
  local function warn(i,msg) table.insert(out.errors,"#"..i.." "..msg) end
  for i,w in ipairs(rows)do
    local kind,value=w.action,tostring(w.value or ""):lower()
    if kind=="label" then
      if labels[value] then warn(i,"Duplicate "..value) end
      labels[value]=i
    elseif kind=="gotolabel" then refs[i]=value
    elseif kind=="goto" then
      local x,y,z,s=value:match("^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*(.-)%s*$")
      x,y,z=tonumber(x),tonumber(y),tonumber(z)
      if not x or x<1 or x>=65535 or y<1 or y>=65535 or z>15 or (s~="" and not s:match("^,%s*%d$")) then
        warn(i,"Invalid coordinate")
      else
        local p={x=x,y=y,z=z,index=i}
        if prev then
          local gap=math.max(math.abs(x-prev.x),math.abs(y-prev.y))
          if z~=prev.z then out.floors=out.floors+1
          else
            if gap>40 then warn(i,"Gap "..gap.." tiles") end
            out.distance=out.distance+gap
          end
        end
        table.insert(out.points,p) prev=p
      end
    end
  end
  for i,label in pairs(refs) do if not labels[label] then warn(i,"Missing "..label) end end
  return out
end
function F.map(p)
  local url="https://tibiamaps.io/map#"..p.x..","..p.y..","..p.z..":2"
  local ok,result=pcall(g_platform and g_platform.openUrl,url)
  if not ok or result==false then F.note("Map link unavailable") end
end
F.register(title,"Recorded order only. Click a waypoint to open TibiaMaps. No walking or route edits.",function(add)
  local data=F.route(CaveBot.actionList:getChildren())
  add(#data.points.." waypoints")
  add(data.distance.." tiles minimum")
  add(data.floors.." floor changes")
  for _,warning in ipairs(data.errors)do add(warning) end
  for _,point in ipairs(data.points) do
    local p=point
    add("#"..p.index.."  "..p.x..","..p.y..","..p.z,function()F.map(p)end)
  end
end)
