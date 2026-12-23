extends RefCounted

# Quality-preserving frame scheduler. This object cannot set resolution, texture
# filtering, AA, fog or shadow quality. Those remain explicit player options.
const CELL=6.0
const STABLE_FRAMES=36
var samples=PackedFloat32Array()
var p90_ms=0.
var smoothed_ms=0.
var pressure=0
var cool_windows=0
var bucket={}
var batches=0
var instances=0
var cached_pos=Vector3.INF
var cached_view=Basis.IDENTITY
var cached_proj=Vector3.ZERO
var aperture_visible=false
var growth=0.
var last_center=Vector3.INF
var last_aspect=0.

func sample(dt,target):
 if dt<=0 or dt>.18:return
 var ms=dt*1000.
 smoothed_ms=ms if smoothed_ms==0. else lerpf(smoothed_ms,ms,1.-exp(-dt*5.5))
 samples.append(ms)
 if samples.size()<STABLE_FRAMES:return
 samples.sort()
 p90_ms=samples[floori(samples.size()*.9)]
 samples.clear()
 var ratio=(.64*smoothed_ms+.36*p90_ms)*target*.001
 if ratio>1.13:
  pressure=mini(3,pressure+(2 if ratio>1.62 else 1))
  cool_windows=0
 elif ratio<1.052:
  cool_windows+=1
  if cool_windows>=3:pressure=maxi(0,pressure-1);cool_windows=0
 else:cool_windows=0

func cell(p):
 return Vector2i(floori(p.x/CELL),floori(p.z/CELL))

# Cover a target's entire swept volume, including drawer extension, hinge arc
# and possible positions after randomisation. Rebuild after loading the run.
func index_targets(targets):
 bucket.clear()
 for id in targets:
  var target=targets[id]
  var position=target[0].to_global(target[1])
  var reach=Vector3.ONE*(target[4]+2.45)
  var lo=cell(position-reach)
  var hi=cell(position+reach)
  for x in range(lo.x,hi.x+1):
   for z in range(lo.y,hi.y+1):
    var point=Vector2i(x,z)
    if not bucket.has(point):bucket[point]=[]
    bucket[point].append(id)

func nearby(pos):
 return bucket.get(cell(pos),[])

func aperture_changed(cam):
 var dims=cam.get_viewport().get_visible_rect().size
 var proj=Vector3(cam.fov,dims.x,dims.y)
 if cam.position==cached_pos and cam.basis==cached_view and proj==cached_proj:return false
 cached_pos=cam.position
 cached_view=cam.basis
 cached_proj=proj
 return true

func panel_in_view(cam,center):
 # Margin is the physical screen's bounding sphere, plus quick-turn guard.
 var margin=.61+.014*(3-pressure)
 for plane in cam.get_frustum():
  if plane.distance_to(center)>margin:return false
 return true

# Deduplicate static, identical draw calls in small spatial clusters.
# Moving actors, puzzle objects, labels, collisions and curtains stay separate.
func instance_static(parent,candidates):
 var groups={}
 for source in candidates:
  var meshes=source.find_children("*","MeshInstance3D",true,false)
  if source is MeshInstance3D:meshes.append(source)
  for part in meshes:
   if not part.visible or not part.mesh or part.mesh.get_surface_count()!=1:continue
   if part.skin or part.get_blend_shape_count():continue
   var pos=part.global_position
   var region=Vector3i(floori((pos.x+3.)/6.),floori((pos.y+.25)/6.),floori((pos.z+3.)/6.))
   var group=[part.mesh,part.get_active_material(0),part.layers,part.cast_shadow,region]
   if not groups.has(group):groups[group]=[]
   groups[group].append(part)
 for key in groups:
  var members=groups[key]
  if members.size()<3:continue
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=key[0]
  mm.instance_count=members.size()
  var batch=MultiMeshInstance3D.new()
  parent.add_child(batch)
  batch.multimesh=mm
  batch.layers=key[2]
  batch.cast_shadow=key[3]
  batch.material_override=key[1]
  for i in members.size():
   mm.set_instance_transform(i,members[i].global_transform)
   members[i].visible=false
  instances+=members.size()
  batches+=1

func on_screen(camera,point,radius):
 for plane in camera.get_frustum():
  if plane.distance_to(point)>radius:return false
 return true
