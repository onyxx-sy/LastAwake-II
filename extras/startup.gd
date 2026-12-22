extends SceneTree
# Load the actual entry point, then take the same load path as the menu.
func _initialize():call_deferred("test")
func test():
 var scene=load("res://boot.tscn").instantiate()
 root.add_child(scene)
 var frames=0
 var g
 var start=Time.get_ticks_msec()
 while Time.get_ticks_msec()-start<30000:
  OS.delay_msec(2)
  frames+=1
  await process_frame
  if scene.has_node("LastAwake") and not is_instance_valid(scene.cover):
   g=scene.get_node("LastAwake")
   break
 if not g or g.state!="menu":
  print("FAIL boot timeout ",frames," ",scene.get_child_count()," ",scene.cover.amount if is_instance_valid(scene.cover) else 0)
  quit(1)
  return
 print("BOOT menu ",frames)
 g.replay_test=true
 g.load_run({"version":5,"stage":1,"story":{"seconds":75.,"torch":true},"x":1.5,"y":0.02,"z":0.2,"bag":["torch"]})
 var shield=g.loader.active and g.state=="loading"
 for n in 180:
  await process_frame
  if not g.loader.active:break
 var ok=shield and g.state=="play" and g.owns_light() and g.story.seconds>=75 and not g.loader.active
 print("RESUME ",ok)
 g.silence()
 for child in g.get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D:child.stop()
 for n in 14:
  OS.delay_msec(12)
  await process_frame
 scene.free()
 await process_frame
 quit(int(not ok))
