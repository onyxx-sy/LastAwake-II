"""Bake the right leg from CMU subject 74, trial 04, onto Samir's trouser/shoe meshes.
Run from extras with python kick.py /path/to/74_04.bvh (numpy, scipy, bvh).
"""
from pathlib import Path
import sys, json
from bvh import Bvh
import numpy as np
from scipy.spatial.transform import Rotation as R
from scipy.ndimage import gaussian_filter1d
b=Bvh(Path(sys.argv[1]).read_text())
frames=np.asarray(b.frames,float)[101:224:2]
P,Q={},{}
for i,k in enumerate(b.get_joints_names()):
    q=R.from_euler('ZYX',frames[:,3+i*3:6+i*3],degrees=True)
    if i==0: Q[k],P[k]=q,frames[:,:3]
    else:
        p=b.joint_parent(k).name
        Q[k]=Q[p]*q
        P[k]=P[p]+Q[p].apply(b.joint_offset(k))
art=Path('../game/art')
g=json.loads((art/'samir.gltf').read_text())
src=(art/'samir.bin').read_bytes()
data=bytearray()
out=dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=[0,3])],meshes=[dict(primitives=[])],accessors=[],bufferViews=[],nodes=[],materials=[],textures=[],images=[])
def read(i):
    a=g['accessors'][i];v=g['bufferViews'][a['bufferView']]
    return np.frombuffer(src, {5126:'<f4',5123:'<u2',5125:'<u4'}[a['componentType']],count=a['count']*{'VEC3':3,'VEC2':2,'SCALAR':1}[a['type']],offset=v['byteOffset']).reshape(a['count'],-1)
def put(arr,kind='VEC3',t=5126):
    a=np.asarray(arr,dtype={5126:'<f4',5123:'<u2',5125:'<u4'}[t])
    view=dict(buffer=0,byteOffset=len(data),byteLength=a.nbytes)
    out['bufferViews'].append(view)
    data.extend(a.tobytes());data.extend(bytes(-len(data)%4))
    obj=dict(bufferView=len(out['bufferViews'])-1,componentType=t,type=kind,count=len(a))
    if kind in ['VEC3','SCALAR']: obj.update(min=np.atleast_1d(a.min(0)).tolist(),max=np.atleast_1d(a.max(0)).tolist())
    out['accessors'].append(obj)
    return len(out['accessors'])-1
rest=np.cumsum([g['nodes'][i]['translation'] for i in [0,9,10,11]],axis=0)[1:]
for i,p in enumerate(rest):
    node=dict(name=['Thigh','Shin','Boot'][i],translation=(p if not i else p-rest[i-1]).tolist())
    if i<2:node['children']=[i+1]
    out['nodes'].append(node)
out['nodes'].append(dict(mesh=0,skin=0,name='Bootstrike'))
ibm=np.tile(np.eye(4),(3,1,1));ibm[:,3,:3]=-rest
out['skins']=[dict(joints=[0,1,2],inverseBindMatrices=put(ibm,'MAT4'),skeleton=0)]
for j,part in enumerate(['suit','shoes']):
    m=g['meshes'][0]['primitives'][j+1]
    V,U,N=[read(m['attributes'][k]) for k in ['POSITION','TEXCOORD_0','NORMAL']]
    tris=read(m['indices']).reshape(-1,3)
    mid=V[tris].mean(1)
    ids,tri=np.unique(tris[(mid[:,0]<0)&(mid[:,1]<-.033)],return_inverse=True)
    v=V[ids]
    lower=np.clip((-.29-v[:,1])/.165,0.,1.)
    shoe=np.clip((-.66-v[:,1])/.065,0.,1.) if not j else np.ones(len(ids))
    joints=np.tile([0,1,2,0],(len(ids),1))
    w=np.stack([1-lower,lower-shoe,shoe,shoe*0],axis=1)
    attrib=dict(POSITION=put(v),NORMAL=put(N[ids]),TEXCOORD_0=put(U[ids],'VEC2'),JOINTS_0=put(joints,'VEC4',5123),WEIGHTS_0=put(w,'VEC4'))
    out['images'].append(dict(uri='samir'+part+'.jpg'))
    out['textures'].append(dict(source=j))
    out['materials'].append(dict(doubleSided=True,pbrMetallicRoughness=dict(baseColorTexture=dict(index=j),metallicFactor=0,roughnessFactor=.73)))
    out['meshes'][0]['primitives'].append(dict(attributes=attrib,indices=put(tri.flatten(),'SCALAR',5125),material=j))
anim=dict(name='Strike',samplers=[],channels=[])
out['animations']=[anim]
def channel(j,values,path='rotation'):
    anim['channels'].append(dict(sampler=len(anim['samplers']),target=dict(node=j,path=path)))
    anim['samplers'].append(dict(input=times,output=put(values,'VEC3' if path=='translation' else 'VEC4')))
times=put(np.arange(len(frames))/60.,'SCALAR')
# Retain the timing and foot roll. Trim the sideways wind-up for the doorframe.
p=[gaussian_filter1d((P['Right'+k]-P['Hips'])*.063,.84,axis=0) for k in ['UpLeg','Leg','Foot','ToeBase']]
def norm(a):return a/np.linalg.norm(a,axis=-1,keepdims=True)
def orient(y,z):
    x=norm(np.cross(y,z))
    return R.from_matrix(np.stack([x,norm(y),norm(np.cross(x,y))],axis=-1))
channel(0,p[0]+[.014,.08,0],'translation')
rot=[]
for i in range(3):
    dst=p[i+1]-p[i]
    if i<2:
        base=rest[i]-rest[i+1]
        target=norm(-dst)
        cross=np.cross(target,[-1.,0,0])
        q=orient(target,cross)*orient(base,[0,0,1]).inv()
    else:
        z=norm(dst)
        q=orient(np.cross(z,[-1.,0,0]),z)
    rot.append(q)
    quat=(rot[i-1].inv()*q if i else q).as_quat()
    for k in range(1,len(quat)):
        if quat[k]@quat[k-1]<0:quat[k]*=-1
    channel(i,quat)
out['buffers']=[dict(byteLength=len(data),uri='strike.bin')]
(art/'strike.bin').write_bytes(data)
(art/'strike.gltf').write_text(json.dumps(out,separators=(',',':')))
