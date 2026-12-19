local Feed={}
function Feed.parse(raw)
  if type(raw)~="string" or #raw>96 then return end
  local slot,seq,hp,mp,c,t=raw:match("^TB1|(%d+)|(%d+)|(%d+)|(%d+)|([01])|([01])$")
  if not slot or #seq>12 or #slot>2 or tonumber(slot)<1 or tonumber(hp)>100 or tonumber(mp)>100 then return end
  return {slot=tonumber(slot),seq=seq,hp=tonumber(hp),mp=tonumber(mp),walk=c=="1",aim=t=="1"}
end
function Feed.update(row,raw,now)
  local sample=Feed.parse(raw)
  if not sample or sample.slot~=row.slot then row.state="Invalid" return end
  if sample.seq~=row.seq then
    row.last=now
    if row.seq then row.confirmed=true end
    row.seq=sample.seq
    row.sample=sample
  end
  row.state=now-row.last>4 and "Stale" or (row.confirmed and "Live" or "Waiting")
end
return Feed
