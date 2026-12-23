"""Check the component inventory and imported actor densities. Python 3."""
import hashlib
import json
import re
from pathlib import Path

GAME = Path(__file__).resolve().parents[1] / "game"
KIT = GAME / "art/modules"
src = (GAME / "main.gd").read_text()
manifest = json.loads((KIT / "manifest.json").read_text())
assert {p.stem for p in KIT.glob("*.obj")} == manifest.keys()
assert set(re.findall(r'piece\("([^"]+)"', src)) <= manifest.keys()
for name, record in manifest.items():
    data = (KIT / (name + ".obj")).read_bytes()
    assert hashlib.sha256(data).hexdigest() == record["sha256"], name
    assert record["triangles"] == sum(row.startswith(b"f ") for row in data.splitlines()), name
    assert record["url"].startswith("https://") and record["credit"], name
assert not re.search(r"\b(Box|Sphere|Capsule|Cylinder|Plane|Torus|Quad|Prism)Mesh\.new\(", src)
used = [name for name in manifest if '"' + name + '"' in src]
print(len(used), "component references,", len(manifest), "verified meshes,",
      len({entry["source"] for entry in manifest.values()}), "sources")

def surfaces(model):
    base = GAME / "art/cast"
    doc = json.loads((base / (model + ".gltf")).read_text())
    for buf in doc["buffers"]:
        assert (base / buf["uri"]).stat().st_size == buf["byteLength"]
    return [doc["accessors"][p["indices"]]["count"] // 3
            for mesh in doc["meshes"] for p in mesh["primitives"]]

for role in ["samir","mother","doctor","patient","remains"]:
    ordinary = surfaces(role)
    detailed = surfaces(role + "_close")
    assert [n * 100 for n in ordinary] == detailed
    print(role, sum(ordinary), "to", sum(detailed))
