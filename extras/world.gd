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
 await snap("menu")
 g.credits()
 await snap("credits")
 g.start_run()
 g.wake()
 g.silence()
 g.veil.color.a=0
 g.hint_time=0
 await snap("spawn")
 g.interact("torch")
 g.stage=1
 g.reveal=1.
 g.tool_timer=0
 g.silence()
 g.story.entered=true
 var views=[
 ["hall",1,0,9,0,1.1,-9],["lobby",1,0,-12,-2,1,-20],
 ["stairs",4,0,-17,9,1.3,-17],["stairdown",8.,0,-19,13,-1.2,-19],
 ["stairup",8,-4,-15,13,-1,-15],["b",4,-4,-17,-5,-2.62,-18],
 ["cctv",-9.5,-4,-18.54,-9.6,-2.61,-20.4],["security",-6.6,-4,-17,-10,-2.84,-18],
 ["gen",0,-4,-22,-1,-3,-27],["power",2.84,-4,-28.61,3,-2.4,-30.73],
 ["lounge",-6.8,0,-14,-11,1,-15],["phone",2.21,0,-21,1,1.44,-24.94],
 ["first",4,4,-16,-2,5,-18],["beds",-5,4,-15,-9,5,-18.5],
 ["staff",-5,4,-21.5,-7.5,5,-22.3],["boards",1,4,-21.,1,5.25,-24],
 ["archive",2,4,-25,-2,5,-30],["top",5,8,-17,-1,9,-18],
 ["view",-3.9,8,-16,-8,9,-19.5],["morgue",1,8,-23,-2,9,-29],
 ["fridge",-3.6,8,-32,-3,9,-36],["registry",6,8,-33,6,9,-36],
 ["exit",0,0,-27,0,1.3,-33],["admission",-6.81,0,-21.5,-10,1.4,-23.3],
 ["sorting",-3.31,4,-27.1,-6.45,5.1,-26],["film",10,4,-26.44,10,5.59,-32],
 ["pull",-9.9,4,-15.52,-10,5.03,-17.35],["viewseat",-5.67,8,-15.98,-5.7,8.52,-17.5],
 ["fuse",-8.1,-4,-14.53,-8.1,-3.3,-16.13],["topdown",4,8,-15,9,9,-18],
 ["clock",-9,0,-12.1,-8.26,1.23,-10.51],["valve",4.66,-4,-28.78,4.6,-2.61,-30.41]]
 g.set_physics_process(false)
 for pose in views:
  if pose[0]=="fuse":
   g.drawers.drawer1.want=1.
   for i in 120:g.move_parts(.02)
  if pose[0]=="film":
   g.story.mount=true
   g.refresh_case()
  if pose[0]=="b":g.story.bell=true;g.refresh_power()
  if pose[0]=="lounge":g.story.power=true;g.refresh_power()
  g.player.position=Vector3(pose[1],pose[2]+.03,pose[3])
  var d=(Vector3(pose[4],pose[5],pose[6])-g.player.position-Vector3.UP*1.6).normalized()
  g.facing=atan2(-d.x,-d.z)
  g.pitch=asin(d.y)
  if pose[0]=="cctv":
   for i in 5:await process_frame
  await snap(pose[0])
 g.direction_hint()
 await snap("hint")
 g.resume()
 g.opt.lang=1
 g.apply_settings()
 g.direction_hint()
 await snap("hint_en")
 g.silence()
 g.free()
 await process_frame
 quit()
