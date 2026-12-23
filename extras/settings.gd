extends SceneTree
var failures=[]
var g
func check(ok,label):
 if not ok:failures.append(label)
func _initialize():call_deferred("go")
func go():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.replay_test=true
 g.start_run()
 g.wake()
 g.interact("torch")
 g.stage=1
 g.reveal=1.
 g.story.power=true
 var original=g.opt.duplicate()
 var probe=g.audio("click",-8)
 for key in ["voice","fx","music","amb"]:
  for name in ["voice","fx","music","amb"]:g.opt[name]=70
  g.opt[key]=0
  g.state="ending"
  g.apply_settings()
  g.ambience_tick(.05)
  check(g.score.stream_paused==(key=="music") and (g.score.volume_db<=-79)==(key=="music"),key+" score")
  check((g.voice.volume_db<=-79)==(key=="voice"),key+" voices")
  check((probe.volume_db<=-79)==(key=="fx"),key+" fx")
  check((g.rainfall.volume_db<=-79)==(key=="amb"),key+" ambience")
 g.opt=original.duplicate()
 g.state="play"
 for level in 4:
  g.opt.shadow=level
  g.opt.aa=level
  g.apply_settings()
  check(root.msaa_3d==level,"MSAA")
  check(g.spot.shadow_enabled==(level>0) and root.positional_shadow_atlas_size==512*(1<<level),"shadows")
 for i in 6:
  g.opt.limit=i
  g.apply_settings()
  check(Engine.max_fps==[30,60,90,120,144,0][i],"fps limit")
 for i in 2:
  for key in ["fog","normal","grain","shake","meter","dust","sub","lang"]:
   g.opt[key]=i
  g.opt.fov=65+10*i
  g.opt.bright=80+20*i
  g.opt.scale=75+25*i
  g.apply_settings()
  g.hallucination=.85
  g._process(.01)
  check(g.env.fog_enabled==bool(i),"fog")
  check(is_equal_approx(g.env.adjustment_brightness,.8+.2*i),"brightness")
  check(is_equal_approx(g.auto_scale,float(g.opt.scale)),"render scale")
  check((g.cam.fov<g.opt.fov)==bool(i),"ghost field of view")
  check(g.performance.visible==bool(i),"meter")
  check(g.texmats.all(func(m):return m.normal_enabled==bool(i)),"surface relief")
  check(is_equal_approx(g.post.material.get_shader_parameter("grain"),.44*i),"grain")
  check(g.t("AR","EN")==["AR","EN"][i],"lang")
  check(g.dust.any(func(d):return d.visible)==bool(i),"dust")
 g.replay_test=false
 g.opt.smart=0
 g.opt.floor=70
 g.opt.target=2
 for j in 145:g.performance_tick(.043)
 check(g.auto_scale==100 and g.scheduler.pressure==3,"fixed scale under load")
 g.opt.smart=1
 for j in 360:g.performance_tick(.043)
 check(g.auto_scale==70,"resolution floor")
 for j in 660:g.performance_tick(.011)
 check(g.auto_scale>70 and g.scheduler.pressure==0,"recovery")
 g.replay_test=true
 var previous=OS.get_environment("LEGACY_SLOT")
 if previous!="":
  var file=JSON.parse_string(FileAccess.get_file_as_string(previous))
  check(file.version==7,"prior save fixture")
  g.start_run(file)
  check(g.owns_light() and "key" in g.bag and not "carbon" in g.bag and g.story.has("log"),"1.4 save")
  print("v1.4 saved game objective ",g.current_lead())
 print("SETTINGS + SCHEDULER ",failures)
 g.silence()
 for child in g.get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D:child.stop()
 for n in 14:
  OS.delay_msec(12)
  await process_frame
 g.free()
 await process_frame
 quit(int(not failures.is_empty()))
