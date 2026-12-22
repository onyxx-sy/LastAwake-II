extends SceneTree
var g
var failures=[]
func _initialize():call_deferred("test")
func check(v,n):
 if not v:failures.append(n);print("FAIL ",n)
func press(key):
 var ev=InputEventKey.new()
 ev.physical_keycode=key
 ev.pressed=true
 g._input(ev)
func tap(id):
 g.cooldown=0
 g.interact(id)
func test():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.start_run({"version":3,"stage":0,"z":10.9})
 g.set_physics_process(false)
 g.set_process(false)
 for i in 4:await physics_frame
 check(not g.owns_light() and not g.flashlight,"empty hand")
 press(KEY_H)
 check(g.state=="help","initial help")
 press(KEY_ESCAPE)
 press(KEY_M)
 check(g.state=="play","no map")
 tap("torch")
 check(g.owns_light() and g.flashlight,"torch")
 g.stage=2
 tap("fuse")
 press(KEY_H)
 check(g.state=="help","help in puzzle")
 press(KEY_H)
 check(g.state=="fuse","close to puzzle")
 for k in [0,2,6,8,4]:g.flip(k)
 tap("cassette")
 tap("spare")
 tap("pass")
 tap("locker")
 check(g.story.has("tray") and g.story.has("played"),"side items")
 tap("tape")
 for j in [2,0,3,1]:g.segment(j)
 tap("pin")
 for k in "0317":g.digit(k)
 check(g.stage==4,"exit beds")
 for lang in [0,1]:
  g.opt.lang=lang
  for i in 24:
   g.room_idx=i
   g.player.position=g.cells[i]
   g.state="play"
   press(KEY_H)
   check(g.state=="help","help "+str(i))
   g.hint_step=1
   g.open_hint()
   g.leave_hint(true)
   check(g.state=="play" and g.guide_until>g.time,"guidance")
   g.clue_point()
   press(KEY_TAB)
   check(g.state=="inventory","inventory")
   press(KEY_TAB)
   check(g.state=="play","bag toggle")
   await process_frame
  print("GUIDES 24 lang ",lang)
 g.opt.lang=0
 g.player.position=g.cells[3]+Vector3.UP*.03
 g.room_idx=3
 for k in 6:
  g.player.velocity=Vector3.DOWN
  g.player.move_and_slide()
  await physics_frame
 g.save_age=22.3
 g.clue_tick(.1)
 var auto=g.readfile("auto")
 check(auto.get("stage",0)==4 and auto.get("x",0)>12,"periodic save")
 print("AUTOSAVE ",auto.get("x",0)," ",auto.get("z",0))
 g.opt.mic=1
 g.settings(5)
 g.meter_tick(.01)
 var bus=AudioServer.get_bus_index("LocalMeter")
 check(bus>0 and AudioServer.is_bus_mute(bus),"private audio bus")
 var signal_source=AudioStreamPlayer.new()
 signal_source.stream=load("res://speech/ar0.ogg")
 signal_source.bus="LocalMeter"
 g.add_child(signal_source)
 signal_source.play()
 var peak=-100.
 var max_meter=-100.
 var samples=0
 for k in 115:
  await create_timer(.02).timeout
  g.meter_tick(.022)
  peak=max(peak,g.heard_db)
  max_meter=max(max_meter,g.decibels)
  samples+=int(g.heard_db> -39)
 print("SOUND GRAPH dB ",peak," ",max_meter," frames ",samples)
 check(max_meter> -39,"live meter")
 g.stop_mic()
 g.opt.mic=0
 g.state="play"
 g.room_idx=3
 g.reset_new({})
 g.room_idx=3
 g.player.position=g.cells[3]
 g.opt.mic=1
 for k in 45:
  g.heard_db=-55
  g.listener_tick(.03,0)
 check(g.routes[0].alert<=0,"quiet")
 for k in 13:
  g.heard_db=-19
  g.listener_tick(.03,0)
 check(g.routes[0].alert>0 and g.routes[0].goal==3,"heard")
 g.room_idx=1
 g.player.position=g.cells[1]
 g.heard_db=-80
 for k in 600:g.listener_tick(.03,0)
 check(g.routes[0].alert<=0 and g.routes[0].goal==3,"disengage")
 print("FAILURES ",failures)
 g.free()
 await process_frame
 quit()

