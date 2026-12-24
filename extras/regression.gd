extends SceneTree
# Input and save/load checks for v1.5.1. Use isolated test saves.
var g
var failures=[]
func _initialize():call_deferred("test")
func check(v,n):
 if not v:
  failures.append(n)
  print("FAIL ",n)
func touch(p,down):
 var ev=InputEventScreenTouch.new()
 ev.position=p
 ev.index=1
 ev.pressed=down
 g._input(ev)
func tap(id):
 g.cooldown=0
 g.interact(id)
func test():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 for i in 4:await physics_frame
 g.start_run()
 g.wake()
 g.player.position=Vector3(0,.035,-7.42)
 g.play(.033)
 tap("start")
 check(g.state=="play" and not g.stage and not g.story.has("entered"),"door before light")
 check(g.task()==g.t("اخرج من الغرفة","Leave the room"),"opening objective")
 tap("torch")
 g.stage=1
 g.story.seats=true
 g.story.entered=true
 g.story.sealed=true
 g.story.bell=true
 g.story.power=true
 g.player.position=Vector3(0,.04,-13.6)
 g.facing=0.
 g.bag=["torch","band","crowbar","pliers","fuse","badge"]
 g.equip("torch")
 g.update_belt()
 var p=g.belt[2][0].get_global_rect().get_center()
 touch(p,true)
 var ev=InputEventScreenDrag.new()
 ev.relative=Vector2(-137,0)
 ev.position=p+ev.relative
 ev.index=1
 g._input(ev)
 if not g.bag_press.is_empty():g.bag_press.time-=740
 touch(ev.position,false)
 check(g.belt_offset==2 and g.held_id()=="torch" and g.bag.size()==6,"swipe without equipping or dropping")
 touch(p,true)
 touch(p,false)
 check(g.held_id()=="pliers","tap after swipe")
 g.update_belt()
 p=g.belt[2][0].get_global_rect().get_center()
 touch(p,true)
 if not g.bag_press.is_empty():g.bag_press.time-=740
 touch(p,false)
 check("pliers" not in g.bag and "pliers" in g.drops,"drop")
 await process_frame
 g.start_run(g.readfile("auto"))
 check("pliers" not in g.bag and "pliers" in g.drops,"saved drop")
 tap("pliers")
 check("pliers" in g.bag and not g.drops.has("pliers"),"recover")
 g.story.sync=true
 g.player.position=Vector3(1.,4.03,-23.2)
 g.stalk_tick(.04)
 check(g.stalk=="chase","ambush")
 g.pursuer.position=g.player.position
 g.stalk_tick(.02)
 check(g.stalk=="caught","caught")
 g.stalk_tick(.95)
 check(g.stalk=="" and g.story.has("sync") and g.state=="play","checkpoint")
 g.stalk_tick(.04)
 tap("hide0")
 check(g.stalk=="inside","hide")
 for i in 220:g.stalk_tick(.08)
 check(g.stalk=="gone","whisper")
 tap("hide0")
 check(g.stalk=="" and g.story.has("escaped"),"leave wardrobe")
 g.start_run(g.readfile("auto"))
 g.stalk_tick(.04)
 check(g.stalk=="" and g.story.has("escaped"),"no repeat")
 print("Door, swipe, tap, drop, recovery, chase, checkpoint, wardrobe. Failures ",failures)
 g.silence()
 for child in g.get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D:child.stop()
 for n in 14:
  OS.delay_msec(12)
  await process_frame
 g.free()
 await process_frame
 await process_frame
 quit(int(not failures.is_empty()))
