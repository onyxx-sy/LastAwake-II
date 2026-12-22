extends SceneTree
func _initialize():call_deferred("test")
func test():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.start_run({"version":3,"stage":4,"x":0,"z":-13.5})
 g.set_physics_process(false)
 g.set_process(false)
 for i in 3:await physics_frame
 g.test_units()
 g.save("qa3")
 g.start_run(g.readfile("qa3"))
 print("RESTORE ",g.player.position," ",g.progress3()," all=",g.cleared())
 for k in 3:
  var d={"version":3,"stage":10,"x":0,"z":-87,"story":{"call":1 if k==2 else 2,"copy":1,"named":1},"chair":k==1}
  g.start_run(d)
  g.cooldown=0
  g.interact("end")
  g.timer=8.5
  g.ending()
  g.silence()
  g.timer=23.0
  g.ending()
  print("END ",g.ending_id," state ",g.state)
 g.start_run({"version":3,"stage":4,"x":21,"z":-13.5})
 g.room_idx=3
 g.opt.mic=1
 for i in 22:
  g.heard_db=-20
  g.listener_tick(.03,0)
 print("SOUND THRESHOLD ",g.routes[0].alert)
 quit()
