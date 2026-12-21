"""Build fresh per-client bot folders, without cloning live storage."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import argparse
import re

root=Path(__file__).resolve().parents[1]
base=root/'client/cavebot_1.4'
version=re.search(r'^VERSION\s*=\s*"(\d+\.\d+\.\d+)"', (base/'main.lua').read_text(), re.M)[1]
bundle=f'{version}_TibiaBot_Clients.zip'

def profile_name(slot, role):
    return f'{version}_{role}_{slot:02}'

roles={'Paladin':1,'Knight':2,'Druid':3,'Sorcerer':4,'Monk':5,'Rookstayer':6}
order=['Paladin','Rookstayer','Knight','Druid','Sorcerer']

def build(out, classes, first=1, profiles=None):
    if not classes or not 1<=first<=100-len(classes):
        raise ValueError("Use slots 1 through 99")
    files={p.relative_to(base).as_posix():p.read_bytes() for p in base.rglob('*')
           if p.is_file() and p.suffix in ('.lua','.otui','.png') and 'storage' not in p.parts
           and 'targetbot_configs' not in p.parts and 'cavebot_configs' not in p.parts}
    for name in ['cavebot_configs/Sample.cfg','targetbot_configs/Sample.json',
                 'targetbot_configs/All_5.json','targetbot_configs/Adjacent.json',
                 'targetbot_configs/Rook_Starter.json','targetbot_configs/Rook_Wilds.json',
                 'targetbot_configs/Rook_All.json']:
        files[name]=(base/name).read_bytes()
    with ZipFile(out,'w',ZIP_DEFLATED) as z:
        z.write(root/'MULTICLIENT.md','MULTICLIENT.md')
        z.write(root/'ACTIONS.md','ACTIONS.md')
        z.write(root/'PALADIN.md','PALADIN.md')
        z.write(root/'KNIGHT.md','KNIGHT.md')
        z.write(root/'INVENTORY.md','INVENTORY.md')
        z.write(root/'SUPPLIES.md','SUPPLIES.md')
        z.write(root/'BACKPACKS.md','BACKPACKS.md')
        z.write(root/'DEPOT.md','DEPOT.md')
        z.write(root/'TRADE.md','TRADE.md')
        z.write(root/'EXCHANGE.md','EXCHANGE.md')
        z.write(root/'COLLECTIONS.md','COLLECTIONS.md')
        z.write(root/'JOURNAL.md','JOURNAL.md')
        z.write(root/'TASKS.md','TASKS.md')
        z.write(root/'ANALYTICS.md','ANALYTICS.md')
        z.write(root/'DASHBOARD.md','DASHBOARD.md')
        for doc in ('LIVE_TEST.md','Route_Map.html','FIELDKIT.md','RESUPPLY.md','Quest-Regions.csv','RARE_LOOT.md', 'Origins_Routes.md', f'GUIDES_{version}.md',
                    f'Quest_Atlas_{version}.html', f'Quest_Audit_{version}.csv',
                    f'Origins_Rewards_{version}.csv'):
            z.write(root/doc,doc)
        for slot,role in enumerate(classes,first):
            folder=profile_name(slot,role)
            items=files.copy()
            for name,raw in (profiles or {}).items():
                if role=='Rookstayer' and '/Rook_' not in name:continue
                if not name.startswith(('cavebot_configs/','targetbot_configs/')):continue
                if name.count('/')!=1 or not name.endswith(('.cfg','.json')):continue
                items.setdefault(name,raw)
            for name,data in items.items():
                if name in ('dashboard/journal.lua','dashboard/window.lua','dashboard/reader.lua'):
                    data=data.replace(b'cavebot_1.4',folder.encode())
                if name=='kit/preflight.lua':
                    data=data.replace(b'expected,slot="Paladin",1',f'expected,slot="{role}",{slot}'.encode())
                if name=='combat.lua':
                    data=data.replace(b'or {slot=1,guard=true',f'or {{slot={roles[role]},guard=true'.encode(),1)
                if name=='control.lua':
                    data=data.replace(b'tonumber(storage.monitorSlot) or 1,',f'tonumber(storage.monitorSlot) or {slot},'.encode(),1)
                    data=data.replace(b'UI.Label("Profile slot "..slot)',f'UI.Label("{folder}")'.encode())
                z.writestr(folder+'/'+name,data)

def split_profiles(out):
    """Create flat ZIPs for Windows Extract All into the default named folder."""
    with ZipFile(out) as archive:
        folders=sorted({name.split('/',1)[0] for name in archive.namelist() if '/' in name})
        for folder in folders:
            with ZipFile(Path(out).with_name(folder+'.zip'),'w',ZIP_DEFLATED) as single:
                for name in archive.namelist():
                    if name.startswith(folder+'/'):
                        single.writestr(name.split('/',1)[1],archive.read(name))

def dashboard_update(out):
    """Only replace shipped code and art in a copy of each 1.9.28 profile."""
    names={'cavebot.lua','fieldkit.lua','session.lua','classes/druid.lua','classes/sorcerer.lua','classes/actions.lua','classes/rookstayer.lua','trade.lua','supplies.lua','cavebot/editor.lua','organizer.lua','tools.lua','stash_fast.lua','targetbot/looting.lua','combat.lua','control.lua','dashboard/journal.lua','main.lua','collection/areas25.lua','dashboard/window.lua',
           'dashboard/window.otui','dashboard/journal.otui','dashboard/reader.lua',
           'dashboard/reader.otui','dashboard/skyline.png'}
    with ZipFile(out) as source, ZipFile(Path(out).with_name(
            f'{version}_Dashboard_Update.zip'),'w',ZIP_DEFLATED) as patch:
        for path in source.namelist():
            if '/kit/' in path or path.partition('/')[2] in names or '/dashboard/art/' in path or path in {
                    'LIVE_TEST.md','Route_Map.html','FIELDKIT.md','RESUPPLY.md','BACKPACKS.md','DASHBOARD.md',f'GUIDES_{version}.md','Quest-Regions.csv'}:
                patch.writestr(path,source.read(path))

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--first',type=int,default=1)
    parser.add_argument('--classes',nargs='+',choices=list(roles),default=order)
    parser.add_argument('--out',default=bundle)
    parser.add_argument('--individual',action='store_true')
    parser.add_argument('--dashboard-update',action='store_true')
    args=parser.parse_args()
    build(args.out,args.classes,args.first)
    if args.individual: split_profiles(args.out)
    if args.dashboard_update: dashboard_update(args.out)
