extends SceneTree
# Standalone mechanical checks, without editor input or real save files.
var g
var failures=[]
func _initialize():call_deferred("test")
func check(v,id):
 if not v:failures.append(id)
func test():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.replay_test=true
 g.start_run()
 g.wake()
 g.set_process(false)
 g.set_physics_process(false)
 for i in 4:await physics_frame
 for rate in [20,60,144]:
  for id in g.drawers:
   var tray=g.drawers[id]
   for target in [0.,1.,0.]:
    tray.want=target
    for step in (rate*2):
     g.move_parts(1./rate)
     check(tray.f>=0 and tray.f<=1,id+" limits")
    check(absf(tray.n.position.z-tray.travel*target)<.002,id+" extension")
    check(absf(tray.hinge.rotation.x-tray.tilt*target)<.002,id+" face")
 check(not g.usable("badge") and not g.usable("key"),"contents hidden")
 var cabinet=g.drawers[g.compartment("badge")].n.global_position
 g.player.position=Vector3(cabinet.x,-3.98,cabinet.z+.38)
 g.drawers[g.compartment("badge")].want=1.
 for i in 60:g.move_parts(1./60)
 check(g.drawers[g.compartment("badge")].f<.4,"blocked by player")
 g.player.position.z=cabinet.z+1.53
 for i in 90:g.move_parts(1./60)
 check(g.usable("badge"),"step back")
 g.interact("torch")
 g.cooldown=0
 g.interact("crowbar")
 g.cooldown=0
 g.interact("nail0")
 for i in 15:g.move_parts(.02)
 check(g.nails[0].visible and g.pry_id=="","early release")
 for i in 3:
  g.read_page("file")
  await process_frame
  g.opt.lang=i%2
  g.apply_settings()
  g.closeup=false
  g.paper_view.visible=false
 print("MECHANICS 16 sliding trays • limits, obstruction, release, page changes ",failures)
 g.silence()
 for child in g.get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D:child.stop()
 for n in 14:
  OS.delay_msec(12)
  await process_frame
 g.free()
 await process_frame
 quit(int(not failures.is_empty()))
