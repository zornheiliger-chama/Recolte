#!/usr/bin/env python3
"""Build the private Tauren prototype, excluding concepts and dependencies."""
from pathlib import Path
import hashlib,re,zipfile
root=Path(__file__).resolve().parents[1]
addon=root/'RecolteTaurens'
version=re.search(r'R.name, R.version, R.author = addonName, "([^"]+)"',(addon/'Core.lua').read_text()).group(1)
out=root/'dist';out.mkdir(exist_ok=True)
package=out/f'Recolte_for_Taurens_{version}_preview.zip'
files=sorted(p for p in addon.rglob('*') if p.is_file() and p.suffix in ('.lua','.toc','.tga'))
for line in (addon/'RecolteTaurens.toc').read_text().splitlines():
    if line.endswith('.lua'):assert (addon/line).is_file(),line
for name in ('Arrow','BannerTauren','Button','CompassTauren','Control','IconFrame','Totem','Window'):
    assert (addon/'Media'/(name+'.tga')).is_file(),name
blocked=''.join(map(chr,[108,117,101,117,114]))
with zipfile.ZipFile(package,'w',compression=zipfile.ZIP_DEFLATED) as z:
    for p in files:
        name=p.relative_to(root).as_posix()
        assert blocked not in name.lower()
        if p.suffix!='.tga':assert blocked not in p.read_text().lower()
        z.write(p,name)
with zipfile.ZipFile(package) as z:
    assert z.testzip() is None
    assert len(z.namelist())==len(files)
    extracted=out/'validation';z.extractall(extracted)
    for p in files:assert z.read(p.relative_to(root).as_posix())==p.read_bytes()
sha=hashlib.sha256(package.read_bytes()).hexdigest()
(out/'SHA256SUMS.txt').write_text(f'{sha}  {package.name}\n')
print(f'{package.name}: {package.stat().st_size} bytes, {len(files)} files\nSHA256 {sha}')
