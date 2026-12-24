extends SceneTree
var g
var fails=[]
func _initialize():call_deferred("test")
func walk(a,b):
 g.player.position=a+Vector3.UP*.021
 await physics_frame
 for tick in 249:
  var dir=b-g.player.position
  dir.y=0
  if dir.length()<.09:break
  g.player.velocity=dir.normalized()*4.1+Vector3.UP*(-.23 if g.player.is_on_floor() else maxf(-16.,g.player.velocity.y-9.81/60.))
  g.player.move_and_slide()
  await physics_frame
 if g.player.position.distance_to(b)>.16:
  print("STUCK ",a," -> ",b," at ",g.player.position)
  fails.append(b)
func test():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.start_run()
 g.wake()
 g.set_physics_process(false)
 g.set_process(false)
 g.replay_test=true
 for i in 4:await physics_frame
 for floor_id in [-1,0,1]:
  var y=floor_id*4.
  var pts=[Vector3(3,y,-15),Vector3(7,y,-15),Vector3(13,y+2,-15),Vector3(13,y+2,-19),Vector3(7,y+4,-19),Vector3(4,y+4,-19)]
  for rep in 2:
   for j in range(1,pts.size()):await walk(pts[j-1],pts[j])
   pts.reverse()
 g.stage=1
 g.doors.start.goal=0.
 g.doors.start.phase=0.
 g.portals[0].rotation.y=0.
 for id in g.doors:
  var d=g.doors[id]
  var a=d.leaf.to_global(Vector3(.73,.01,1.43))
  var b=d.leaf.to_global(Vector3(.73,.01,-1.89))
  g.player.position=a
  d.goal=1.
  d.turn=.94
  for i in 65:g.move_parts(1./60)
  await walk(a,b)
  await walk(b,a)
 for id in g.drawers:g.drawers[id].want=0.
 g.player.position=Vector3.ZERO
 for f in 128:g.move_parts(1./60)
 for i in 4:await physics_frame
 var ids=g.targets.keys()
 ids.sort_custom(func(a,b):return int(a in g.pickup)<int(b in g.pickup))
 for id in ids:
  if id in ["badge","fuse","key","tag"]:
   var which=g.compartment(id)
   g.drawers[which].want=1.
   for f in 128:g.move_parts(1./60)
   await physics_frame
  if id=="uv":
   g.story.cipher=true
   g.safe_front.rotation.y=-1.42
   # Opening is animated in play. Let physics receive the new static
   # transform before ray casting through the open door.
   for f in 3:await physics_frame
  if id=="release":g.story.named=1;g.story.exit_open=true
  if id=="lamp1":
   g.story.route="echo"
   for k in ["rocking","night_call","cutoff"]:g.story[k]=true
  if id=="seal":
   g.drawers.labdrawer.want=1.
   for f in 128:g.move_parts(1./60)
   await physics_frame
  if id.begins_with("hide"):g.stalk="chase"
  else:g.stalk=""
  if not g.usable(id):
   fails.append("disabled "+id)
   continue
  var target=g.targets[id]
  var pos=target[0].to_global(target[1])
  var ok=false
  for v in [Vector3.BACK,Vector3.RIGHT,Vector3.FORWARD,Vector3.LEFT]:
   for r in [.69,.99,1.28,1.75]:
    var base=pos+v*r
    var y=4.*floorf((pos.y+.24)/4.)
    base.y=y+.035
    if g.player.test_move(Transform3D(Basis.IDENTITY,base),Vector3.ZERO):continue
    for height in [1.6,.79]:
     g.cam.position=base+Vector3.UP*height
     g.cam.look_at(pos)
     g.find_target()
     if g.focus==id:
      ok=true
      break
    if ok:break
   if ok:break
  if not ok:
   print("NOT FOUND ",id," ",pos)
   fails.append(id)
 print("PATH TEST stairs, doorways, ",g.targets.size()," targets. Failures ",fails)
 g.silence()
 for child in g.get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D:child.stop()
 for n in 14:
  OS.delay_msec(12)
  await process_frame
 g.free()
 await process_frame
 quit(int(not fails.is_empty()))
