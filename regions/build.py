"""Generate one profile per region and a standalone searchable HTML directory."""
from pathlib import Path
import json
import zipfile

root=Path(__file__).resolve().parent
catalog=json.loads((root/'catalog.json').read_text())
sample=json.loads((root.parent/'client/cavebot_1.4/targetbot_configs/All_5.json').read_text())
def profile(area):
    rows=[]
    for names,priority in [(area['focus'],6),(area['regular'],3),(['*'],1)]:
        chunk=[]
        for name in names:
            assert name and ',' not in name and (priority==1 or not set('*?') & set(name)),name
            if len(','.join(chunk+[name]).encode())>225:
                rows.append(dict(sample['targeting'][0],name=','.join(chunk),priority=priority))
                chunk=[]
            chunk.append(name)
        if chunk:
            rows.append(dict(sample['targeting'][0],name=','.join(chunk),priority=priority))
    assert len(rows)<64 and rows[-1]['name']=='*'
    return dict(sample,targeting=rows)

def build():
    out=root/'dist'
    out.mkdir(exist_ok=True)
    index=(root/'index.template').read_text().replace('/*CATALOG*/',json.dumps(catalog,ensure_ascii=False).replace('</','<\\/')).replace('/*SAMPLE*/',json.dumps(sample))
    (out/'Hunt_Index.html').write_text(index,encoding='utf-8')
    with zipfile.ZipFile(out/'CaveBot_Regions.zip','w',zipfile.ZIP_DEFLATED) as z:
        z.write(out/'Hunt_Index.html','Hunt_Index.html')
        z.write(root/'README.md','Regions_Readme.md')
        for area in catalog.values():
            z.writestr('cavebot_1.4/targetbot_configs/'+area['file']+'.json',json.dumps(profile(area),ensure_ascii=False,indent=2)+'\n')
    print(len(catalog),'regions,',sum(len(a['areas']) for a in catalog.values()),'places')
if __name__=='__main__':build()
