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
 if not g.touch_mode:
  g.interact(id)
  return
 g.focus=id
 g.pad.sync()
 check(g.pad.buttons.has("use"),"no touch action at "+id)
 if not g.pad.buttons.has("use"):return
 contact(g.pad.buttons.use[0],true)
 if not id.begins_with("nail"):contact(Vector2.ZERO,false)
func contact(p,down):
 var ev=InputEventScreenTouch.new()
 ev.position=p
 ev.index=1
 ev.pressed=down
 g._input(ev)
func collect_page(id):
 tap(id)
 check(g.closeup,"page "+id)
 press(KEY_E)
func press(key):
 if g.touch_mode:
  g.pad.sync()
  if key==KEY_TAB and g.state=="inventory":g.back();return
  var id={KEY_TAB:"bag",KEY_E:"lower",KEY_H:"hint"}[key]
  contact(g.pad.buttons[id][0] if g.pad.buttons.has(id) else Vector2(640,360),true)
  contact(Vector2.ZERO,false)
  return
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
  g.player.position=Vector3(0,.01,-11.4)
  g.seal_entrance()
  tick()
  tap("start")
  check(g.story.has("sealed") and g.doors.start.goal==0. and g.doors.start.phase==0.,"sealed")
  tap("bell")
  check(g.story.has("bell") and not g.relay.visible,"outage")
  press(KEY_H)
  check(g.state=="hint" and g.current_lead()=="log","hint")
  press(KEY_H)
  check(g.state=="play","hint closes")
  collect_page("log")
  tap("plant")
  check(g.doors.plant.goal==0,"locked")
  tap("security")
  tick()
  tap("tv1")
  check(g.state=="play" and g.signal_for(1)==2 and g.story.has("footage"),"diegetic monitor")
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
  tap("handle")
  for i in 3:tap("echo1")
  check(g.story.has("vent"),"valve")
  tap("switch")
  check(g.story.has("power") and not "fuse" in g.bag,"power")
  tap("crowbar")
  tap("phone")
  g.resolve_choice("call",1)
  collect_page("letter")
  for i in 4:tap("wheel0")
  tap("wheel1")
  for i in 7:tap("wheel2")
  tap("safe")
  collect_page("index")
  tap("uv")
  check("uv" in g.bag,"safe")
  for k in ([] if g.touch_mode else [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]):
   var e=InputEventMouseButton.new()
   e.button_index=k
   e.pressed=true
   g._input(e)
   check(g.held_id()==("index" if k==MOUSE_BUTTON_WHEEL_UP else "uv"),"wheel direction")
  tap("ward")
  tick()
  tap("band")
  tap("recording")
  check(g.story.has("listened"),"recorder")
  press(KEY_TAB)
  check(g.state=="inventory","inventory")
  press(KEY_TAB)
  collect_page("rota")
  g.equip("uv")
  tap("chart")
  tap("pull2")
  check(not g.story.has("cord"),"no false match")
  tap("pull0")
  check(g.current_lead()=="second","correct first bed")
  tap("pull2")
  check(g.story.has("cord"),"transposed beds")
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
   if g.touch_mode:contact(Vector2.ZERO,false)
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
  tap("reel")
  tap("projector")
  tap("projector")
  check(g.story.has("mount") and not g.story.has("sync"),"film offset")
  for i in 7:tap("dial")
  tap("projector")
  check(g.story.has("sync"),"synchronise film")
  tap("observe")
  for i in 145:
   if g.kick_age>=0:g.strike_tick(1./60.)
  check(g.story.has("kicked") and g.doors.observe.goal==1. and g.kick_age<0,"kick")
  collect_page("witness")
  tap("echo7")
  tap("mortuary")
  tick()
  tap("slide")
  for i in [1,2,0]:tap("bath"+str(i))
  tap("xray")
  tap("labdrawer")
  tick()
  tap("seal")
  check(g.story.has("examined") and "seal" in g.bag,"plate and stamp")
  tap("cold14")
  tick()
  tap("tag")
  press(KEY_E)
  tap("key")
  check("key" in g.bag and g.story.has("tag"),"tray contents")
  g.silence()
  tap("echo0")
  var count=g.queue.size()
  tap("echo0")
  g.play_recording()
  check(count>0 and g.queue.size()==count,"one playback")
  g.save("slot3")
  g.save("slot3")
  var broken=FileAccess.open(g.save_path("slot3"),FileAccess.WRITE)
  broken.store_string("{")
  broken.close()
  var state=g.readfile("slot3")
  check(state.has("bag"),"backup recovery")
  g.save("slot3")
  g.start_run(state)
  check("key" in g.bag and g.freed(1) and g.doors.mortuary.phase==1,"save round trip")
  check(g.story.has("answer0") and g.story.has("sealed") and g.signal_for(1)==2,"persistent calls and CCTV")
  tap("register")
  g.equip("band")
  tap("register")
  g.equip("seal")
  tap("register")
  tap("register")
  check(g.state=="choice","copy")
  g.resolve_choice("copy",1)
  var point=g.readfile("auto")
  for end in [0,2,1]:
   g.start_run(point)
   g.story.call=1 if end==2 else 2
   g.player.position=Vector3(5.83,8.02,-34.)
   tap("register")
   check(g.state=="choice","last choice")
   g.resolve_choice("named",2 if end==0 else 1)
   if end==1:
    check(g.required_key("exit")=="" and "carbon" in g.bag,"register")
    tap("exit")
    tick()
    g.player.position=Vector3(0,.01,-26.44)
    g.play(.033)
    check(g.state=="play","manual crash bar")
    g.player.position=Vector3(0,.01,-31.44)
    tap("release")
   elif end==2:
    check(g.current_lead()=="print" and g.required_key("exit")!="","appeal")
    g.equip("carbon")
    tap("projector")
    check(g.current_lead()=="pair","print")
    g.start_run(g.readfile("auto"))
    for j in 3:tap("tv1")
    check(g.current_lead()=="amend","feeds")
    g.equip("carbon")
    tap("terminal")
    check(g.current_lead()=="callback","record")
    g.player.position=Vector3(2.42,.01,-23.48)
    tap("phone")
   check(g.state=="ending" and g.ending_id==end,"ending "+str(end))
   for s in [.1,2.,4.7,6.,9.,12.,15.,20.,23.,28.,31.]:
    if g.state=="done":break
    g.timer=s
    g.silence()
    g.ending()
   check(g.state=="done","finished "+str(end))
   g.start_run(g.readfile("before"))
   check(g.player.position.z> -25. or (end==0 and g.current_lead()=="named"),"checkpoint")
  var old=g.readfile("before")
  old.version=4
  for k in ["seconds","sync","answer5","log","witness","rota","index"]:old.story.erase(k)
  g.start_run(old)
  check(g.required_key("exit")=="" and g.story.named==1,"1.1 migration")
  g.silence()
  print("STORY locale ",lang," endings 0,1,2")
 print("FAILURES ",fails)
 g.silence()
 for child in g.get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D:child.stop()
 for n in 14:
  OS.delay_msec(12)
  await process_frame
 g.free()
 await process_frame
 quit(int(not fails.is_empty()))
