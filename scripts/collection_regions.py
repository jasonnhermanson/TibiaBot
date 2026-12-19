"""Generate the in-client region index from the project's local catalog."""
from pathlib import Path
import json

root = Path(__file__).resolve().parents[1]
data = json.loads((root / 'regions/catalog.json').read_text(encoding='utf-8'))
output = root / 'client/cavebot_1.4/collection/regions.lua'
with output.open('w', encoding='utf-8') as f:
    f.write('-- Adapted from TibiaGG and TibiaWiki, CC BY-SA 3.0. See COLLECTIONS.md.\n')
    f.write('CollectionRegions18={\n')
    for name, row in sorted(data.items()):
        names = sorted(set(row['focus'] + row['regular']))
        assert all(',' not in x and '\n' not in x for x in names)
        f.write('  [' + json.dumps(name) + ']=' + json.dumps(','.join(names),ensure_ascii=False) + ',\n')
    f.write('}\n')
