extends SceneTree
# Run with -- --touch-test. Uses the game's input callbacks with separate touch indices.
var g
var failures=[]
var output=OS.get_environment("LAST_AWAKE_QA")
func _initialize():call_deferred("start")
func check(v,n):
 if not v:
  failures.append(n)
  print("FAIL ",n)
func touch(i,p,down):
 var e=InputEventScreenTouch.new()
 e.index=i
 e.position=p
 e.pressed=down
 g._input(e)
func drag(i,p,d):
 var e=InputEventScreenDrag.new()
 e.index=i
 e.position=p
 e.relative=d
 g._input(e)
func hit(id,down=true):
 g.pad.sync()
 if not g.pad.buttons.has(id):
  check(false,"missing "+id)
  return
 var p=g.pad.buttons[id][0]
 touch(3,p,true)
 if down:touch(3,p,false)
func shot(label):
 if output=="":return
 await process_frame
 await process_frame
 root.get_texture().get_image().save_jpg(output+label+".jpg",.96)
func start():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.replay_test=true
 if not g.touch_mode:
  print("Pass -- --touch-test")
  quit(1)
  return
 for lang in [0,1]:
  if output!="":root.size=Vector2i(1056,486) if not lang else Vector2i(864,486)
  await process_frame
  g.opt.lang=lang
  for row in g.Casebook.LEADS.values():
   var hint=g.touch_hint(g.t(row[3],row[4]))
   check(not hint.contains(" E ") and not hint.contains(" E.") and not hint.contains("Tab"),"desktop instruction "+row[2])
   if lang:check(not hint.contains("التفاعل"),"locale "+row[2])
  g.start_run()
  hit("skip")
  check(g.state=="play","skip")
  g._process(.03)
  var yaw=g.facing
  touch(0,Vector2(154,518),true)
  touch(1,Vector2(801,322),true)
  drag(0,Vector2(154,417),Vector2(0,-101))
  drag(1,Vector2(840,311),Vector2(39,-11))
  check(g.pad.sprint and not g.pad.locked and g.pad.stick.y<-.9 and g.facing!=yaw,"move + look")
  var z=g.player.position.z
  for i in 12:
   await physics_frame
   g._physics_process(.016)
  check(absf(g.player.position.z-z)>.11,"walk")
  touch(1,Vector2.ZERO,false)
  touch(0,Vector2.ZERO,false)
  check(g.pad.stick==Vector2.ZERO,"release")
  check(not g.pad.buttons.has("run"),"no separate sprint button")
  touch(0,Vector2(154,518),true)
  drag(0,Vector2(154,346),Vector2(0,-172))
  touch(0,Vector2.ZERO,false)
  check(g.pad.sprint and g.pad.locked and g.pad.stick==Vector2.UP,"lock sprint")
  hit("duck")
  check(g.pad.crouch and not g.pad.sprint,"crouch")
  hit("duck")
  g.focus="torch"
  g.cooldown=0.
  hit("use")
  check(g.owns_light(),"take light")
  hit("light")
  check(not g.flashlight,"switch")
  hit("light")
  g.veil.color.a=0.
  g.stage=1
  g.story.entered=true
  g.story.seats=true
  g.story.sealed=true
  g.story.bell=true
  g.story.power=true
  g.reveal=1.
  g.player.position=Vector3(-11.2,.03,-16.46)
  g.facing=PI/2.
  g.pitch=-.036
  g.hint_time=0.
  g.bag=["torch","band","crowbar","key","seal"]
  g.tool_timer=0.
  g._process(.04)
  await shot("mobile"+str(lang))
  var tile=g.belt[3][0].get_global_rect().get_center()
  touch(1,tile,true)
  touch(1,tile,false)
  check(g.held_id()=="crowbar","belt offset")
  g.player.position=Vector3(-7.52,.025,-15.)
  var target=g.targets.lounge
  var direction=(target[0].to_global(target[1])-g.player.position-Vector3.UP*1.6).normalized()
  g.facing=atan2(-direction.x,-direction.z)
  g.pitch=asin(direction.y)
  g._process(.03)
  check(g.pad.buttons.use[2]==g.t("فتح الباب","Open door"),"contextual door")
  await shot("doorbutton"+str(lang))
  g.focus="log"
  g.cooldown=0.
  hit("use")
  check(g.closeup and not g.bag.has("log"),"read")
  if g.closeup:
   touch(0,Vector2(520,305),true)
   touch(1,Vector2(720,305),true)
   var start_scale=g.page_scale
   drag(1,Vector2(811,305),Vector2(91,0))
   check(g.page_scale>start_scale,"pinch")
   touch(0,Vector2.ZERO,false)
   touch(1,Vector2.ZERO,false)
   g._process(.03)
   await shot("touchpage"+str(lang))
   hit("lower")
  hit("bag")
  check(g.state=="inventory","bag")
  g.inspect_item("crowbar")
  g.cooldown=0.
  g.focus="nail0"
  hit("use",false)
  for n in 72:g.move_parts(.017)
  touch(3,Vector2.ZERO,false)
  check(g.story.has("nail0"),"hold to pry")
  hit("hint")
  check(g.state=="hint","hint")
  g._process(.03)
  await shot("touchhint"+str(lang))
  touch(1,Vector2(427,332),true)
  touch(1,Vector2(427,332),false)
  check(g.state=="play","dismiss")
  hit("pause")
  check(g.state=="pause","pause")
  g.settings(0)
  g._process(.03)
  await shot("touchsettings"+str(lang))
  g.back()
  g.resume()
  check(g.state=="play","resume")
  print("TOUCH locale ",lang," ",g.get_viewport().get_visible_rect().size)
 print("TOUCH FAILURES ",failures)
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
