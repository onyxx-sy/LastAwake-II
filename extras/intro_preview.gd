extends SceneTree
var g
func _initialize():call_deferred("test")
func test():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.opt.aa=0
 g.opt.scale=100
 g.opt.lang=0
 g.opt.vsync=0
 g.opt.limit=0
 g.apply_settings()
 root.size=Vector2i(832,468)
 g.replay_test=true
 g.start_run()
 for i in range(24*34):
  await process_frame
  if i%48==0:print("frame ",i," / ",g.timer," voice ",g.sub_id)
 quit()
