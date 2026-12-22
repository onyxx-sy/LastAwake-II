extends SceneTree
var g
func _initialize():call_deferred("go")
func capture(file):
 await process_frame
 root.get_texture().get_image().save_jpg(OS.get_environment("LAST_AWAKE_QA")+file+".jpg",.96)
 print(file)
func go():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.opt.aa=0
 g.opt.lang=0
 g.opt.vsync=0
 g.opt.scale=100
 g.apply_settings()
 root.size=Vector2i(832,468)
 g.replay_test=true
 g.start_run()
 g.set_process(false)
 g.set_physics_process(false)
 for s in [3.,8.5,12.7,21.]:
  g.timer=s
  g._process(.01)
  await capture("cast"+str(s))
 g.wake()
 g.veil.color.a=0
 g.hint_time=0.
 g.interact("torch")
 g.stage=1
 g.reveal=1.
 g.tool_timer=0
 g.story.power=true
 g.story.entered=true
 g.story.sealed=true
 g.story.bell=true
 g.bag=g.catalog.keys()
 g.equip("torch")
 g.tool_timer=0.
 g.silence()
 g.inventory()
 g._process(.06)
 await capture("inventory")
 g.back()
 var views=[
 ["stair",12.92,2,-18.52,13,3.54,-20.97],
 ["glass",12,2,-17,16,2.4,-17],
 ["city",-12.55,0,-15,-19,1.94,-14.5],
 ["city2",-14.46,4,-15,-22,4.69,-13.21],
 ["laundry",-7,-4,-27.1,-11,-3,-28.3],
 ["safe",-7.35,0,-22.79,-7.21,1.23,-24.39],
 ["lab",12.,8,-26.44,12.95,9.33,-29.47],
 ["sterile",16.,8,-31.2,13.,9.,-34.],
 ["quiet",-11.86,8,-17.25,-15.58,9.46,-18.16],
 ["exit",0.,0,-26.71,0.,1.4,-33.],
 ["kdoor",-1.56,8,-17.36,-3,9.12,-17.54]]
 for a in views:
  g.player.position=Vector3(a[1],a[2]+.025,a[3])
  var d=(Vector3(a[4],a[5],a[6])-g.player.position-Vector3.UP*1.6).normalized()
  g.facing=atan2(-d.x,-d.z)
  g.pitch=asin(d.y)
  g._process(.29)
  await capture(a[0])
 g.cooldown=0.
 g.interact("observe")
 for moment in [.58,.79,.862,.912,1.082,1.45,1.99]:
  g._process(moment-g.kick_age)
  await capture("strike"+str(moment))
 g.player.position=Vector3(0,.01,-31.35)
 g.facing=0.
 g.pitch=0.
 g.story.named=1
 g._process(.2)
 g.finish_start()
 for moment in [1.451,3.01]:
  g.timer=moment
  g._process(.01)
  await capture("bay"+str(moment))
 g.free()
 await process_frame
 quit()
