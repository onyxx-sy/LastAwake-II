"""Pack the FBX geometry and native visemes extracted by rocketbox_extract.py.
Run in the Rocketbox checkout with Python, NumPy, Pillow and SciPy, passing
the output path (game/art/cast) as argument. Keep the upstream MIT notice.
"""
import numpy as np,sys,json
from scipy.spatial.transform import Rotation
from pathlib import Path
from PIL import Image
out=Path(sys.argv[1]);out.mkdir(exist_ok=True,parents=True)
def unit(v):
 return v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-10)
def rot(q):
 return Rotation.from_quat(np.roll(q,-1,axis=-1)).as_matrix()
def label(b):
 if b in ('Pelvis','Spine1','Head'):return dict(Pelvis='hip',Spine1='chest',Head='head')[b]
 if b[:2] in ('L ','R '):
  return b[0].lower()+'-'+{'UpperArm':'shoulder','Forearm':'elbow','Hand':'hand','Thigh':'upper-leg','Calf':'knee','Foot':'ankle'}.get(b[2:],b[2:])
 return b
def tessellate(tri,p,n,uv,W,S,steps):
 # Each imported triangle becomes steps² curved triangles. Vertex
 # projection to the three tangent planes keeps edges shared across UV seams.
 if steps==1:return tri,p,n,uv,W,S
 bary=[];sub=[];index={}
 for u in range(steps+1):
  for v in range(steps+1-u):
   index[u,v]=len(bary);bary.append([steps-u-v,u,v])
 for u in range(steps):
  for v in range(steps-u):
   sub.append([index[u,v],index[u+1,v],index[u,v+1]])
   if u+v+1<steps:sub.append([index[u+1,v],index[u+1,v+1],index[u,v+1]])
 bary=np.array(bary)/steps
 tex=(bary@uv[tri]).reshape(-1,2)
 xyz=(bary@p[tri]).reshape(-1,3)
 nn=unit((bary@n[tri]).reshape(-1,3))
 ids,first,rev=np.unique(np.c_[xyz,tex,nn].round(5),axis=0,return_index=True,return_inverse=True)
 f=first//len(bary);weights=bary[first%len(bary)];ix=tri[f]
 v=xyz[first]
 delta=((v[:,None,:]-p[ix])*n[ix]).sum(-1)
 v-=.56*((delta*weights)[:,:,None]*n[ix]).sum(1)
 T=rev.flatten()[(np.arange(len(tri))[:,None,None]*len(bary)+np.array(sub)).reshape(-1,3)]
 w=sum(weights[:,i,None].astype('f')*W[ix[:,i]].astype('f') for i in range(3))
 shapes=sum(weights[:,i,None,None]*S[ix[:,i]] for i in range(3))
 return T,v,nn[first],tex[first],w,shapes
