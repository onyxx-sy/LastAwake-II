extends SceneTree
var g
var fails=[]
func _initialize():call_deferred("test")
func walk(a,b):
 g.player.position=a+Vector3.UP*.021
 await physics_frame
 for tick in 490:
  var dir=b-g.player.position
  dir.y=0
  if dir.length()<.10:break
  g.player.velocity=dir.normalized()*4.4-Vector3.UP*(.23 if g.player.is_on_floor() else 4.5)
  g.player.move_and_slide()
  await physics_frame
 if g.player.position.distance_to(b)>.16:
  print("STUCK ",a," -> ",b," at ",g.player.position)
  fails.append(b)
func test():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.start_run({"version":3,"stage":4,"story":{"torch":true},"x":0,"z":-26.5})
 g.set_physics_process(false)
 g.set_process(false)
 for i in 4:await physics_frame
 for j in [3,15]:
  var p=Vector3(0,0,g.cells[j].z)
  await walk(p,g.cells[j])
  await walk(g.cells[j],p)
 for i in 24:
  var target=g.items["unit"+str(i)][0]
  g.room_idx=i
  await walk(g.cells[i],g.unit_approach[i])
  g.cam.position=g.player.position+Vector3.UP*1.6
  g.cam.look_at(target)
  g.find_target()
  if g.focus!="unit"+str(i):
   print("NOT FOUND ",i," ",g.focus)
   fails.append(i)
  for adj in g.graph[i]:
   await walk(g.cells[i],g.crossings[Vector2i(i,adj)])
   await walk(g.crossings[Vector2i(i,adj)],g.cells[adj])
 g.story={"call":1,"ok12":true,"torch":true}
 g.player.position=g.cells[15]
 g.save("qa3")
 g.start_run(g.readfile("qa3"))
 print("RESTORE ",g.player.position," ",g.story)
 print("FAILED ",fails)
 await process_frame
 quit()

