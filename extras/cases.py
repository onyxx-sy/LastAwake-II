"""Generate two clothed, static medical cases from the bundled MakeHuman rigs.
Run after sculpt.py. The sleeve on the first is folded back at the elbow.
The second wears a torn, bloodied work coat. All edits use bind coordinates.
"""
import json
from pathlib import Path
import numpy as np
for src,out in [('sleep','case_a'),('doctor','case_b')]:
 root=Path(__file__).resolve().parents[1]/'game/art'
 g=json.loads((root/(src+'.gltf')).read_text())
 data=bytearray((root/(src+'.bin')).read_bytes())
 def read(idx):
  a=g['accessors'][idx]
  return np.frombuffer(data,{5126:'<f4',5123:'<u2',5125:'<u4'}[a['componentType']],count=a['count']*{'VEC3':3,'VEC4':4,'SCALAR':1}[a['type']],offset=g['bufferViews'][a['bufferView']]['byteOffset']).reshape(a['count'],-1)
 g['animations']=[a for a in g['animations'] if a['name']=='Rest']
 g['meshes'][0]['weights']=[1,0,0,0,0] if src=='doctor' else [0]*5
 for prim in g['meshes'][0]['primitives']:
  attr=prim['attributes']
  mat=g['materials'][prim['material']]
  pos=read(attr['POSITION'])
  x,y,z=pos.T
  if mat['name']=='skin' and src=='sleep':
   tri=read(prim['indices']).reshape(-1,3)
   tri[abs(x[tri].mean(1)-.445)<.125]=0
  if mat['name']!='suit':continue
  color=read(attr['COLOR_0'])
  joints=read(attr['JOINTS_0'])
  if src=='sleep':
   cut=np.clip((x-.318)/.11,0.,1.)
   tint=np.clip((x-.245+.034*np.sin(78*y)+.011*np.cos(81*z))*12.,0.,1.)
   pos[:]+=((np.array([.327,.329,.058])-pos)*cut[:,None])
   color[:,:3]*=[.77,.93,.89]
  else:
   length=np.hypot((x+.05)*1.48,(y-.279)*.74)
   wet=.017*np.sin(116*x+3*y)+.033*np.cos(40*y+35*x)
   tint=np.clip((.158+wet-length)*19,0.,1.)*np.clip((z-.045)*13.,0.,1.)
   z-=tint*.028
   color[:,:3]*=[.75,.65,.53]
  color[:,:3]=color[:,:3]*(1.-tint[:,None])+tint[:,None]*[.16,.004,.004]
  acc=g['accessors'][attr['POSITION']]
  acc.update(min=pos.min(0).tolist(),max=pos.max(0).tolist())
 g['buffers'][0]['uri']=out+'.bin'
 (root/(out+'.bin')).write_bytes(data)
 (root/(out+'.gltf')).write_text(json.dumps(g,separators=(',',':')))
