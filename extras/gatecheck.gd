extends SceneTree
# Render the same closed door, camera, light and HUD. Reference includes
# the whole hospital in the view mask. Compare the opaque gate's coverage.
func _initialize():call_deferred("go")
func go():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.opt.merge({"scale":100,"shadow":1,"aa":0,"dust":0,"grain":0,"smart":0,"vsync":0,"limit":5,"lang":1},true)
 g.apply_settings()
 root.size=Vector2i(640,360)
 g.replay_test=true
 g.start_run()
 g.wake()
 g.veil.color.a=0
 g.hint_time=0.
 g.interact("torch")
 g.stage=1
 g.reveal=1.
 g.tool_timer=0
 g.mark_until=0.
 g.silence()
 g.set_process(false)
 g.set_physics_process(false)
 g.doors.start.goal=0.
 g.doors.start.phase=0.
 g.doors.start.leaf.rotation.y=0.
 for v in [Vector3(0,.01,8.),Vector3(1,.01,-5.7),Vector3(-3,.01,-4.9)]:
  g.player.position=v
  var direction=(Vector3(0,1.3,-9)-v-Vector3.UP*1.6).normalized()
  g.facing=atan2(-direction.x,-direction.z)
  g.pitch=asin(direction.y)
  g._process(.03)
  var mask=g.cam.cull_mask
  var prev
  for candidate in [mask|128|512,mask]:
   g.cam.cull_mask=candidate
   for i in 3:await process_frame
   var frame=root.get_texture().get_image()
   print("DOOR ",v," layers ",candidate," draws ",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
   if prev:
    var metrics=prev.compute_image_metrics(frame,false)
    print("DIFF ",metrics)
   prev=frame
 quit()
