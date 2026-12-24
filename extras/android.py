"""Stage Android-only imports without changing desktop textures or build files.
Usage from repo root: python3 extras/android.py /path/to/empty-directory
"""
from pathlib import Path
import re, shutil, sys
root = Path(__file__).resolve().parents[1]
src = root / 'game'
dest = Path(sys.argv[1]).resolve()
if dest == src or src in dest.parents or (dest.exists() and any(dest.iterdir())):
    sys.exit('Choose a new, empty staging directory outside game/.')
shutil.copytree(src, dest, dirs_exist_ok=True, ignore=shutil.ignore_patterns(
    '.godot', 'export_credentials.cfg', '*.keystore', '*.p12', '*.apk', '*.idsig'))
for meta in (dest / 'art').rglob('*.import'):
    text = meta.read_text()
    if 'importer="texture"' not in text or 'mipmaps/generate=true' not in text:
        continue
    ceiling = 4096 if meta.name.startswith("burned_ground_01_") or meta.name=="city.jpg.import" else 4096 if meta.name.startswith("flex_") else 2048 if "head_color" in meta.name or meta.name=="childrens_hospital.jpg.import" else 1024
    if ceiling==1024:
        text=text.replace('compress/mode=2','compress/mode=1')
    def limit(match):
        current = int(match[1]) or ceiling
        return 'process/size_limit=' + str(min(ceiling, current))
    meta.write_text(re.sub(r'process/size_limit=(\d+)', limit, text))
print('Android project staged at', dest)

settings = dest / 'project.godot'
settings.write_text(settings.read_text().replace('import_etc2_astc=false','import_etc2_astc=true'))
