extends SceneTree
var g
func _initialize():call_deferred("go")
func snap(label):
 for k in 3:await process_frame
 root.get_texture().get_image().save_jpg(OS.get_environment("LAST_AWAKE_QA")+label+".jpg",.96)
 print(label)
func go():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.opt.merge({"scale":100,"shadow":1,"aa":0,"dust":0,"smart":0,"vsync":0,"limit":5,"draw":0,"detail":0,"lang":0},true)
 g.apply_settings()
 root.size=Vector2i(928,522)
 g.replay_test=true
 g.start_run()
 for t in [6.7,11.1,26.8]:
  g.timer=t
  g._process(.01)
  await snap("night"+str(t))
 g.wake()
 g.veil.color.a=0
 g.stage=1
 g.hint_time=0.
 g.story.entered=true
 g.story.power=true
 g.story.mount=true
 g.story.dial=7
 g.refresh_case()
 g.silence()
 g.interact("torch")
 g.tool_timer=0.
 g.reveal=1.
 for a in [["carbon", -10,8,-30.58,-9.3,9.17,-28.87],["film7",10,4,-30.6,10,5.97,-32.84],["film8",10,4,-30.6,10,5.97,-32.84],["safety",-7.35,0,-22.79,-7.21,1.23,-24.39]]:
  if a[0]=="film8":g.expose(8)
  g.player.position=Vector3(a[1],a[2]+.025,a[3])
  var d=(Vector3(a[4],a[5],a[6])-g.player.position-Vector3.UP*1.6).normalized()
  g.facing=atan2(-d.x,-d.z)
  g.pitch=asin(d.y)
  g._process(.04)
  await snap(a[0])
 g.settings(1)
 await snap("geometrysetting")
 g.silence()
 for p in g.get_children():
  if p is AudioStreamPlayer or p is AudioStreamPlayer3D:p.stop()
 g.queue_free()
 for j in 4:await process_frame
 quit()
