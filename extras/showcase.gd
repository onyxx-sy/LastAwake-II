extends SceneTree
var g
func _initialize():call_deferred("go")
func snap(file):
 g._process(.03)
 for n in 2:await process_frame
 root.get_texture().get_image().save_jpg(OS.get_environment("LAST_AWAKE_QA")+file+".jpg",.96)
 print(file)
func go():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 root.size=Vector2i(928,522)
 g.opt.aa=0
 g.opt.scale=100
 g.opt.lang=0
 g.opt.vsync=0
 g.opt.shadow=2
 g.apply_settings()
 g.replay_test=true
 g.start_run()
 g.set_process(false)
 g.set_physics_process(false)
 await process_frame
 for s in [6.7,11.1,14.4,18.3,20.2,26.8,28.6]:
  g.timer=s
  await snap("intro"+str(s))
 g.wake()
 g.veil.color.a=0
 g.hint_time=0.
 g.interact("torch")
 g.stage=1
 g.reveal=1.
 g.tool_timer=0
 g.story.power=true
 g.story.entered=true
 g.story.bell=true
 g.bag=g.equipped.keys()
 g.equip("torch")
 g.tool_timer=0.
 g.silence()
 for a in [["elec",2.84,-4,-28.61,3,-2.4,-30.73],["beds2",-5,4,-15,-9,5,-18.5],["wash2",-7,-4,-27.1,-11,-3,-28.3],["admin2",-7.35,0,-22.79,-7.21,1.23,-24.39],["chairs",.01,0,3.8,0,.62,-2]]:
  g.player.position=Vector3(a[1],a[2]+.025,a[3])
  var d=(Vector3(a[4],a[5],a[6])-g.player.position-Vector3.UP*1.6).normalized()
  g.facing=atan2(-d.x,-d.z)
  g.pitch=asin(d.y)
  await snap(a[0])
 for gear in ["crowbar","uv","key","band","seal","cup","recording","slide"]:
  g.equip(gear)
  g.tool_timer=0.
  await snap("held"+gear)
 g.vision_id=0
 g.apparition.position=Vector3(.1,0,.35)
 g.apparition.get_child(0).visible=true
 g.apparition.visible=true
 g.apparition.rotation.y=.27
 g.hallucination=.9
 await snap("ghost")
 g.ending_id=1
 g.roll_credits()
 await snap("finalcard")
 g.silence()
 for p in g.get_children():
  if p is AudioStreamPlayer or p is AudioStreamPlayer3D:p.stop()
 for i in 12:
  OS.delay_msec(15)
  await process_frame
 g.free()
 await process_frame
 quit()
