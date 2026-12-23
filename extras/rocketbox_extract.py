"""Run in Blender 4.3 from a checkout of Microsoft-Rocketbox, outputs in work/."""
import bpy,numpy as np,glob,os
from mathutils import Matrix
from pathlib import Path
w=Path('work');w.mkdir(exist_ok=True)
C=Matrix(((1,0,0,0),(0,0,1,0),(0,-1,0,0),(0,0,0,1)))
def vec(a):return tuple(float(v) for v in a)
def open_fbx(s):
 bpy.ops.wm.read_factory_settings(use_empty=True)
 path=glob.glob('Assets/**/'+s+'.fbx',recursive=True)[0]
 bpy.ops.import_scene.fbx(filepath=os.path.abspath(path))
 rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
 bpy.context.scene.frame_set(1)
 return rig
for sex in ['m','f']:
 for label,name in [('Walk','_walk_neutral.max'),('Rest','_idle_breathe_01.max')]:
  a=open_fbx(sex+name)
  steps=round(a.animation_data.action.frame_range[1])
  frames=[]
  for i in range(1,steps+1):
   bpy.context.scene.frame_set(i)
   poses=[]
   for b in a.pose.bones:
    m=C@a.matrix_world@b.matrix
    poses.append(vec(m.translation)+vec(m.to_quaternion()))
   frames.append(poses)
  np.savez(w/(sex+label+'.npz'),frames=frames,names=[b.name[6:] for b in a.pose.bones])
for char,id in [('samir','Male_Adult_09'),('mother','Female_Adult_14'),('doctor','Medical_Male_03'),('remains','Medical_Male_04'),('patient','Male_Adult_11')]:
 a=open_fbx(id+'_facial')
 ob=next(o for o in bpy.context.scene.objects if o.type=='MESH')
 bones=list(a.data.bones)
 names=[b.name[6:] for b in bones]
 parents=[bones.index(b.parent) if b.parent else -1 for b in bones]
 rest=[]
 for b in bones:
  m=C@a.matrix_world@b.matrix_local
  rest.append(vec(m.translation)+vec(m.to_quaternion()))
 M=C@ob.matrix_world
 V=np.array([vec(M@v.co) for v in ob.data.vertices])
 W=np.zeros((len(V),len(bones)))
 for v in ob.data.vertices:
  for ref in v.groups:
   k=ob.vertex_groups[ref.group].name[6:]
   if k in names:W[v.index,names.index(k)]+=ref.weight
 ob.data.calc_loop_triangles()
 tri=np.array([list(f.loops) for f in ob.data.loop_triangles])
 mat=np.array([f.material_index for f in ob.data.loop_triangles])
 uv=np.array([(p.uv.x,1-p.uv.y) for p in ob.data.uv_layers.active.data])
 loops=np.array([l.vertex_index for l in ob.data.loops])
 norm=np.array([vec((M.to_3x3().inverted().transposed()@n.vector).normalized()) for n in ob.data.corner_normals])
 keys=ob.data.shape_keys.key_blocks
 def delta(name):
  if name not in keys:return np.zeros_like(V)
  return np.array([vec(M@k.co) for k in keys[name].data])-V
 shapes=np.stack([delta('AK_09_EyeBlinkLeft')+delta('AK_10_EyeBlinkRight'),delta('AA_VI_10_aa'),delta('AK_03_BrowInnerUp'),delta('AA_VI_13_O'),delta('HB_07_MouthSmile')],axis=1)
 print(char,V.shape,W.sum(1).min(),names[:4],mat.max(),np.abs(shapes).max(axis=(0,2)))
 np.savez(w/(char+'.npz'),V=V,W=W,tri=tri,mat=mat,uv=uv,loops=loops,norm=norm,shapes=shapes,parents=parents,names=names,rest=rest,materials=[s.name for s in ob.material_slots])
