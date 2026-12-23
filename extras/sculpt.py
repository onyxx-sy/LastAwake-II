"""Refine the MakeHuman meshes after faces.py. Weld shading across UV seams
and relax the abrupt shoulder, cuff and kneecap transitions without welding UVs."""
import json
from pathlib import Path
import numpy as np
from scipy.sparse import coo_matrix
for role in ['samir','sleep','mother','doctor']:
 path=Path('../game/art')/role
 g=json.loads(path.with_suffix('.gltf').read_text())
 data=bytearray(path.with_suffix('.bin').read_bytes())
 def read(idx):
  a=g['accessors'][idx]
  return np.frombuffer(data,{5126:'<f4',5123:'<u2',5125:'<u4'}[a['componentType']],count=a['count']*{'VEC3':3,'VEC4':4,'SCALAR':1}[a['type']],offset=g['bufferViews'][a['bufferView']]['byteOffset']).reshape(a['count'],-1)
 for primitive in g['meshes'][0]['primitives']:
  attr=primitive['attributes'];mat=g['materials'][primitive['material']]
  if mat['name'] not in ['skin','suit','shoes']:continue
  pos=read(attr['POSITION']);nor=read(attr['NORMAL'])
  uniq,ids=np.unique(pos.round(6),axis=0,return_inverse=True)
  ids=ids.flatten()
  tri=ids[read(primitive['indices']).reshape(-1,3)]
  if mat['name']=='suit':
   x,y,z=uniq.T
   edge=tri.flatten();to=tri[:,[1,2,0]].flatten()
   A=coo_matrix((np.ones(len(edge)),(edge,to)),shape=(len(x),len(x))).tocsr()
   A=A+A.T;A.data[:]=1.
   area=np.asarray(A.sum(1)).clip(min=1)
   level=.085+.34*np.exp(-((y-.513)/.092)**2)+.22*np.exp(-((y+.34)/.11)**2)
   for _ in range(3):uniq+=(A@uniq/area-uniq)*level[:,None]
   if role=='mother':
    y-=.041*np.exp(-((abs(x)-.167)/.09)**2-((y-.546)/.075)**2)
    x*=1.-.085*np.exp(-((y-.52)/.13)**2)
    mat['pbrMetallicRoughness']['baseColorFactor']=[.34,.49,.5,1]
   # Soften the transition from torso to upper arm, and shrink the cuffs.
   joints=read(attr['JOINTS_0']);ws=read(attr['WEIGHTS_0'])
   w=np.zeros((len(uniq),15))
   for j in range(4):np.add.at(w,(ids,joints[:,j]),ws[:,j])
   w/=w.sum(1,keepdims=True).clip(min=1e-8)
   for _ in range(3):w=.46*w+.54*(A@w/area)
   # Keep the collar independent from jaw/head turns. Blend the cuff toward
   # the forearm, so the wrist cannot drag the edge of the sleeve out.
   w[:,1]+=w[:,2];w[:,2]=0
   for bone in (8,14):
    w[:,bone-1]+=w[:,bone]
    w[:,bone]=0
   # Blend loose panels toward the same weights across coincident seams.
   from scipy.spatial import cKDTree
   dist,near=cKDTree(uniq).query(uniq,k=7)
   mix=np.exp(-(dist/.021)**2)
   w=.37*w+.63*(w[near]*mix[:,:,None]).sum(1)/mix.sum(1,keepdims=True)
   # Rest-space garment tint travels with the skin (no swimming or stretched
   # shirt print on the legs, even in seated and kneeling poses).
   top,bottom={'doctor':([.41,.46,.43],[.075,.082,.08]),'mother':([.155,.079,.063],[.054,.077,.081])}.get(role,([.144,.179,.195],[.042,.059,.071]))
   t=np.clip((y-.015)/.026,0.,1.)[:,None]
   color=t*top+(1-t)*bottom
   rgba=np.c_[color[ids],np.ones(len(ids))].astype('<f4')
   attr['COLOR_0']=len(g['accessors'])
   g['accessors'].append(dict(bufferView=len(g['bufferViews']),componentType=5126,count=len(ids),type='VEC4'))
   g['bufferViews'].append(dict(buffer=0,byteOffset=len(data),byteLength=rgba.nbytes,target=34962))
   data=bytearray(data+rgba.tobytes())
   # Rebind writable arrays after growing the buffer.
   pos=read(attr['POSITION']);nor=read(attr['NORMAL'])
   joints=read(attr['JOINTS_0']);ws=read(attr['WEIGHTS_0'])
   mat['pbrMetallicRoughness']['baseColorFactor']=[1,1,1,1]
   order=np.argsort(-w,axis=1)[:,:4]
   weights=np.take_along_axis(w,order,axis=1)
   joints[:]=order[ids]
   ws[:]=(weights/weights.sum(1,keepdims=True).clip(min=1e-8))[ids]
  elif mat['name']=='skin':
   x,y,z=uniq.T
   h=.677 if role=='mother' else .79 if role=='doctor' else .810
   # Tuck the clipped skin border beneath the collar, preserving the neck.
   neck=np.clip((h-.080-y)/.059,0.,1.)*np.clip((y-h+.32)/.055,0.,1.)*np.clip((.198-abs(x))/.047,0.,1.)
   x*=1.-.56*neck
   z[:]=.045+(z-.045)*(1.-.29*neck)
   y-=.053*neck
   x*=1.+.035*np.exp(-((y-h+.047)/.057)**2)*np.clip((z-.045)/.09,0,1)
  pos[:]=uniq[ids]
  nr=np.zeros_like(uniq)
  a,b,c=uniq[tri].transpose((1,0,2));fn=np.cross(b-a,c-a)
  for col in tri.T:np.add.at(nr,col,fn)
  nor[:]=(nr/np.linalg.norm(nr,axis=1,keepdims=True).clip(min=1.e-10))[ids]
  q=g['accessors'][attr['POSITION']]
  q['min']=pos.min(0).tolist();q['max']=pos.max(0).tolist()
 g['buffers'][0]['byteLength']=len(data)
 path.with_suffix('.bin').write_bytes(data)
 path.with_suffix('.gltf').write_text(json.dumps(g,separators=(',',':')))
