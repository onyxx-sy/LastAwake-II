extends SceneTree
# Run with a GL display, never --headless. Fixed simulation for matching poses.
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
 g.story.power=true
 g.story.bell=true
 g.story.entered=true
 g.saved_mark.visible=false
 g.mark_until=0.
 g.silence()
 g.set_process(false)
 g.set_physics_process(false)
 for shot in [["hall",0,0,9.,0.,1.24,-4.],["wing",-5.,4,-15.,-9.,5.,-18.5],["security",-9.5,-4,-18.54,-9.6,-2.61,-20.4],["power",2.84,-4,-28.61,3.,-2.4,-30.73]]:
  g.story.entered=true
  if shot[0]=="hall":g.story.erase("entered");g.doors.start.phase=0.;g.doors.start.goal=0.;g.doors.start.leaf.rotation.y=0.
  g.player.position=Vector3(shot[1],shot[2]+.025,shot[3])
  var d=(Vector3(shot[4],shot[5],shot[6])-g.player.position-Vector3.UP*1.6).normalized()
  g.facing=atan2(-d.x,-d.z)
  g.pitch=asin(d.y)
  for n in 3:
   g._process(.033)
   await process_frame
  var start=Time.get_ticks_usec()
  for i in 1800:g.find_target()
  var aim=Time.get_ticks_usec()-start
  print("BENCH ",shot[0]," draws ",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)," aim us ",aim)
  if OS.get_environment("LAST_AWAKE_QA")!="":root.get_texture().get_image().save_png(OS.get_environment("LAST_AWAKE_QA")+OS.get_environment("SAMPLE")+shot[0]+".png")
 quit()
