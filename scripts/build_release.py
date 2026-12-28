#!/usr/bin/env python3
"""Build the two installable editions without bundling third-party dependencies."""
from pathlib import Path
import hashlib
import re
import shutil
import zipfile

ROOT = Path(__file__).resolve().parents[1]
VERSION = re.search(r'R.name, R.version, R.author = addonName, "([^"]+)"', (ROOT / 'Recolte/Core.lua').read_text()).group(1)
STEM = VERSION.replace('-beta', '_beta')
OUT = ROOT / 'dist'
OUT.mkdir(exist_ok=True)
outputs = []
for locale in ('fr', 'en'):
    edition = locale.upper()
    name = f'Recolte_v{STEM[:-5]}_{edition}_beta.zip'
    guide = f'Recolte_Documentation_v{STEM[:-5]}_{edition}_beta.md'
    source_guide = ROOT / 'docs' / guide
    package = OUT / name
    with zipfile.ZipFile(package, 'w', compression=zipfile.ZIP_DEFLATED) as z:
        for path in sorted((ROOT / 'Recolte').rglob('*')):
            if not path.is_file() or path.suffix not in ('.lua', '.toc', '.tga'):
                continue
            if path.suffix == '.tga':
                z.write(path, str(path.relative_to(ROOT)))
                continue
            data = path.read_text()
            if path.name == 'Edition.lua':
                data = f'local _, R = ...\nR.edition = "{locale}"\n'
            if path.suffix == '.toc' and locale == 'en':
                data = data.replace('## Title: Récolte | Alertes', '## Title: Récolte | Gathering Alerts')
                data = data.replace("## Notes: Alertes visuelles et sonores à l'approche des emplacements GatherMate2.",
                                    '## Notes: Visual and audio alerts near recorded GatherMate2 gathering locations.')
            z.writestr(str(path.relative_to(ROOT)), data)
        readme = (ROOT / ('README.en.md' if locale == 'en' else 'README.md')).read_text()
        for target in ('README.md', 'README.en.md'):
            readme = readme.replace(f']({target})', f'](https://github.com/zornheiliger-chama/Recolte/blob/main/{target})')
        other = 'EN' if edition == 'FR' else 'FR'
        other_guide = f'docs/Recolte_Documentation_v{STEM[:-5]}_{other}_beta.md'
        readme = readme.replace(f']({other_guide})', f'](https://github.com/zornheiliger-chama/Recolte/blob/main/{other_guide})')
        z.writestr('README.md', readme)
        z.write(source_guide, 'docs/' + guide)
        z.write(ROOT / 'assets/previews/Recolte_Effets_Visuels.png', 'assets/previews/Recolte_Effets_Visuels.png')
        for path in [ROOT / 'CHANGELOG.md', ROOT / 'VALIDATION.md', *sorted((ROOT / 'tests').glob('*.lua'))]:
            z.write(path, str(path.relative_to(ROOT)))
    target_guide = OUT / guide
    target_guide.write_bytes(source_guide.read_bytes())
    outputs.extend((package, target_guide))
for name in ('Recolte_Plaquette_FR.png', 'Recolte_Plaquette_Horde_FR.png', 'Recolte_Plaquette_EN.png', 'Recolte_Plaquette_Horde_EN.png'):
    source = ROOT / 'assets' / 'promo' / name
    target = OUT / name
    shutil.copyfile(source, target)
    outputs.append(target)
preview = OUT / 'Recolte_Effets_Visuels.png'
shutil.copyfile(ROOT / 'assets/previews/Recolte_Effets_Visuels.png', preview)
outputs.append(preview)
checksum = OUT / f'SHA256SUMS_v{STEM}.txt'
checksum.write_text(''.join(f'{hashlib.sha256(path.read_bytes()).hexdigest()}  {path.name}\n' for path in outputs))
for path in (*outputs, checksum):
    print(f'{path.name}: {path.stat().st_size} bytes')
