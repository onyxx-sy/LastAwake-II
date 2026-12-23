extends SceneTree
# Exercise the exact render meshes, not the source triangle counts alone.
func _initialize():call_deferred("go")
var g
var failures=[]
func require(ok,where):
 if not ok:failures.append(where)
func count(mesh):
 var n=0
 for i in mesh.get_surface_count():
  n+=mesh.surface_get_arrays(i)[Mesh.ARRAY_INDEX].size()/3
 return n
func report(label):
 var frame=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
 print(label,"  draws ",frame,"  texture MiB ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)/1048576,"  buffer MiB ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)/1048576,"  video MiB ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)/1048576,"  Godot static MiB ",OS.get_static_memory_usage()/1048576)
func go():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.replay_test=true
 g.start_run()
 g.silence()
 g.opt.merge({"scale":100,"shadow":1,"aa":0,"dust":0,"smart":0,"vsync":0,"limit":0,"draw":0,"detail":1},true)
 g.apply_settings()
 root.size=Vector2i(1280,720)
 g.modest_device=g.limited_gpu("NVIDIA GeForce GT 635M","Intel(R) Core(TM) i5-3317U CPU @ 1.70GHz",8589934592)
 require(g.modest_device,"GT 635M profile")
 g.cam.cull_mask=1
 g.timer=8.5
 g._process(.01)
 for i in 3:await process_frame
 require(g.near_library.is_empty() and g.loading_role=="","no large mesh on low memory")
 report("720p intro / 2 GB profile")
 g.opt.detail=2
 var visited={}
 for slot in g.cast_slots:
  if visited.has(slot.id):continue
  visited[slot.id]=true
  var node=slot.node
  var mat=node.material_override
  var center=node.global_position+node.global_basis*Vector3(0,1.12,0)
  g.shot(center+Vector3(0,.27,1.51),center,60)
  g.cam.cull_mask=node.layers
  node.set_blend_shape_value(0,.42)
  var parent=node
  while parent is Node3D:
   parent.visible=true
   parent=parent.get_parent()
  var t=Time.get_ticks_msec()
  while Time.get_ticks_msec()-t<8500:
   g.detail_tick(.14)
   if slot.near:break
   OS.delay_msec(10)
  require(slot.near,slot.id+" detail load")
  var n=count(slot.base)
  var hd=count(node.mesh)
  print(slot.id," ",n," to ",hd)
  require(n*100==hd,slot.id+" ratio")
  require(abs(node.get_blend_shape_value(0)-.42)<.001 and node.material_override==mat,slot.id+" pose")
  g.opt.detail=0
  g.detail_tick(.14)
  require(g.near_library.is_empty() and node.mesh==slot.base,slot.id+" eviction")
  g.opt.detail=2
 require(visited.size()==5,"five roles")
 g.opt.detail=1
 g.wake()
 g.veil.color.a=0
 g.stage=1
 g.story.entered=true
 for frame in [["lobby",1,0,-12],["ward",-7,4,-14],["theatre",-9,8,-25.1]]:
  g.player.position=Vector3(frame[1],frame[2]+.01,frame[3])
  g.facing=0.
  g._process(.05)
  for n in 3:await process_frame
  report(frame[0])
 print("DETAIL ",failures)
 g.silence()
 for p in g.get_children():
  if p is AudioStreamPlayer or p is AudioStreamPlayer3D:p.stop()
 g.queue_free()
 for j in 3:await process_frame
 quit(0 if failures.is_empty() else 1)
