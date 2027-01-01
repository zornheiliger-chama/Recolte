#!/usr/bin/env python3
"""Build automatic-language and English Tauren previews, without dependencies."""
from pathlib import Path
import hashlib,re,zipfile
root=Path(__file__).resolve().parents[1]
addon=root/'RecolteTaurens'
version=re.search(r'R.name, R.version, R.author = addonName, "([^"]+)"',(addon/'Core.lua').read_text()).group(1)
out=root/'dist';out.mkdir(exist_ok=True)
files=sorted(p for p in addon.rglob('*') if p.is_file() and p.suffix in ('.lua','.toc','.tga'))
for line in (addon/'RecolteTaurens.toc').read_text().splitlines():
    if line.endswith('.lua'):assert (addon/line).is_file(),line
for name in ('Arrow','BannerTauren','Button','CompassTauren','Control','IconFrame','Totem','Window',
             'EffectBeam','EffectBloom','EffectCorona','EffectDiamond','EffectHalo','EffectMote',
             'EffectRune1','EffectRune2','EffectRune3','EffectSeal','EffectVortex','EffectWisp'):
    assert (addon/'Media'/(name+'.tga')).is_file(),name
blocked=''.join(map(chr,[108,117,101,117,114]))
checksums=[]
for edition in ('auto','en'):
    suffix='' if edition=='auto' else '_EN'
    package=out/f'Recolte_for_Taurens_{version}{suffix}_preview.zip'
    expected={}
    for p in files:
        name=p.relative_to(root).as_posix();data=p.read_bytes()
        assert blocked not in name.lower()
        if p.suffix!='.tga':assert blocked not in data.decode().lower()
        if edition=='en' and p.name=='Locale.lua':
            data=data.replace(b'local _,R=...\n',b'local _,R=...\nR.edition="en"\n',1)
        expected[name]=data
    with zipfile.ZipFile(package,'w',compression=zipfile.ZIP_DEFLATED) as z:
        for name,data in expected.items():
            info=zipfile.ZipInfo(name,date_time=(2027,1,1,0,0,0));info.compress_type=zipfile.ZIP_DEFLATED
            info.external_attr=0o644<<16;z.writestr(info,data)
    with zipfile.ZipFile(package) as z:
        assert z.testzip() is None
        assert set(z.namelist())==set(expected)
        z.extractall(out/f'validation_{edition}')
        for name,data in expected.items():assert z.read(name)==data
    sha=hashlib.sha256(package.read_bytes()).hexdigest()
    checksums.append(f'{sha}  {package.name}\n')
    print(f'{package.name}: {package.stat().st_size} bytes, {len(files)} files\nSHA256 {sha}')
(out/'SHA256SUMS.txt').write_text(''.join(checksums))
