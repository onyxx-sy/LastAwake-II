extends SceneTree
var g
func _initialize():call_deferred("go")
func snap(file):
 for i in 2:await process_frame
 root.get_texture().get_image().save_jpg(OS.get_environment("LAST_AWAKE_QA")+file+".jpg",.94)
 print("shot ",file)
func go():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.opt.aa=0
 g.opt.scale=100
 g.opt.lang=0
 g.opt.vsync=0
 g.opt.shadow=2
 g.apply_settings()
 root.size=Vector2i(992,558)
 g.replay_test=true
 await snap("menu11")
 g.start_run()
 g.wake()
 g.silence()
 g.veil.color.a=0
 g.interact("torch")
 g.stage=1
 g.reveal=1.
 g.tool_timer=0
 g.hint_time=0
 g.silence()
 g.story.entered=true
 for pose in [["lobby11",1.3,0,-12.1,.39,-.08],["deb",1,4,-21.82,0,-.16],["morgue11",1.0,8,-24.12,.32,-.06]]:
  g.player.position=Vector3(pose[1],pose[2]+.03,pose[3])
  g.facing=pose[4]
  g.pitch=pose[5]
  await snap(pose[0])
 g.cooldown=0
 g.interact("file")
 await snap("page11")
 g.closeup=false
 g.paper_view.visible=false
 g.story.warned=true
 g.double_actor.position=Vector3(1.,8,-25.87)
 g.facing=0.
 g.pitch=-.087
 await snap("face11")
 g.story.named=1
 g.story.copy=1
 g.story.call=1
 g.finish_start()
 g.timer=16.
 await snap("bed11")
 g.free()
 await process_frame
 quit()
