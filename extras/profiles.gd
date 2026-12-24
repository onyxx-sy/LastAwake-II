extends SceneTree
# Only run in an isolated XDG_DATA_HOME, never against a player's data.
var g
var misses=[]
func _initialize():call_deferred("run")
func check(v,n):
 if not v:misses.append(n)
func run():
 if "test-profiles" not in OS.get_environment("XDG_DATA_HOME"):
  quit(1)
  return
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 for i in 3:await physics_frame
 g.writefile("migrated",{})
 g.writefile("slot2",{"version":6,"stage":1,"story":{"torch":true},"bag":["torch"]})
 var count=g.runs().size()
 g.migrate_runs()
 g.migrate_runs()
 check(g.runs().size()==count+1,"migration")
 g.start_run()
 var id=g.active_id
 check(g.readfile("auto").get("intro",false),"new run")
 g.wake()
 g.story.demo=true
 g.save()
 g.save("turn")
 g.main_menu()
 g.slots(false)
 g.edit_run(id,false)
 for n in g.menu.get_children():
  if n is LineEdit:n.text="المشرحة"
  if n is Button and n.position.x==649:n.pressed.emit()
 check(g.run_name(id)=="المشرحة","rename")
 g.start_run()
 check(g.active_id!=id and g.readfile("turn").is_empty(),"isolated checkpoints")
 check(g.run_name(g.active_id)=="Save "+g.active_id.trim_prefix("run"),"title")
 g.wake()
 g.start_run(g.readfile(id+"_auto"))
 check(g.active_id==id and g.story.has("demo"),"continue")
 g.replay_test=true
 for key in g.Casebook.LEADS:
  g.guide.task=key
  if key=="recover":
   g.story.drops.torch=[0,.03,1.]
   g.place_drop("torch",Vector3(0,.03,1.))
   check(g.current_lead()=="recover","missing light")
  for y in [-4,0,4,8]:
   g.player.position=Vector3(1,y+.03,-17)
   g.cam.position=g.player.position+Vector3.UP*1.6
   var pt=g.guide.route(g)
   check(pt is Vector3 and pt.is_finite(),"route "+key)
   check(g.guide.destination in g.targets,key)
  if key=="recover":
   g.story.drops.erase("torch")
   g.restore_drops()
 for k in ["handle","band","seal","phone","print","amend"]:
  g.guide.task=k
  var dest=g.guide.route(g)
  var obj=g.targets[g.guide.destination]
  var goal=obj[0].to_global(obj[1])
  var up=goal.y>3.9
  g.player.position=Vector3(12.9,2.01 if up or goal.y>0 else -1.99,-15 if up else -19)
  check(absf(g.guide.route(g).z-(-19 if up else -15))<.2,"stair turn "+k)
 g.replay_test=false
 g.main_menu()
 g.slots(false)
 g.edit_run(id,true)
 for n in g.menu.get_children():
  if n is Button and n.position.x==649:n.pressed.emit()
 check(g.readfile(id+"_auto").is_empty() and g.readfile("turn").is_empty(),"delete")
 print("Profiles + all clue routes ",misses)
 g.silence()
 for child in g.get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D:
   child.stop()
   child.stream=null
 for i in 16:
  OS.delay_msec(12)
  await process_frame
 g.free()
 await process_frame
 quit(int(not misses.is_empty()))