def build(role,res=1):
 a=np.load('work/'+role+'.npz');name=role+('_close' if res>1 else '')
 bones=a['names'].tolist();parent=a['parents'];rest=a['rest'];bones_count=len(bones);pts=rest[:,:3].copy();Q=rot(rest[:,3:])
 # Scale to the authored doorway and bed while retaining the source proportions.
 scale={'mother':.994,'samir':.984,'remains':.962,'patient':.951}.get(role,1.)
 pts*=scale
 data=bytearray()
 mesh={'primitives':[],'weights':[0]*5,'extras':{'targetNames':['Blink','Speak','Brow','Round','Smile']}}
 g=dict(asset={'version':'2.0','generator':'Blender | Rocketbox conversion'},scene=0,scenes=[{'nodes':[0,bones_count]}],nodes=[],bufferViews=[],accessors=[],meshes=[mesh],images=[],textures=[],materials=[],skins=[],animations=[],buffers=[])
 def put(x,kind='VEC3',fmt='<f4'):
  b=np.ascontiguousarray(x,dtype=fmt)
  i=len(g['accessors'])
  d=dict(bufferView=i,componentType={'<f4':5126,'<u2':5123,'<u4':5125}[fmt],type=kind,count=len(b))
  if kind in ('VEC3','SCALAR'):d.update(min=np.atleast_1d(b.min(0)).tolist(),max=np.atleast_1d(b.max(0)).tolist())
  g['bufferViews'].append(dict(buffer=0,byteOffset=len(data),byteLength=b.nbytes))
  data.extend(b.tobytes());data.extend(bytes(-len(data)%4));g['accessors'].append(d)
  return i
 for i,b in enumerate(bones):
  node=dict(name=label(b),translation=(pts[i]-(pts[parent[i]] if i else 0)).tolist())
  kids=np.flatnonzero(parent==i)
  if len(kids):node['children']=kids.tolist()
  g['nodes'].append(node)
 g['nodes'].append(dict(name=name,skin=0,mesh=0))
 ib=np.repeat(np.eye(4)[None],len(bones),axis=0);ib[:,3,:3]=-pts
 g['skins'].append(dict(inverseBindMatrices=put(ib,'MAT4'),skeleton=0,joints=list(range(bones_count))))
 vp=a['V']*scale;allW=a['W'];shapes=a['shapes']*scale
 for j,material in enumerate(a['materials']):
  if role=='remains' and j==2:continue
  mat=dict(name=material,doubleSided=True,pbrMetallicRoughness=dict(metallicFactor=0,roughnessFactor=.735))
  if 'opacity' in material:mat.update(alphaMode='MASK',alphaCutoff=.41)
  if role!='remains':
   for chan in ['color','normal']:
    src=next(Path('Assets/Avatars').rglob(material+'_'+chan+'.tga'),None)
    if src is None:continue
    png='opacity' in material
    dst=out/(material+'_'+chan+('.png' if png else '.jpg'))
    if not dst.exists() or j!=1 or role=='patient':
     im=Image.open(src)
     if not png:im=im.convert('RGB')
     im.thumbnail((2048,2048),Image.Resampling.LANCZOS)
     im.save(dst,quality=95,subsampling=0)
    k=len(g['images']);g['images'].append({'uri':dst.name});g['textures'].append({'source':k})
    if chan=='color':mat['pbrMetallicRoughness']['baseColorTexture']={'index':k}
    else:mat['normalTexture']={'index':k,'scale':.56}
  tri=a['tri'][a['mat']==j]
  if role=='remains':
   # Remove the anatomical right hand and gather the end of the sleeve.
   tri=tri[(vp[a['loops'][tri]][:,:,0].mean(1)>-.534)]
  li=np.unique(tri)
  arr=np.c_[a['loops'][li],a['uv'][li].round(6),a['norm'][li].round(5)]
  _,first,ind=np.unique(arr,axis=0,return_index=True,return_inverse=True)
  rev=np.empty(len(a['loops']),int);rev[li]=ind.ravel()
  ids=li[first];ix=a['loops'][ids];T=rev[tri]
  P=vp[ix].copy()
  if role=='remains':
   cap=np.clip((-P[:,0]-.48)/.048,0.,1.)
   P[:]+=cap[:,None]*(np.array([-.522,1.103,.051])-P)
  T,P,N,U,W,S=tessellate(T,P,a['norm'][ids],a['uv'][ids],allW[ix],shapes[ix],res)
  # Follow photographed high frequency structure on the original normal
  # channel. Taper at imported face boundaries so adjacent seams cannot split.
  normal=next(Path('Assets/Avatars').rglob(material+'_normal.tga'),None)
  if res>1 and normal and role!='remains' and 'opacity' not in material:
   from scipy.ndimage import gaussian_filter
   nm=np.asarray(Image.open(normal).convert('RGB')).astype('f')[:,:,:2]/127.5-1.
   slope=np.gradient(nm[:,:,0],axis=1)-np.gradient(nm[:,:,1],axis=0)
   relief=gaussian_filter(slope,1.15)-gaussian_filter(slope,4.0)
   # Topology stays unchanged; use less relief on the eyelids and lips.
   uv=np.mod(U,1.)
   y=((1.-uv[:,1])*(len(relief)-1)).astype(int)
   x=(uv[:,0]*(relief.shape[1]-1)).astype(int)
   displacement=np.clip(relief[y,x]*2.7,-1.,1.)*(.00067 if j==1 else .0021)
   seam=np.unique(P.round(5),axis=0,return_counts=True,return_inverse=True)
   displacement[seam[2][seam[1].flatten()]>1]=0.
   P+=N*displacement[:,None]
  print(name,material,'triangles',len(tri),'to',len(T),'vertices',len(P),flush=True)
  joints=np.argsort(-W,axis=1)[:,:4];ws=np.take_along_axis(W,joints,axis=1);ws/=ws.sum(1,keepdims=True).clip(min=1e-10)
  attr=dict(POSITION=put(P),NORMAL=put(N),TEXCOORD_0=put(U,'VEC2'),JOINTS_0=put(joints,'VEC4','<u2'),WEIGHTS_0=put(ws,'VEC4'))
  if role=='patient' and j==0:
   x,y,z=P.T
   hit=np.clip((.145-np.hypot((x-.027)*1.24,(y-1.189)*.75)+.038*np.sin(y*103))*20,0.,1.)*np.clip((z-.024)*20.,0.,1.)
   attr['COLOR_0']=put(np.c_[1.-hit[:,None]*[.56,.979,.979],np.ones(len(hit))],'VEC4')
  zero=None
  targets=[]
  for k in range(5):
   if not np.any(S[:,k]):
    if zero==None:zero=put(S[:,k])
    targets.append({'POSITION':zero})
   else:targets.append({'POSITION':put(S[:,k])})
  mesh['primitives'].append(dict(attributes=attr,indices=put(T.ravel(),'SCALAR','<u4'),material=j,targets=targets))
  g['materials'].append(mat)
 for clip in ['Rest','Walk']:
  m=np.load('work/'+('f' if role=='mother' else 'm')+clip+'.npz')
  l=m['names'].tolist();F=m['frames'][:,[l.index(b) for b in bones]];n=len(F)
  # Convert native absolute bone orientations to rest-relative motion,
  # preserving the library's bind lengths and finger articulation.
  globalR=rot(F[:,:,3:].reshape(-1,4)).reshape(n,-1,3,3)@Q.transpose(0,2,1)
  local=globalR.copy()
  local[:,1:]=globalR[:,parent[1:]].swapaxes(2,3)@globalR[:,1:]
  root=F[:,0,:3]*scale
  root[:,2]-=np.linspace(root[0,2],root[-1,2],n)
  root[:,0]-=np.linspace(root[0,0],root[-1,0],n)
  # Anchor the sole on every frame. Motion is transported by the game.
  feet=np.where(vp[:,1]<.19)[0]
  for t in range(n):
   now=pts.copy();now[0]=root[t]
   for i in range(1,len(bones)):
    k=parent[i];now[i]=now[k]+globalR[t,k]@(pts[i]-pts[k])
   H=globalR[t,:,1,:]
   Y=(vp[feet]@H.T+(now[:,1]-(H*pts).sum(1)))*allW[feet]
   root[t,1]+=.002-Y.sum(1).min()
  anim=dict(name=clip,samplers=[],channels=[])
  time=put(np.linspace(0,2.8 if clip=='Rest' else 1.16,n),'SCALAR')
  def channel(k,path,values):
   anim['channels'].append(dict(sampler=len(anim['samplers']),target=dict(node=k,path=path)))
   anim['samplers'].append(dict(input=time,output=put(values,'VEC4' if path=='rotation' else 'VEC3')))
  channel(0,'translation',root)
  for k in range(len(bones)):
   q=Rotation.from_matrix(local[:,k]).as_quat()
   for i in range(1,n):
    if np.dot(q[i-1],q[i])<0:q[i]*=-1
   channel(k,'rotation',q)
  g['animations'].append(anim)
 g['buffers']=[dict(uri=name+'.bin',byteLength=len(data))]
 (out/(name+'.gltf')).write_text(json.dumps(g,separators=(',',':')))
 (out/(name+'.bin')).write_bytes(data)
for name in ['samir','mother','doctor','patient','remains']:build(name)
for name in ['samir','mother','doctor','patient','remains']:build(name,10)
