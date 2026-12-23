extends SceneTree
func _initialize():call_deferred("go")
func go():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 var seen={}
 var failures=[]
 g.replay_test=true
 g.start_run()
 for i in 200:
  g.dress_run(true)
  var before={}
  for k in g.pickup:
   if k in g.records:continue
   var pt=g.pickup[k].global_position
   before[k]=pt
   if not k in seen:seen[k]=[]
   if not pt in seen[k]:seen[k].append(pt)
  if g.compartment("badge")==g.compartment("fuse"):failures.append("sharing")
  g.story.locations=JSON.parse_string(JSON.stringify(g.story.locations))
  g.dress_run(false)
  for k in before:
   if not g.pickup[k].global_position.is_equal_approx(before[k]):failures.append(k)
 for k in seen:
  print(k," ",seen[k].size())
  if seen[k].size()<2:failures.append(k)
 g.story.erase("locations")
 g.dress_run(false)
 if g.compartment("key")!="cold14":failures.append("legacy")
 print("200 placements ",failures)
 g.silence()
 for p in g.get_children():
  if p is AudioStreamPlayer or p is AudioStreamPlayer3D:p.stop()
 for i in 12:
  OS.delay_msec(15)
  await process_frame
 g.free()
 for i in 6:await process_frame
 quit(0 if failures.is_empty() else 1)
