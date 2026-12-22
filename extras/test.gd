extends SceneTree
var g
var failures=[]
func _initialize():call_deferred("test")
func check(v,n):
 if not v:failures.append(n);print("FAIL ",n)
func test():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.replay_test=true
 g.start_run()
 g.wake()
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
 g.state="play"
 g.stage=1
 g.story.power=true
 g.player.position=Vector3(1,4,-18)
 g.heard_db=-55
 for i in 45:g.encounters(.03)
 check(g.hold_alert<=0,"quiet")
 g.heard_db=-17
 for i in 10:g.encounters(.03)
 check(g.hold_alert>0,"heard")
 g.heard_db=-80
 for i in 200:g.encounters(.03)
 check(g.hold_alert<=0,"released")
 g.opt.mic=0
 g.opt.music=0
 g.opt.fx=0
 g.opt.amb=0
 g.opt.voice=0
 g.apply_settings()
 g._process(.03)
 for n in [g.score,g.rainfall,g.air,g.voice]:check(n.volume_db<=-75,"muted "+str(n.name))
 print("AUDIO failures ",failures)
 g.free()
 await process_frame
 quit(int(not failures.is_empty()))
