extends SceneTree
# Exhaustive pair scan of placed movable and static props, in world space.
# AABB candidates include open shelves, fixture mounts and intentional nesting.
var game
var bounds=[]
var meshes=0
var bad=[]
func _initialize():call_deferred("go")
func visit(node):
 if node==game.cam:return
 if node is MeshInstance3D and node.mesh and node.is_visible_in_tree():
  meshes+=1
  if not node.global_transform.is_finite():bad.append(str(node.get_path()))
 if node.has_meta("prop") and node.is_visible_in_tree() and node.global_position.z<14 and not game.exterior.is_ancestor_of(node):
  var box=AABB()
  for m in node.find_children("*","MeshInstance3D",true,false):
   if not m.mesh or not m.is_visible_in_tree():continue
   var local=m.global_transform*m.get_aabb()
   box=local if not box.has_volume() else box.merge(local)
  if box.has_volume():bounds.append([node.get_meta("prop"),box])
 for child in node.get_children():visit(child)
func go():
 game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.replay_test=true
 game.start_run()
 game.wake()
 game.set_process(false)
 game.set_physics_process(false)
 game.story.power=true
 for node in game.world_items:node.visible=true
 for j in 3:await physics_frame
 visit(game)
 var count=0
 for i in bounds.size():
  var a=bounds[i]
  for j in i:
   var b=bounds[j]
   var hit=a[1].intersection(b[1])
   if not hit.has_volume() or hit.get_volume()<.00004:continue
   var share=hit.get_volume()/minf(a[1].get_volume(),b[1].get_volume())
   if share<.1:continue
   print("PAIR ",a[0]," ",b[0]," ",hit.get_center().snapped(Vector3.ONE*.01)," ",snappedf(share,.01))
   count+=1
 var hi=preload("res://art/shift/flex.obj").get_faces().size()/3*game.tails.size()
 if hi<500001:bad.append("wire budget")
 print("Visible meshes ",meshes," props ",bounds.size()," candidate intersections ",count," detailed triangles ",hi," invalid ",bad)
 game.free()
 quit(int(not bad.is_empty()))
