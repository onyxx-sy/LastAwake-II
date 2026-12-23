extends SceneTree
# Search accessible floor space with the player's capsule. Each destination
# must be aimable from a point connected to its floor's stair landing.
var g
var cells={}
var missed=[]
const GRID=.34
func _initialize():call_deferred("test")
func point(x,z,y):return Vector3(x*GRID,y+.035,z*GRID)
func search(y):
 var open=[Vector2i(19,-44)]
 var reached={}
 var seen={}
 var allowed=Rect2i(-54,-113,109,156)
 var query=PhysicsRayQueryParameters3D.new()
 query.collision_mask=1
 query.exclude=[g.player.get_rid()]
 var space=g.get_world_3d().direct_space_state
 while open.size():
  var k=open.pop_back()
  if k in seen:continue
  seen[k]=true
  if not allowed.has_point(k):continue
  var base=point(k.x,k.y,y)
  query.from=base+Vector3.UP*.15
  query.to=base-Vector3.UP*.14
  if space.intersect_ray(query).is_empty():continue
  if g.player.test_move(Transform3D(Basis.IDENTITY,base),Vector3.ZERO):continue
  reached[k]=base
  for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   if not seen.has(k+dir):open.append(k+dir)
 print("Connected cells ",y," ",reached.size())
 cells[y]=reached
func can_aim(id):
 var target=g.targets[id]
 var pos=target[0].to_global(target[1])
 var y=4*floori((pos.y+.24)/4.)
 var delta=Vector2i(roundi(pos.x/GRID),roundi(pos.z/GRID))
 for a in range(-7,8):
  for b in range(-7,8):
   var k=delta+Vector2i(a,b)
   if not cells[y].has(k):continue
   var base=cells[y][k]
   if base.distance_to(pos)>3.:continue
   for h in [1.6,.79]:
    var view=base+Vector3.UP*h
    if view.distance_to(pos)>target[4]:continue
    if absf(view.direction_to(pos).y)>.98:continue
    g.cam.position=view
    g.cam.look_at(pos)
    g.find_target()
    if g.focus==id:return true
 return false
func test():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.replay_test=true
 g.start_run()
 g.wake()
 g.set_process(false)
 g.set_physics_process(false)
 g.stage=1
 for d in g.doors.values():
  d.goal=1.
  d.turn=.94
 for id in g.drawers:g.drawers[id].want=1. if id in [g.compartment("badge"),g.compartment("fuse"),g.compartment("key"),"cold14"] else 0.
 for j in 128:g.move_parts(.02)
 if "--bake" in OS.get_cmdline_user_args():
  for door in g.doors.values():door.hit.collision_layer=0
 for i in 4:await physics_frame
 for y in [-4,0,4,8]:search(y)
 if "--bake" in OS.get_cmdline_user_args():
  var data={}
  for y in cells:
   var ids=[]
   for cell in cells[y]:
    if cell.x*GRID>7.72 and cell.y*GRID> -21. and cell.y*GRID< -13.:continue
    ids.append((cell.y+113)*109+cell.x+54)
   ids.sort()
   data[str(y)]=ids
  var out=FileAccess.open("res://waypoints.json",FileAccess.WRITE)
  out.store_string(JSON.stringify(data))
  out.close()
 for id in g.targets:
  if g.usable(id) and not can_aim(id):missed.append(id)
 g.story.cipher=true
 g.safe_front.rotation.y=-1.42
 g.story.named=1
 g.story.exit_open=true
 g.story.route="echo"
 for k in ["rocking","night_call","cutoff"]:g.story[k]=true
 g.drawers.labdrawer.want=1.
 for j in 128:g.move_parts(.02)
 for i in 3:await physics_frame
 for id in ["uv","seal","release","lamp1"]:
  if not g.usable(id) or not can_aim(id):missed.append(id)
 for object in g.ON_SUPPORT:
  for x in g.ON_SUPPORT[object]:
   g.pickup[object].position.x=x
   if not g.usable(object) or not can_aim(object):missed.append(object+" at "+str(x))
 for x in [-.28,.26]:
  g.pickup.seal.position.x=x
  if not can_aim("seal"):missed.append("signet "+str(x))
 for x in [-.12,.12,.36]:
  g.pickup.crowbar.position.x=x
  if not can_aim("crowbar"):missed.append("crowbar "+str(x))
 for slot in ["cold10","cold11","cold13","cold14","cold15","drawer0","drawer1","drawer2"]:
  var objects=["key"] if slot.begins_with("cold") else ["badge","fuse"]
  for object in objects:
   g.story.locations[object]=slot
  g.dress_run(false)
  g.drawers[slot].want=1.
  for j in 128:g.move_parts(.02)
  for object in objects:
   if not g.usable(object) or not can_aim(object):missed.append(object+" in "+slot)
 print("Unreachable from landings ",missed)
 for child in g.get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D:child.stop()
 for n in 14:
  OS.delay_msec(12)
  await process_frame
 g.free()
 await process_frame
 quit(int(not missed.is_empty()))
