extends SceneTree
# Bake square, transparent item photographs. Only a single viewport is needed.
func _initialize():call_deferred("go")
func go():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.replay_test=true
 g.set_process(false)
 g.set_physics_process(false)
 g.ui.visible=false
 g.opt.lang=1
 g.apply_settings()
 root.size=Vector2i(192,192)
 root.transparent_bg=true
 root.msaa_3d=Viewport.MSAA_4X
 g.env.fog_enabled=false
 g.env.ambient_light_energy=.79
 var cam=g.cam
 cam.cull_mask=2048
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 cam.position=Vector3(0,0,2)
 cam.rotation=Vector3.ZERO
 cam.near=.04
 for row in [[Vector3(-.57,-.76,0),2.3],[Vector3(-.23,1.4,0),1.8]]:
  var key=DirectionalLight3D.new()
  g.add_child(key)
  key.rotation=row[0]
  key.light_cull_mask=2048
  key.layers=2048
  key.light_energy=row[1]
 for id in g.catalog:
  if id in g.records:continue
  var holder=Node3D.new()
  g.add_child(holder)
  var m=Node3D.new()
  holder.add_child(m)
  if id=="torch":
   g.torch_body(m)
  else:g.item_shape(m,id)
  holder.rotation=Vector3(.34,-.39,.31)
  if id in ["band","key","badge","recording","slide","handle"]:holder.rotation=Vector3(1.07,-.32,.19)
  if id in ["screwdriver","pliers"]:holder.rotation=Vector3(.1,-.28,-.73)
  if id=="crowbar":holder.rotation.z=.67
  if id=="uv":holder.rotation=Vector3(-.15,.42,-.49)
  if id=="fuse":holder.rotation=Vector3(.2,.07,.61)
  if id=="torch":holder.rotation=Vector3(-.13,-.45,.52)
  if id in g.records:
   holder.rotation=Vector3(-.21,-.37,.12)
   for child in m.get_children():
    if child is Label3D:child.shaded=false
  var bound=AABB()
  for mesh in holder.find_children("*","VisualInstance3D",true,false):
   mesh.layers=2048
   if mesh is MeshInstance3D:bound=bound.merge(mesh.global_transform*mesh.get_aabb())
  holder.position=-bound.get_center()
  cam.size=1.09*maxf(bound.size.x,bound.size.y)
  for n in 2:await process_frame
  root.get_texture().get_image().save_png("res://art/icons/"+id+".png")
  holder.free()
 g.free()
 await process_frame
 quit()
