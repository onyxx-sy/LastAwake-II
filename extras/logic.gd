extends SceneTree
var g
var fails=[]
func _initialize():call_deferred("test")
func check(v,n):
 if not v:
  fails.append(n)
  print("FAIL ",n)
func tap(id):
 g.cooldown=0
 g.interact(id)
func press(key):
 var ev=InputEventKey.new()
 ev.physical_keycode=key
 ev.pressed=true
 g._input(ev)
func tick():
 for i in 85:g.move_parts(1./60)
func test():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 for i in 4:await physics_frame
 for lang in [0,1]:
  g.opt.lang=lang
  g.start_run()
  for sec in [0.1,3.8,7.7,11.3,14.4,18.3,22.3,25.9]:
   g.timer=sec
   g.intro()
  g.wake()
  check(not g.owns_light(),"empty")
  tap("torch")
  check(g.owns_light() and g.flashlight,"light")
  g.player.position=Vector3(1,.03,-5)
  g.play(.033)
  check(g.state=="door" and not g.stranger.visible,"opening")
  for i in 62:
   g.timer=i/30.
   if g.state=="door":g.door_scene()
  check(g.state=="play" and g.stage==1 and g.doors.start.goal==0,"closed")
  tap("start")
  tick()
  tap("bell")
  check(g.story.has("bell") and not g.relay.visible,"outage")
  tap("plant")
  check(g.doors.plant.goal==0,"locked")
  tap("security")
  tick()
  tap("drawer1")
  tick()
  tap("badge")
  tap("fuse")
  tap("plant")
  tick()
  check(g.doors.plant.phase==1,"security badge")
  tap("switch")
  check(not g.story.has("power"),"missing fuse")
  tap("insert")
  tap("switch")
  check(g.story.has("power") and not "fuse" in g.bag,"power")
  tap("crowbar")
  tap("phone")
  g.resolve_choice("call",1)
  tap("ward")
  tick()
  tap("band")
  tap("recording")
  check(g.story.has("listened"),"recorder")
  press(KEY_TAB)
  check(g.state=="inventory","inventory")
  press(KEY_TAB)
  g.equip("crowbar")
  for n in 4:
   check(g.required_key("archive")!="","independent nails")
   var down=InputEventMouseButton.new()
   down.button_index=MOUSE_BUTTON_LEFT
   down.pressed=true
   Input.parse_input_event(down)
   Input.flush_buffered_events()
   tap("nail"+str(n))
   tick()
  var up=InputEventMouseButton.new()
  up.button_index=MOUSE_BUTTON_LEFT
  up.pressed=false
  Input.parse_input_event(up)
  Input.flush_buffered_events()
  check(g.required_key("archive")=="" and g.doors.archive.goal==0,"manual unlock")
  tap("archive")
  tick()
  tap("file")
  check(g.closeup,"page")
  press(KEY_E)
  check(not g.closeup,"lower page")
  tap("mortuary")
  tick()
  tap("cold14")
  tick()
  tap("tag")
  press(KEY_E)
  tap("key")
  check("key" in g.bag and g.story.has("tag"),"tray contents")
  g.save("slot3")
  var state=g.readfile("slot3")
  g.start_run(state)
  check("key" in g.bag and g.freed(1) and g.doors.mortuary.phase==1,"save round trip")
  tap("register")
  g.equip("band")
  tap("register")
  tap("register")
  check(g.state=="choice","copy")
  g.resolve_choice("copy",1)
  tap("register")
  g.resolve_choice("named",1)
  check(g.required_key("exit")=="" and "carbon" in g.bag,"register")
  tap("exit")
  tick()
  for end in [0,1,2]:
   g.story.named=2 if end==0 else 1
   g.story.call=1 if end==2 else 2
   g.state="play"
   g.player.position=Vector3(0,.01,-26.44)
   g.play(.033)
   check(g.state=="ending" and g.ending_id==end,"ending "+str(end))
   for s in [.1,2.,4.7,6.,9.,15.,20.,23.]:
    g.timer=s
    g.silence()
    g.ending()
   check(g.state=="done","finished "+str(end))
   g.start_run(g.readfile("before"))
   check(g.player.position.z> -25.,"checkpoint")
  print("STORY locale ",lang," endings 0,1,2")
 print("FAILURES ",fails)
 g.silence()
 for child in g.get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D:child.stop()
 await create_timer(.2).timeout
 g.free()
 await process_frame
 quit(int(not fails.is_empty()))
