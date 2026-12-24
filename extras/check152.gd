extends SceneTree
# Rotate from a fixed position, including the CCTV frustum boundaries.
var g
var failures=[]
func _initialize():call_deferred("go")
func check(ok,label):
 if not ok:failures.append(label)
func lights():
 var snapshot=[]
 for l in g.local_lights:
  if l.has_meta("street"):continue
  snapshot.append([l.visible,l.light_energy,l.shadow_enabled])
 return snapshot
func go():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.replay_test=true
 g.start_run()
 g.wake()
 g.set_process(false)
 g.set_physics_process(false)
 g.silence()
 g.stage=1
 g.reveal=1.
 g.last_fright=900.
 g.story.power=true
 g.story.sealed=true
 g.story.entered=true
 g.story.bell=true
 g.doors.start.goal=0.
 g.doors.start.phase=0.
 g.portals[0].rotation.y=0.
 g.refresh_power()
 g.flashlight=false
 g.opt.mic=0
 for j in 3:await physics_frame
 for pos in [Vector3(-10,-3.98,-17),Vector3(-3,.02,-14),Vector3(7,.02,-15),Vector3(13,2.02,-17),Vector3(1,4.02,-19),Vector3(7,8.02,-18)]:
  g.player.position=pos
  g.scene_origin=Vector3.INF
  g._process(.03)
  var original=lights()
  for i in 36:
   g.facing=i*TAU/36.
   g._process(.02)
   check(lights()==original,["popping",pos,i])
 g.extra_interact("clock")
 g._process(.1)
 check(g.state=="clock" and not g.story.has("call"),"clock isolation")
 g.prev="play"
 g.resume()
 g.choose("call")
 g._process(.63)
 check(g.menu.find_children("*","Button",true,false).size()==2,"phone")
 check(g.sub_id==13 and g.voice.bus=="Receiver","dialogue")
 g.resolve_choice("call",1)
 g.bag.append("uv")
 g.equip("uv")
 g.cam.position=Vector3(-8.03,5.86,-22.3)
 g.cam.look_at(g.erased_chart.position)
 g.uv_beam.visible=true
 g.update_ink()
 check(g.erased_chart.visible,"UV active")
 g.toggle_torch()
 g._process(.01)
 check(not g.uv_beam.visible and not g.erased_chart.visible,"UV off")
 g.story.mount=true
 g.open_reel(false)
 g.reel_tick(.8)
 var center=g.cam.unproject_position(g.spool.global_position+Vector3(0,0,.021))
 var input=InputEventScreenTouch.new()
 input.index=3
 input.position=center+Vector2.UP*91.
 input.pressed=true
 g.reel_input(input)
 for i in range(1,23):
  var swipe=InputEventScreenDrag.new()
  swipe.index=3
  swipe.position=center+Vector2.UP.rotated(i*.15)*91.
  g.reel_input(swipe)
 input.pressed=false
 g.reel_input(input)
 check(g.story.has("sync") and g.state=="play","turn by touch")
 g.seize_gaze()
 g._physics_process(.05)
 check(g.gaze and g.player.velocity==Vector3.ZERO,"gaze")
 g.clear_visions()
 for kind in ["ward","theatre"]:
  g.capture_scene(kind)
  for t in [.3,1.3,2.3,3.54,7.]:
   g.timer=t
   g.caught_tick()
  check(g.recovery>0 and g.state=="play" and g.story.has("sync") and not g.blade.visible,kind)
 print("216 headings, clock, telephone, UV, touch reel, gaze and capture recovery. Failures ",failures)
 for child in g.get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D:child.stop()
 g.free()
 quit(int(not failures.is_empty()))
