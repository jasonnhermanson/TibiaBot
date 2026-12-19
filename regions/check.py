from pathlib import Path
import json,zipfile,subprocess
root=Path('regions/dist')
src=(root/'Hunt_Index.html').read_text().split('<script>')[1].split('</script>')[0]
js=src.split('const $=')[0]+'function build('+src.split('function build(')[1].split("$('save').onclick")[0]+'''
console.log(JSON.stringify(Object.fromEntries(Object.values(db).map(a=>[a.file,build(a,[])]))))
'''
profiles=json.loads(subprocess.check_output(['node'],input=js.encode()))
assert len(profiles)==28
lua=['TargetBot={targetList={getChildren=function()return list end}}','dofile("client/cavebot_1.4/targetbot/creature.lua")','local C=TargetBot.Creature','local function check(name,p) local t=C.getConfigs({getName=function()return name end}) assert(t[1].priority==p and t[#t].name=="*",name) end']
with zipfile.ZipFile(root/'CaveBot_Regions.zip') as z:
 assert not z.testzip()
 for name,d in profiles.items():
  assert d==json.loads(z.read('cavebot_1.4/targetbot_configs/'+name+'.json'))
  lua.append('list={} C.resetConfigsCache()')
  for r in d['targeting']:
   assert r['strictRange'] and r['maxDistance']==5 and r['dontLoot'] and not r['chase']
   lua.append('list[#list+1]={value={priority=%s,name=%s}}'%(r['priority'],json.dumps(r['name'],ensure_ascii=False)))
  lua.append('check("unknown ot monster",1)')
  for r in d['targeting'][:-1]:
   for n in r['name'].split(','):
    lua.append('check(%s,%s)'%(json.dumps(n,ensure_ascii=False),r['priority']))
(root/'test.lua').write_text('\n'.join(lua))
subprocess.run(['texlua',str(root/'test.lua')],check=True)
print('PASS all profiles, JS / ZIP parity, Lua matches',len(lua))
