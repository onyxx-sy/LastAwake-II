extends SceneTree
var g
func _initialize():call_deferred("test")
func test():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.replay_test=true
 g.opt.aa=1
 g.opt.shadow=2
 g.opt.vsync=0
 g.opt.limit=0
 g.opt.grain=0
 g.apply_settings()
 root.size=Vector2i(992,558)
 g.start_run({"version":3,"stage":3,"story":{"torch":true},"z":-12})
 g.veil.color.a=0
 for a in [[0,-11,.40,-.23],[1,-18,-.21,-.22],[.1,-13,1.3,-.08],[0,-26,.21,-.62],[0,-2,-.4,-.43]]:
  g.player.position=Vector3(a[0],.02,a[1])
  g.facing=a[2]
  g.pitch=a[3]
  g.stage=4 if a[1]<-23 else 3
  g.flashlight=false
  await g.snap("off"+str(a[1]))
  g.flashlight=true
  await g.snap("on"+str(a[1]))
  g.facing+=.127
  await g.snap("turn"+str(a[1]))
  if a[1]==-18:
   g.opt.shadow=3
   g.apply_settings()
   await g.snap("ultra")
   g.opt.shadow=2
   g.apply_settings()
 g.start_run({"version":3,"stage":4,"story":{"torch":true},"z":-26.5})
 g.veil.color.a=0
 for i in [3,5,12,17,18,22]:
  var p=g.cells[i]
  var dir=g.items["unit"+str(i)][0]-p
  dir.y=0
  g.player.position=p-dir.normalized()*1.41+Vector3.UP*.021
  g.facing=atan2(-dir.x,-dir.z)
  g.pitch=-.11
  g.scene_origin=Vector3(999,999,999)
  await g.snap(g.tag(i))
  if i==18:
   for j in 7:
    g.facing=TAU*j/7.
    g.player.position=p+Vector3.UP*.021
    g.pitch=-.201
    await g.snap("frig"+str(j))
 g.pause_menu()
 g.settings(5)
 g.opt.mic=1
 g.settings(5)
 g.meter_tick(.03)
 var s=AudioStreamPlayer.new()
 s.stream=load("res://speech/ar0.ogg")
 s.bus="LocalMeter"
 g.add_child(s)
 s.play()
 await g.snap("meter")
 g.stop_mic()
 g.opt.mic=0
 g.main_menu()
 await process_frame
 print("BEAM COMPLETE")
 quit()

