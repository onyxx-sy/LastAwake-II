import json,numpy as np
from pathlib import Path
art=Path('../game/art')
for actor in ('mother','samir','doctor','sleep'):
 mom=actor=='mother';doc=actor=='doctor'
 src=Path('raw')/('samir' if actor=='sleep' else actor)
 g=json.load(open(src.with_suffix('.gltf')));data=bytearray(src.with_suffix('.bin').read_bytes())
 def put(arr):
  arr=np.ascontiguousarray(arr,dtype='<f4')
  i=len(g['accessors']);g['bufferViews'].append(dict(buffer=0,byteOffset=len(data),byteLength=arr.nbytes));data.extend(arr.tobytes())
  g['accessors'].append(dict(bufferView=i,componentType=5126,count=len(arr),type='VEC%d'%arr.shape[1],min=arr.min(0).tolist(),max=arr.max(0).tolist()))
  return i
 mesh=g['meshes'][0];mesh['extras']={'targetNames':['Blink','Speak','Brow','Round','Smile']};mesh['weights']=[0]*5
 for p in mesh['primitives']:
  mat=g['materials'][p['material']]
  name=mat['name']
  a=g['accessors'][p['attributes']['POSITION']]
  offset=g['bufferViews'][a['bufferView']]['byteOffset']
  pos=np.frombuffer(data,'<f4',count=a['count']*3,offset=offset).reshape(-1,3).copy()
  x,y,z=pos.T
  blink,talk,brow,rounder,smile=np.zeros((5,3,len(x)),np.float32)
  eye=.677 if mom else .790 if doc else .810
  lip=.615 if mom else .719 if doc else .739
  if name=='skin':
   mat['pbrMetallicRoughness']['baseColorFactor']=[.64,.52,.45,1]
   center=409 if mom else 1171
   px=center+x*(3930 if mom else 3700)*(1.0-.08*np.clip((abs(x)-.038)/.037,0,1))
   py=np.interp(y,[lip-.045,lip,lip+.022,eye-.018,eye,eye+.017,eye+.073],[854,695,598,502,435,368,162])
   # Use the portrait on face only, with an eased transition back to rig UVs near the temples.
   mask=np.clip((z-.085)/.05,0,1)*np.clip((y-lip+.05)/.024,0,1)*np.clip((eye+.085-y)/.021,0,1)*np.clip((.074-abs(x))/.018,0,1)
   p['attributes']['TEXCOORD_1']=put(np.c_[px/1536,py/1024])
   p['attributes']['COLOR_0']=put(np.c_[mask,np.clip((y-eye+.1)*5,0,1),np.ones(len(x)),np.ones(len(x))])
   f=np.clip((.025-abs(abs(x)-.032))/.011,0,1)*np.clip((.017-abs(y-eye))/.010,0,1)*np.clip((z-.11)/.012,0,1)
   blink[1]=f*(eye-.001-y)*.997
   blink[2]=f*.002
   jaw=np.clip((lip+.001-y)/.003,0,1)*np.clip((y-lip+.081)/.038,0,1)*np.clip((z-.078)/.065,0,1)
   talk[1]=-.009*jaw
   talk[2]=-.002*jaw
   brow[1]=.0031*np.exp(-((y-eye-.018)/.015)**2-((abs(x)-.033)/.023)**2)*np.clip(z/.13,0,1)
   mouth=np.exp(-((y-lip)/.013)**2-((x)/.032)**4)*np.clip((z-.11)/.027,0,1)
   rounder[0]=-x*.26*mouth
   rounder[2]=.0036*mouth
   smile[1]=.005*np.exp(-((abs(x)-.024)/.013)**2)*mouth
   smile[0]=x*.12*mouth
  elif name=='eyebrow':
   if not doc:z-=.031
   brow[1]=.0033
  elif name=='lash':
   y+=.001 if mom else 0
   blink[1]=eye-y
  elif name=='eyes':
   z-=.00135
   p['attributes']['TEXCOORD_1']=put(np.c_[.5+(x-np.sign(x)*(.029 if mom else .031))/.013,.5+(y-eye+.001)/.013])
   blink[2]=-.036
   mat['pbrMetallicRoughness'].update(roughnessFactor=.24,baseColorFactor=[.67,.66,.59,1])
  elif name=='suit':
   mat['pbrMetallicRoughness']['baseColorFactor']=[.27,.46,.39,1] if mom else [.66,.59,.56,1]
  elif name=='hair':mat['pbrMetallicRoughness'].update(roughnessFactor=.58,baseColorFactor=[.37,.28,.234,1])
  if actor=='sleep':pos+=blink.T
  data[offset:offset+pos.nbytes]=pos.tobytes()
  p['targets']=[{'POSITION':put(a.T.copy())} for a in (blink,talk,brow,rounder,smile)]
 g['buffers'][0].update(byteLength=len(data),uri=actor+'.bin')
 (art/(actor+'.bin')).write_bytes(data);(art/(actor+'.gltf')).write_text(json.dumps(g))
