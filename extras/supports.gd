extends SceneTree
# Confirm each of the randomized support positions is reachable from at least
# one standing/crouched viewpoint. Run against both packed platforms as well.
func _initialize():call_deferred("go")
func go():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.start_run()
 g.wake()
 g.set_process(false)
 g.set_physics_process(false)
 g.stage=1
 g.story.cipher=true
 g.safe_front.rotation.y=-1.42
 g.player.position=Vector3(0,0,-12)
 var fails=[]
 for tick in 3:await physics_frame
 for id in g.ON_SUPPORT:
  for x in g.ON_SUPPORT[id]:
   g.pickup[id].position.x=x
   var pos=g.pickup[id].global_position
   var hit=0
   for v in [Vector3.BACK,Vector3.RIGHT,Vector3.FORWARD,Vector3.LEFT]:
    for r in [.69,.99,1.28,1.75]:
     var base=pos+v*r
     base.y=4.*floorf((pos.y+.24)/4.)+.035
     if g.player.test_move(Transform3D(Basis.IDENTITY,base),Vector3.ZERO):continue
     for height in [1.6,.79]:
      g.cam.position=base+Vector3.UP*height
      g.cam.look_at(pos)
      g.find_target()
      if g.focus==id:hit+=1
   print(id," ",x," found ",hit)
   if not hit:fails.append([id,x])
 print("Support misses ",fails)
 g.silence()
 for p in g.get_children():
  if p is AudioStreamPlayer or p is AudioStreamPlayer3D:p.stop()
 for i in 12:
  OS.delay_msec(15)
  await process_frame
 g.free()
 await process_frame
 quit(int(not fails.is_empty()))
