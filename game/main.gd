extends Node3D

# Last Awake / آخر من ينام

func V(x,y,z):return Vector3(x,y,z)
const WARM=Color("ffb879")
const COLD=Color("8ac4d3")
const RED=Color("ff553c")
const GOLD=Color("eacba1")
const DOORS=[-9,-23,-38,-53,-68,-90]
const HOME=51.0
const RES=[Vector2i(960,540),Vector2i(1024,576),Vector2i(1280,720),Vector2i(1280,800),Vector2i(1366,768),Vector2i(1440,900),Vector2i(1600,900),Vector2i(1680,1050),Vector2i(1920,1080),Vector2i(1920,1200),Vector2i(2560,1080),Vector2i(2560,1440),Vector2i(3440,1440),Vector2i(3840,2160)]
var opt={"lang":1,"res":2,"screen":0,"scale":100,"shadow":2,"aa":1,"fog":1,"grain":1,"bright":80,"fov":72,"sway":60,"sens":45,"invert":0,"fx":85,"voice":90,"amb":70,"sub":1,"limit":1,"vsync":1,"dust":1,"normal":1,"smart":0,"target":1,"draw":1,"floor":65,"mic":0,"threshold":39,"music":65,"detail":1,"haze":1,"shake":1,"meter":0}
var state="menu"
var prev="menu"
var settings_origin="menu"
var last_tab=0
var time=0.0
var sectors=[]
var local_lights=[]
var stage=0
var flashlight=true
var focus=""
var facing=0.0
var pitch=0.0
var gait=0.0
var stride=0.0
var stamina=4.0
var exhausted=false
var scare=0.0
var cooldown=0.0
var reveal=0.0
var timer=0.0
var events={}
var queue=[]
var sub_id=-1
var sub_len=0.0
var hint_time=0.0
var lag=Vector2.ZERO
var last_step=-1
var return_pos=Vector3.ZERO
var rng=RandomNumberGenerator.new()
var mats={}
var texmats=[]
var env=Environment.new()
var cam=Camera3D.new()
var player=CharacterBody3D.new()
var spot=SpotLight3D.new()
var fill=OmniLight3D.new()
var lights=[]
var portals=[]
var blocks=[]
var seats=[]
var bulbs=[]
var dust=[]
var signs=[]
var home_door
var son
var mom
var sleeper
var stranger
var dawn
var stage_lamp
var air
var voice
var lines=JSON.parse_string(FileAccess.get_file_as_string("res://lines.json"))
var font=preload("res://art/arabic.ttf")
var ui=CanvasLayer.new()
var hud=Control.new()
var guide=preload("res://guide.gd").new()
var menu=Control.new()
var hand=Node3D.new()
var veil=ColorRect.new()
var post=ColorRect.new()
var post_low=Shader.new()
var post_high
var prompt
var objective
var subtitles
var notice
var dot
var letter=[]
var walking=false
var crouch=0.
var crouch_want=false
var replay_test=false
var args=OS.get_cmdline_user_args()

var chair=false
var code=""
var film=[2,3,1,2]
var visitor
var second_hand
var gallery=[]
var curtains=[]
var packed_models={}
var lower_lights=[]
var curves=JSON.parse_string(FileAccess.get_file_as_string("res://curves.json"))
var ending_id=0
var staff=[]
var feeds=[]
var steel3
var brass3
var ivory3
var dark3
var cyan3
var exits={}
var exterior
var pane
var brushed
var maroon
var bone
var placard
var trays=[]
var story={}
var board=[]
var gear=0
var light_color=Color("ffefd1")
var flash_fx=0.0
var noise=0.
var monitors=[]
var cctv_elapsed=0.
var cctv_next=0
var danger=0.0
var status_bar
var performance
var save_age=0.
var saved_mark
var mark_until=0.
var handles=[]
var hud_item
var tool_timer=0.0
var show_gear=0

var palm_fill
var loose_torch
var flash_glow
var body_voice=JSON.parse_string(FileAccess.get_file_as_string("res://roles.json"))
var world_items=[]
var vis_age=0.0
var scene_origin=Vector3(999,999,999)
var scheduler=preload("res://render_budget.gd").new()
var chair_instances=[]
var painted_chair
var auto_scale=100.0
var ratio_time=0.0
var frame_count=0
var calm=0
var mic
var capture
var heard_db=-100.0
var loud_time=0.0
var score
var under
var batch_count=0
var geometry_in=0
var meter_base
var meter_pips=[]
var limit_mark
var live_value
var decibels=-84.0
var freshness=0.
var heard_seconds=0.
var heard_cut=0.
var hold_alert=0.
var peak_signal=-85.
var calibration=0.
func t(a,b):
 return a if int(opt.lang)==0 else b

func add(p,node,pos=Vector3.ZERO):
 p.add_child(node)
 if node is Node3D:node.position=pos
 return node

func material(name,color,meters=2.4,glow=0.0):
 var key=name+str(color)+str(meters)+str(glow)
 if key in mats:return mats[key]
 var m=StandardMaterial3D.new()
 m.albedo_color=color
 m.roughness=.76
 if name!="":
  var path="res://art/"+name+"_"
  m.albedo_texture=load(path+"Diffuse.jpg")
  m.normal_texture=load(path+"nor_gl.jpg")
  m.normal_enabled=true
  m.roughness_texture=load(path+"Rough.jpg")
  m.uv1_triplanar=true
  m.uv1_world_triplanar=true
  m.uv1_scale=Vector3.ONE/meters
  m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
  texmats.append(m)
 if glow>0:
  m.emission_enabled=true
  m.emission=color
  m.emission_energy_multiplier=glow
 mats[key]=m
 return m

func solid(p,size,pos):
 var body=add(p,StaticBody3D.new(),pos)
 var shape=add(body,CollisionShape3D.new())
 shape.shape=BoxShape3D.new()
 shape.shape.size=size
 return body

# All visible kit sections keep the original faces. Scale their metre-space
# bounds to the level plan. A collision proxy is independent of the model.
var parts={}
func component(id):
 if not parts.has(id):parts[id]=load("res://art/modules/"+id+".obj")
 return parts[id]

func piece(id,p,pos,size,mat,collision=false):
 var b=add(p,MeshInstance3D.new(),pos)
 b.mesh=component(id)
 b.scale=size
 b.material_override=mat
 b.set_meta("module",id)
 if collision:
  solid(p,size,pos)
  if p==self and size.length()>3.5 and size.x*size.y*size.z>.45:
   var occ=add(self,OccluderInstance3D.new(),pos)
   var shape=BoxOccluder3D.new()
   shape.size=size*.977
   occ.occluder=shape
 return b

func model(n,pos,angle=0.0,s=1.0,parent=self):
 var path="res://art/"+n+"/"+n+".gltf" if n not in ["mother","samir","sleep","doctor","strike","case_a","case_b"] else "res://art/"+n+".gltf"
 if parent==self and n in ["dining_chair_02","painted_wooden_chair_01","wheelchair_01","old_bed_frame","Rockingchair_01","drawer_cabinet"] and pos.y<.3:
  var dimension=2.1 if n=="old_bed_frame" else 1.24
  if n!="wheelchair_01":contact(V(pos.x,0,pos.z),dimension*s,dimension*s)
 if not packed_models.has(path):packed_models[path]=load(path)
 var obj=add(parent,packed_models[path].instantiate(),pos)
 obj.set_meta("prop",n)
 obj.rotation.y=angle
 obj.scale=Vector3.ONE*s
 if n=="painted_wooden_chair_01":
  for mesh in obj.find_children("*","MeshInstance3D",true,false):
   if not painted_chair:
    painted_chair=mesh.get_active_material(0).duplicate()
    painted_chair.albedo_color=Color("908372")
   mesh.set_surface_override_material(0,painted_chair)
 return obj

func light(pos,col,power,reach,sh=false,parent=self):
 var o=add(parent,OmniLight3D.new(),pos)
 o.light_color=col
 o.light_energy=power
 o.omni_range=reach
 o.omni_attenuation=1.25
 local_lights.append(o)
 if sh:lights.append(o)
 return o

func sign3(pos,a,b,angle=0.0,sz=.004,color=GOLD,p=self):
 var label=add(p,Label3D.new(),pos)
 label.rotation.y=angle
 label.font=font
 label.font_size=58
 label.pixel_size=sz
 label.text=t(a,b)
 label.modulate=color
 label.outline_size=3
 label.double_sided=false
 signs.append([label,a,b])
 return label

func architecture(width,center,depth,height,wall,flooring):
 piece("floor",self,V(0,-.12,center),V(width,.24,depth),flooring,true)
 piece("floor",self,V(0,height+.1,center),V(width,.2,depth),material("grey_plaster",Color("75736f"),4))
 var wainscot=material("old_wood_floor",Color("696662"))
 for side in [-1,1]:
  var x=side*width*.5
  piece("wall",self,V(x,height*.5,center),V(.24,height,depth),wall,true)
  for y in [.11,1.15,height-.14]:
   piece("moulding",self,V(x-side*.16,y,center),V(.12,.14,depth),wainscot)
  piece("panel",self,V(x-side*.12,.58,center),V(.08,1.14,depth),wainscot)
 for z in range(int(center-depth*.5)+1,int(center+depth*.5),4):
  piece("moulding",self,V(0,height-.15,z),V(width,.3,.15),wainscot)
  if center==-30.5 and (abs(z+26.5)<1.9 or abs(z+32.5)<1.9):continue
  for x in [-width*.5+.2,width*.5-.2]:
   piece("column",self,V(x,height/2,z),V(.24,height,.21),wainscot)

func doorway(z,width,height,home=false):
 var wall=material("white_plaster_rough_01" if home else "decrepit_wallpaper",Color("d3c7b3") if home else Color("8c948d"),3.2)
 var wood=material("brown_planks_03" if home else "painted_plaster_wall",Color("976948") if home else Color("abc6bb"),1.8)
 var brass=material("rusty_metal_02",Color("b89159"),.45)
 for side in [-1,1]:
  piece("wall",self,V(side*(width+1.6)/4,height*.5,z),V((width-1.6)*.5,height,.26),wall,true)

  piece("moulding",self,V(side*.9,1.35,z+.13),V(.06,2.7,.1),brass)
 piece("wall",self,V(0,(height+2.55)/2,z),V(1.6,height-2.55,.26),wall,true)
 piece("doorcase",self,V(0,1.34,z),V(1.746,2.68,.37),wood)
 var pivot=add(self,Node3D.new(),V(-.72,0,z))
 var panel3=furnishing("door",V(.72,.008,0),0.,2.52,pivot,false)
 panel3.scale=V(1.44*201.84/(2.52*79.979),1.,2.41)
 for part in panel3.find_children("*","MeshInstance3D",true,false):part.material_override=wood
 for dir in [-1,1]:

  lever(pivot,1.305,dir,brass)
 if home:
  home_door=pivot
  pivot.rotation.y=1.68
 else:
  portals.append(pivot)
  blocks.append(solid(self,V(1.6,2.6,.33),V(0,1.3,z)))
  model("industrial_wall_lamp",V(0,2.98,z+.18))
  light(V(0,2.84,z+.56),WARM,2.45,5.6,true)

# Keep one skinned actor per role instance. The imported meshes have identical
# bind order and viseme names. Near detail never creates a second actor.
var cast_slots=[]
var near_library={}
var loading_role=""
var check_cast_in=0.
var modest_device=false

func limited_gpu(adapter,cpu,ram):
 var name=adapter.to_lower().replace(" ","")
 return ("gt635m" in name or "gt630m" in name or "gt640m" in name
  or "hdgraphics4000" in name or "hdgraphics3000" in name
  or "3317u" in cpu.to_lower() or (ram>0 and ram<=8589934592))

func detail_tick(dt):
 check_cast_in-=dt
 if check_cast_in>0:return
 check_cast_in=.096
 var desired={}
 var closest={}
 var allowed=state not in ["menu","slots","credits","settings","rights"] and opt.detail>0 and (opt.detail==2 or not (modest_device or touch_mode))
 for slot in cast_slots:
  var mes=slot.node
  slot.wanted=false
  if not allowed or not mes.is_visible_in_tree() or not mes.layers&cam.cull_mask:continue
  var center=mes.global_position+mes.global_basis*Vector3(0,1.12,0)
  var dist=cam.global_position.distance_squared_to(center)
  var cutoff=5.1 if slot.near else 4.1
  if dist>cutoff*cutoff or cam.is_position_behind(center):continue
  if state not in ["intro","ending"] and not scheduler.on_screen(cam,center,.91):continue
  slot.wanted=true
  closest[slot.id]=minf(dist,closest.get(slot.id,INF))
 var ordered=closest.keys()
 ordered.sort_custom(func(a,b):return closest[a]<closest[b])
 for i in mini(ordered.size(),1 if modest_device or touch_mode else 2):
  desired[ordered[i]]=true
 if loading_role!="":
  var path="res://art/cast/"+loading_role+"_close.gltf"
  var status=ResourceLoader.load_threaded_get_status(path)
  if status==ResourceLoader.THREAD_LOAD_LOADED:
   var packed=ResourceLoader.load_threaded_get(path)
   if desired.has(loading_role):
    var sample=packed.instantiate()
    near_library[loading_role]=sample.find_children("*","MeshInstance3D",true,false)[0].mesh
    sample.free()
   loading_role=""
  elif status!=ResourceLoader.THREAD_LOAD_IN_PROGRESS:loading_role=""
 for slot in cast_slots:
  var use_near=slot.wanted and desired.has(slot.id) and near_library.has(slot.id)
  if use_near==slot.near:continue
  var mes=slot.node
  var values=[]
  for i in mes.get_blend_shape_count():values.append(mes.get_blend_shape_value(i))
  var overrides=[]
  for i in mes.get_surface_override_material_count():overrides.append(mes.get_surface_override_material(i))
  mes.mesh=near_library[slot.id] if use_near else slot.base
  for i in mini(mes.get_surface_override_material_count(),overrides.size()):mes.set_surface_override_material(i,overrides[i])
  for i in mini(mes.get_blend_shape_count(),values.size()):mes.set_blend_shape_value(i,values[i])
  slot.near=use_near
 for id in near_library.keys():
  if not desired.has(id):near_library.erase(id)
 if loading_role!="":return
 for id in desired:
  if not near_library.has(id):
   if ResourceLoader.load_threaded_request("res://art/cast/"+id+"_close.gltf")==OK:loading_role=id
   break

func cast_model(who,pos,angle,scale_factor=1.,parent=self):
 var path="res://art/cast/"+who+".gltf"
 if not packed_models.has(path):packed_models[path]=load(path)
 var obj=add(parent,packed_models[path].instantiate(),pos)
 obj.rotation.y=angle
 obj.scale=Vector3.ONE*scale_factor
 pose(obj,"Rest",0.)
 var mesh3=obj.find_children("*","MeshInstance3D",true,false)[0]
 cast_slots.append({"id":who,"node":mesh3,"base":mesh3.mesh,"near":false,"wanted":false})
 return obj

func actor(who,pos,angle,scale_factor=1.,cinematic=false):
 var id="samir" if who=="sleep" else who
 var obj=cast_model(id,pos,angle,scale_factor)
 if who=="sleep":obj.find_children("*","MeshInstance3D",true,false)[0].set_blend_shape_value(0,1.)
 return obj

func pose(obj,clip,sec):
 var a=obj.find_child("AnimationPlayer",true,false)
 if a.assigned_animation!=clip:a.play(clip)
 if clip=="Walk":sec=fposmod(sec,1.16)
 a.seek(clampf(sec,0,a.get_animation(clip).length),true)
 a.pause()

func home():
 architecture(7,HOME,12,3.3,material("white_plaster_rough_01",Color("9d9076"),3.25),material("herringbone_parquet",Color("a5856a"),2.8))
 doorway(HOME,7,3.3,true)
 for i in [-1,1]:
  piece("wall",self,V(0,1.65,HOME+6*i),V(7,3.3,.25),material("white_plaster_rough_01",Color("908269")))
 model("wooden_bookshelf_worn",V(-3,0,HOME+1.5),PI/2)
 model("modern_arm_chair_01",V(-2.2,0,HOME+4),2.3)
 model("vintage_cabinet_01",V(2.98,.342,HOME+2.2),-PI/2)
 model("old_bed_frame",V(-1.4,0,HOME-3.8),0,1.27)
 model("side_table_01",V(-.35,0,HOME-4.45))
 model("alarm_clock_01",V(-.34,.555,HOME-4.46),-2.27,1.5)
 clocklight=light(V(-.04,.94,HOME-3.98),WARM,.115,1.07)
 model("drawer_cabinet",V(2.91,0,HOME-2.5),-PI/2)
 model("Rockingchair_01",V(1.94,-.1,HOME-4.18),-.84)
 piece("mattress",self,V(-1.4,.62,HOME-3.8),V(1.1,.24,2.41),material("denim_fabric",Color("f3ebe2")))
 var linen=material("denim_fabric",Color("839290"),1.2)
 drape(linen)
 piece("pillow",self,V(-1.4,.805,HOME-4.7),V(.86,.14,.4),material("grey_plaster",Color.WHITE))
 var glass=material("",COLD,1,1.1)
 piece("window",self,V(-3.31,1.98,HOME-2.87),V(1.85,1.72,.092),linen).rotation.y=PI/2
 piece("screen",self,V(-3.36,1.98,HOME-2.87),V(1.82,1.64,1),glass).rotation.y=PI/2
 for i in 2:
  piece("curtain",self,V(-3.22,1.68,HOME-4.0+i*2.15),V(.63,2.66,.14),linen).rotation.y=PI/2

 light(V(.68,2.73,HOME-.61),Color("8abdd3"),1.39,4.87,true)
 light(V(1.4,2.82,HOME+4.4),Color("ffac60"),.52,5.35,true)
 light(V(-2.82,2.23,HOME-3),COLD,.39,5.2,true)
 dawn=light(V(-1,2.4,HOME-3.5),Color("ffdfa3"),0,8)
 son=actor("samir",V(0,0,HOME+2.07),1.85,1.015,true)
 mom=actor("mother",V(1.47,0,HOME+1.57),-1.16,.975,true)
 sleeper=actor("sleep",V(-1.4,.884,HOME-3.037),0)
 sleeper.rotation.x=-PI/2
 sleeper.visible=false
 furnish()
 dial()

func drape(mat):
 # Scopia Bed 1 quilt. Fit its authored folds to the sleeper without
 # introducing additional faces. The cinematic still folds from the foot.
 linen_mesh=add(self,Node3D.new(),V(-1.4,0,HOME-4.316))
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 var quilt=piece("quilt",linen_mesh,V(0,.718,.87),V(1.36,.512,1.74),mat)
 var arrays=quilt.mesh.surface_get_arrays(0)
 var pts=arrays[Mesh.ARRAY_VERTEX].duplicate()
 for i in pts.size():
  var v=pts[i]
  var t=smoothstep(-.22,.42,v.z)
  var fold=maxf(v.y-.274,0.)
  var torso=(1.-smoothstep(.15,.43,absf(v.x)))*(.586-.121*t)
  v.y+=torso-.126-.89*fold
  v.y-=.318*smoothstep(.327,.49,v.z)
  v.z+=.038*smoothstep(.255,.50,v.y)*(1.-smoothstep(-.5,-.35,v.z))
  pts[i]=v
 arrays[Mesh.ARRAY_VERTEX]=pts
 quilt.mesh=ArrayMesh.new()
 quilt.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)

func waiting_room():
 extras()
 var steel=material("rusty_metal_02",Color("756d63"),1)
 var wall=material("decrepit_wallpaper",Color("a8a398"),3.4)
 architecture(19,2.5,23,6,wall,material("concrete_floor_damaged_01",Color("98948a"),4))
 piece("wall",self,V(0,3,14),V(19,6,.25),wall,true)
 var shared_from=get_child_count()
 doorway(-9,19,6)
 for i in range(shared_from,get_child_count()):get_child(i).set_meta("threshold",true)
 model("industrial_wall_lamp",V(.0,2.95,-9.19),PI)
 stage_lamp=light(V(.11,2.65,-9.63),Color("eef8ff"),20.,7.)
 # Narrow spill from the reception fixture. Brighten only pixels inside
 # the projected door gap. The real leaf and frame still occlude reception.
 stranger=actor("samir",V(0,0,-7.35),PI,1.07)
 stranger.visible=false
 # The three chairs and a missing fourth.
 for i in 3:
  var pos=[V(-3,0,-2),V(3,0,-2),V(0,0,1)][i]
  var seat=add(self,Node3D.new(),pos)
  seats.append(seat)
  register("seat"+str(i),seat,V(0,1.173,0),"أدر الكرسي","Turn chair",2.5)
  model("painted_wooden_chair_01",Vector3.ZERO,0,1.25,seat)
  solid(self,V(.68,1.17,.68),pos+Vector3.UP*.585)
  var arrow=mark(seat,V(0,.569,.015),"↑","↑",.0048,Color("090907"))
  arrow.rotation=V(-PI/2,PI,0.)
  arrow.shaded=false
  model("hanging_industrial_lamp",pos+Vector3.UP*5.97)
  var bulb=light(pos+Vector3.UP*4.37,WARM,0,5.9)
  bulbs.append(bulb)

 waiting_detail()
 var central=model("wheelchair_01",V(0,0,-2))
 central.name="Central"
 solid(self,V(.86,1.2,1.1),V(0,.6,-2))
 for r in 8:
  for col in [-7,-5,5,7]:
   if rng.randf()<.17:continue
   var pos=V(col+rng.randf_range(-.46,.46),0,-6.8+2.54*r+rng.randf_range(-.3,.3))
   var a=rng.randf_range(-PI,PI)
   var seat=model("dining_chair_02" if r%2==0 else "painted_wooden_chair_01",pos,a)
   chair_instances.append(seat)
   solid(self,V(.56,1,.6),pos+Vector3.UP*.5)
   if rng.randf()<.52:
    var floating=model("dining_chair_02",pos+Vector3.UP*rng.randf_range(3.55,5.07),-a)
    curtains.append([floating,floating.position.y])
    floating.rotation.z=rng.randf_range(-2.7,2.7)
   if r==0 or r==7:
    for floor_id in range(1,4):
     chair_instances.append(model("dining_chair_02",pos+Vector3.UP*floor_id*.98,a+floor_id*.12))
 for q in 13:
  var ceiling_seat=model("dining_chair_02",V((-1.95 if q%2 else 1.95)+rng.randf_range(-.39,.39),5.78,-6.+floori(q/2)*2.65+rng.randf_range(-.32,.32)),q*1.75)
  ceiling_seat.rotation.x=PI
  chair_instances.append(ceiling_seat)
 for z in [-5,3,10]:
  for x in [-4,4]:
   model("hanging_industrial_lamp",V(x,5.97,z))
   var l=light(V(x,4.37,z),COLD,0,8.5,x==-4)
   bulbs.append(l)

 for x in [-8.78,8.78]:
  for h in [4.1,4.35,4.67]:
   piece("moulding",self,V(x,h,2.43),V(.15,.14,22.9),steel)

var touch_mode=OS.get_name()=="Android" or "--touch-test" in OS.get_cmdline_user_args()
var pad

func _ready():
 rng.seed=317
 modest_device=limited_gpu(RenderingServer.get_video_adapter_name(),OS.get_processor_name(),OS.get_memory_info().get("physical",0))
 if modest_device and not touch_mode:
  opt.merge({"scale":100,"smart":0,"floor":65,"target":0,"limit":0,"shadow":1,"aa":0,"dust":0,"draw":0,"res":2},true)
 if touch_mode:
  opt.merge({"scale":75,"smart":0,"floor":55,"target":0,"limit":0,"shadow":1,"aa":0,"dust":0,"grain":0,"draw":0,"sens":50},true)
  get_tree().quit_on_go_back=false
 replay_test=args.has("test") and not OS.get_environment("LAST_AWAKE_QA").is_empty()
 var saved=readfile("config")
 for key in opt:
  if saved.has(key):opt[key]=int(saved[key])
 if touch_mode:opt.mic=0
 if replay_test:
  opt.scale=95
  opt.aa=0
  opt.vsync=0
  opt.lang=int(args.has("english"))
 get_viewport().use_occlusion_culling=true
 var world=add(self,WorldEnvironment.new())
 world.environment=env
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("05090c")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("8da5ba")
 env.fog_light_color=Color("566b76")
 env.fog_light_energy=.42
 env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 env.adjustment_enabled=true
 env.adjustment_contrast=1.018
 env.adjustment_saturation=.71
 add(self,player)
 player.floor_snap_length=.45
 player.floor_constant_speed=true
 player.collision_mask=1
 var shape=add(player,CollisionShape3D.new(),V(0,.88,0))
 shape.shape=CapsuleShape3D.new()
 shape.shape.radius=.29
 shape.shape.height=1.74
 add(self,cam)
 cam.near=.04
 add(cam,spot,V(.074,-.068,-.104))
 spot.layers=127
 fill.layers=127
 spot.spot_angle=28
 spot.spot_angle_attenuation=1.33
 spot.spot_range=25
 spot.shadow_bias=.095
 spot.light_cull_mask=255
 fill.light_cull_mask=255
 spot.shadow_normal_bias=1.75
 spot.shadow_blur=1.12
 spot.shadow_reverse_cull_face=true
 cam.far=125
 cam.near=.091
 spot.spot_attenuation=.872
 spot.light_color=Color("ffefd1")
 spot.light_energy=3.45
 add(cam,fill)
 fill.light_color=COLD
 fill.omni_range=3.1
 fill.light_energy=.24
 for factory in [home,waiting_room]:
  var idx=get_child_count()
  factory.call()
  var layer=1<<sectors.size()
  sectors.append(layer)
  for j in range(idx,get_child_count()):
   var obj=get_child(j)
   var visual=obj.find_children("*","VisualInstance3D",true,false)
   if obj is VisualInstance3D:visual.append(obj)
   for child in visual:
    if child is Light3D:
     child.layers=127
     continue
    child.layers=130 if obj.has_meta("threshold") else layer
 scheduler.instance_static(self,chair_instances)
 for z in [3,-15,-30,-46,-60,-79]:
  var d=add(self,CPUParticles3D.new(),V(0,3.8,z))
  d.layers=126
  d.amount=195
  d.lifetime=23
  d.preprocess=2
  d.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
  d.emission_box_extents=V(5,3,11)
  d.gravity=V(.002,-.009,.003)
  d.initial_velocity_max=.145
  d.mesh=component("card")
  d.scale_amount_min=.003
  d.scale_amount_max=.009

  d.material_override=material("",Color("bdad86"),1,.14)
  d.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  dust.append(d)
 build_ui()
 build_hospital()
 scheduler.index_targets(targets)
 if touch_mode:
  pad=add(ui,preload("res://touch.gd").new())
  pad.attach(self)
  saved_mark.position=Vector2(45,146)
  performance.position=Vector2(270,43)
  dot.add_theme_font_size_override("font_size",24)
  objective.add_theme_font_size_override("font_size",21)
  prompt.add_theme_font_size_override("font_size",23)
 rainfall=audio("rain",-19,true)
 rainfall.set_meta("amb",true)

 air=audio("breath",-20,true)

 voice=add(self,AudioStreamPlayer.new())
 if AudioServer.get_bus_index("Receiver")==-1:
  var bus=AudioServer.bus_count
  AudioServer.add_bus()
  AudioServer.set_bus_name(bus,"Receiver")
  var low=AudioEffectLowPassFilter.new()
  low.cutoff_hz=3160.
  var high=AudioEffectHighPassFilter.new()
  high.cutoff_hz=352.
  var tape=AudioEffectDistortion.new()
  tape.mode=AudioEffectDistortion.MODE_LOFI
  tape.drive=.31
  tape.post_gain=-2.
  for effect in [high,tape,low]:AudioServer.add_bus_effect(bus,effect)
 flight=add(self,AudioStreamPlayer.new())
 flight.stream=preload("res://sound/flight.ogg")
 flight.stream.loop=true
 apply_settings(true)
 main_menu()

func audio(id,db=0.0,loop=false,speed=1.0,at=null):
 var p
 if at==null:p=add(self,AudioStreamPlayer.new())
 else:
  p=add(self,AudioStreamPlayer3D.new(),at)
  p.unit_size=3.8
 p.stream=load("res://sound/"+id+".ogg")
 p.set_meta("gain",db)
 p.volume_db=db+linear_to_db(opt.fx*.01)
 p.pitch_scale=speed
 if loop:p.stream.loop=true
 else:p.finished.connect(p.queue_free)
 p.play()
 return p

func say(id):
 queue.append(id)

func speak(dt):
 sub_len-=dt
 if not voice.playing and queue.size() and sub_len<=.025:
  sub_id=queue.pop_front()
  voice.bus="Receiver" if sub_id>=1000 else "Master"
  sub_id%=1000
  voice.stream=load("res://speech/"+"en"+str(sub_id)+".ogg")
  voice.play()
  sub_len=voice.stream.get_length()+.085
 var by=""
 if sub_id>=0 and sub_id<body_voice.size():
  if body_voice[sub_id]=="consultant":by=t("الطبيب    /    ","Doctor    /    ")
  if body_voice[sub_id]=="nurse":by=t("الممرّضة    /    ","Nurse    /    ")
 subtitles.text=by+lines[sub_id][opt.lang] if sub_len>0 and opt.sub else ""

func silence():
 voice.stop()
 voice.bus="Master"
 queue.clear()
 sub_len=0
 subtitles.text=""

func step(at=null):
 var i=rng.randi_range(1,6)
 if i==last_step:i=i%6+1
 last_step=i
 var material_pitch=1.0
 var gain=-7.0
 if at==null:
  var x=absf(player.position.x)
  if x>7 and x<14:
   material_pitch=1.18
   gain=-4.
  elif player.position.y< -2.7:material_pitch=.84
  elif player.position.y>3 or (player.position.z< -53 and player.position.z> -68):
   gain=-11.
   material_pitch=.92
 audio("step"+str(i),gain,false,material_pitch*rng.randf_range(.94,1.036),at)

func save_path(slot):
 if slot in ["auto","turn","before"] and active_id!="":slot=active_id+"_"+slot
 return "user://"+("II24-" if slot=="config" else "II11-")+slot+".json"

func readfile(slot):
 for path in [save_path(slot),save_path(slot)+".bak"]:
  if not FileAccess.file_exists(path):continue
  var json=JSON.new()
  if json.parse(FileAccess.get_file_as_string(path))==OK and json.data is Dictionary:return json.data
 return {}

func writefile(slot,d):
 if replay_test:return
 var path=save_path(slot)
 var tmp=path+".writing"
 var f=FileAccess.open(tmp,FileAccess.WRITE)
 if not f:return
 f.store_string(JSON.stringify(d))
 f.flush()
 var ok=f.get_error()==OK
 f.close()
 if not ok:return
 if FileAccess.file_exists(path):
  var old=JSON.new()
  if old.parse(FileAccess.get_file_as_string(path))==OK and old.data is Dictionary:
   if DirAccess.rename_absolute(path,path+".bak")!=OK:return
 if DirAccess.rename_absolute(tmp,path)!=OK:push_warning("Could not commit "+slot)

func apply_settings(window=false):
 scene_origin=Vector3.INF
 if window and not replay_test and not touch_mode:
  DisplayServer.window_set_mode([DisplayServer.WINDOW_MODE_WINDOWED,DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN][opt.screen])
  if opt.screen!=1:
   DisplayServer.window_set_size(RES[opt.res])
   if opt.screen==0:DisplayServer.window_set_position(DisplayServer.screen_get_position()+(DisplayServer.screen_get_size()-RES[opt.res])/2)
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if opt.vsync else DisplayServer.VSYNC_DISABLED)
 Engine.max_fps=[30,60,90,120,144,0][opt.limit]
 auto_scale=opt.scale
 get_viewport().scaling_3d_scale=auto_scale*.01
 get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X,Viewport.MSAA_8X][opt.aa]
 get_viewport().positional_shadow_atlas_size=[512,1024,2048,4096][opt.shadow]
 for l in lights:l.shadow_enabled=opt.shadow>1
 spot.shadow_enabled=opt.shadow>0
 for d in dust:d.visible=bool(opt.dust)
 for m in texmats:m.normal_enabled=bool(opt.normal)
 env.adjustment_brightness=opt.bright*.01
 post.material.shader=post_high if opt.shadow>=2 else post_low
 post.material.set_shader_parameter("grain",float(opt.grain)*.44)
 voice.volume_db=linear_to_db(opt.voice*.01)
 for player3 in get_children():
  if player3.has_meta("gain"):
   if player3==score:
    score.stream_paused=not opt.music
    score.volume_db=-80. if not opt.music else linear_to_db(opt.music*.01)+(-24 if state in ["menu","ending","credits"] else -80)
    continue
   player3.volume_db=player3.get_meta("gain")+linear_to_db((opt.amb if player3.has_meta("amb") else opt.fx)*.01)

 for item in signs:item[0].text=t(item[1],item[2])
 if is_instance_valid(terminal):refresh_case()

func place(node,x,y,w,h):
 node.position=Vector2(x,y)
 node.size=Vector2(w,h)
 return node

func rect(p,x,y,w,h,color):
 var r=add(p,ColorRect.new())
 r.color=color
 r.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return place(r,x,y,w,h)

func textlabel(p,txt,x,y,w,h,size=21,col=Color.WHITE,align=1,logo=false):
 var l=add(p,Label.new())
 l.add_theme_font_override("font",preload("res://art/Amiri.ttf") if logo else font)
 l.add_theme_font_size_override("font_size",size)
 l.add_theme_color_override("font_color",col)
 l.add_theme_color_override("font_shadow_color",Color(0,0,0,.92))
 l.add_theme_constant_override("shadow_offset_y",2)
 l.text=txt
 l.horizontal_alignment=align
 l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 return place(l,x,y,w,h)

func style(col,border):
 var s=StyleBoxFlat.new()
 s.bg_color=col
 s.border_color=border
 s.border_width_bottom=1
 s.border_width_left=3
 s.set_corner_radius_all(3)
 s.content_margin_left=12
 s.content_margin_right=12
 return s

func btn(txt,x,y,w,h,fn,active=false,size=19):
 var b=add(menu,Button.new())
 b.text=txt
 b.add_theme_font_override("font",font)
 b.add_theme_font_size_override("font_size",size)
 b.add_theme_stylebox_override("normal",style(Color("453b2def") if active else Color("0d191eeb"),Color("ba8655") if active else Color("475353")))
 for k in ["hover","pressed","focus"]:b.add_theme_stylebox_override(k,style(Color("564431f0"),GOLD))
 b.add_theme_color_override("font_color",GOLD if active else Color("e4e6df"))
 b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 b.pressed.connect(func():audio("click",-23,false,1.58))
 b.pressed.connect(fn)
 return place(b,x,y,w,h)

func build_ui():
 loader=preload("res://transition.gd").new()
 add_child(loader)
 add_child(ui)
 add(ui,hud)

 add(ui,post)
 post.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 post.mouse_filter=Control.MOUSE_FILTER_IGNORE
 post.material=ShaderMaterial.new()
 var shader=Shader.new()
 shader.code="""shader_type canvas_item;
 uniform sampler2D scene : hint_screen_texture, filter_linear_mipmap, repeat_disable;
 uniform float defocus=0.;
 uniform float grain=1.;
 uniform float vision=0.;
 uniform float spill=0.;
 uniform vec2 portal[4];
 float half_plane(vec2 a,vec2 b,vec2 p){
  vec2 edge=normalize(b-a);
  return dot(p-a,vec2(-edge.y,edge.x));
 }
 uniform float fear=0.;
 uniform float interior=0.;
 uniform float lens=1.;
 void fragment(){
 vec2 d=(SCREEN_UV-.5)*vec2(1.05,1.);
 float edge=smoothstep(.15,.80,length(d));
 float n=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
 vec3 c=textureLod(scene,SCREEN_UV,0.).rgb;
 if (lens>.5){
 vec3 soft=textureLod(scene,SCREEN_UV,2.).rgb;
 vec3 light=textureLod(scene,SCREEN_UV,4.).rgb;
 vec3 haze=textureLod(scene,SCREEN_UV,5.).rgb;
 c=mix(c,soft,edge*.24*interior);
 c+=.28*max(soft-.62,vec3(0.))+.38*max(light-.36,vec3(0.))+.27*max(haze-.26,vec3(0.));
 }
 if (defocus>.01) {
  vec2 u=SCREEN_PIXEL_SIZE*1.7;
  vec3 b=textureLod(scene,SCREEN_UV,1.55).rgb*2.;
  b+=textureLod(scene,SCREEN_UV+u,1.3).rgb+textureLod(scene,SCREEN_UV-u,1.3).rgb;
  u.x=-u.x;
  b+=textureLod(scene,SCREEN_UV+u,1.3).rgb+textureLod(scene,SCREEN_UV-u,1.3).rgb;
  c=mix(c,b/6.,defocus);
 }
 if(spill>.001){
  float x=min(half_plane(portal[0],portal[1],SCREEN_UV),half_plane(portal[2],portal[3],SCREEN_UV));
  float y=min(half_plane(portal[1],portal[2],SCREEN_UV),half_plane(portal[3],portal[0],SCREEN_UV));
  float gap=min(x,y);
  float glare=exp(-max(0.,-gap)*37.);
  float inside=smoothstep(-.003,.009,gap);
  c+=vec3(.91,.97,1.)*spill*(.19*glare+inside*(.39+min(.42,length(c)*.67)));
 }
 float l=dot(c,vec3(.2126,.7152,.0722));
 vec3 shadows=mix(vec3(.74,1.015,1.08),vec3(.85,.96,1.09),interior);
 vec3 highs=mix(vec3(1.05,1.01,.92),vec3(1.05,1.01,.93),interior);
 c*=mix(shadows,highs,smoothstep(.01,.5,l));
 c=(c*.92+vec3(l)*.08)*(1.-edge*.72)+vec3(.005,.009,.011);
 if(vision>0.001) {
  vec2 shift=vec2(d.x*.019,0.)*vision;
  c=mix(c,texture(scene,SCREEN_UV+shift).rgb*.72,vision*.29);
  c.b=mix(c.b,texture(scene,SCREEN_UV-shift).b,vision*.66);
  c=mix(c,vec3(l)*vec3(.49,1.13,1.22),vision*.72);
  vec2 borders=abs(SCREEN_UV*2.-1.);
  float rim=smoothstep(.57,1.,max(borders.x,borders.y)+.024*sin(d.x*41.+d.y*17.+TIME*2.9));
  c=mix(c,vec3(.008,.04,.055)+n*.06+vec3(.06,.21,.23)*pow(rim,8.),rim*vision*.94);
 }
 c+=vec3(.24,.006,.003)*fear*edge;
 c+=(.004+grain*.021)*(n-.5);
 COLOR=vec4(c,1.);
 }"""
 post_high=shader
 post_low.code=shader.code.replace("filter_linear_mipmap","filter_linear")
 post.material.shader=shader
 for i in 2:letter.append(rect(ui,0,0,1280,56,Color.BLACK))
 add(ui,veil)
 veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
 veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 prompt=textlabel(ui,"",240,406,800,48,20,GOLD)
 add(ui,guide)
 guide.visible=false
 dot=textlabel(ui,"•",625,337,30,46,16)
 objective=textlabel(ui,"",40,24,1200,48,17,Color("d4d1c5"),2)
 notice=textlabel(ui,"",40,112,1200,55,21,GOLD)
 subtitles=textlabel(ui,"",20,557,1240,56,24)
 gaze_warning=textlabel(ui,"",240,481,800,65,28,Color("d9ffff"))
 gaze_warning.visible=false
 subtitles.add_theme_constant_override("outline_size",6)
 prompt.add_theme_constant_override("outline_size",5)
 add(ui,menu)
 get_viewport().size_changed.connect(layout)
 layout()

func layout():
 var dims=get_viewport().get_visible_rect().size
 var offset=(dims-Vector2(1280,720))*.5
 if is_instance_valid(dev_stamp):dev_stamp.position=Vector2(dims.x-394.,dims.y-84.)-offset
 if is_instance_valid(version_stamp):version_stamp.position=Vector2(26.,dims.y-46.)-offset
 for n in [menu,hud,prompt,dot,objective,notice,subtitles,gaze_warning]:
  if not n.has_meta("base"):n.set_meta("base",n.position)
  n.position=n.get_meta("base")+offset
 place(letter[0],0,0,dims.x,52+offset.y)
 place(letter[1],0,dims.y-52-offset.y,dims.x,52+offset.y)

func panel(title="",alpha=.76):
 for child in menu.get_children():
  menu.remove_child(child)
  child.queue_free()
 menu.visible=true
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 var size=get_viewport().get_visible_rect().size
 rect(menu,-size.x,-size.y,size.x*3,size.y*3,Color(.012,.026,.032,alpha))
 if title!="":
  textlabel(menu,title,140,38,1000,79,39,GOLD,1,true)
  rect(menu,480,118,320,1,Color("936d49"))

func main_menu():
 close_feed()
 stop_mic()
 clear_action()
 state="menu"
 silence()
 veil.color.a=0
 stage=0
 loose_torch.visible=false
 flash_glow.light_energy=0.
 reveal=1
 stranger.visible=false

 portals[0].rotation.y=.33
 cam.fov=55
 panel("",.21)
 var title=add(menu,TextureRect.new())
 title.texture=preload("res://art/wordmark.svg")
 title.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 place(title,304,89,672,115)
 rect(menu,474,220,124,1,Color("c4a374aa"))
 rect(menu,682,220,124,1,Color("c4a374aa"))
 var icon=add(menu,TextureRect.new())
 icon.texture=preload("res://art/emblem.svg")
 icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 place(icon,613,193,54,54)
 migrate_runs()
 var labels=[t("متابعة","Continue"),t("لعبة جديدة","New game"),t("الإعدادات","Settings"),t("خروج","Exit")]
 var actions=[func():slots(false),func():load_run(),func():settings(0),func():get_tree().quit()]
 var first=int(runs().is_empty())
 var y=279+first*30
 for i in range(first,4):
  front_btn(labels[i],422,y,436,53,actions[i],i==first)
  y+=64
 front_btn(t("English","العربية"),645,y+15,213,43,toggle_language)
 front_btn(t("صنّاع اللعبة","Credits"),422,y+15,213,43,credits)
 dev_stamp=add(menu,Control.new())
 dev_stamp.size=Vector2(370,65)
 rect(dev_stamp,362,7,3,47,Color("d9433e"))
 textlabel(dev_stamp,t("صانع اللعبة","Game Developer"),0,-5,347,31,16,Color("99bcb9"),2)
 textlabel(dev_stamp,t("رام سليمان","Ram Suleiman"),0,17,348,49,32,Color("ffdfad"),2,true)
 version_stamp=textlabel(menu,"v"+str(ProjectSettings.get_setting("application/config/version")),0,0,180,31,16,Color("c3cecb"),0)
 version_stamp.text_direction=Control.TEXT_DIRECTION_LTR
 layout()

var version_stamp
var dev_stamp
var loader
func front_btn(label,x,y,w,h,callback,highlight=false):
 var b=btn(label,x,y,w,h,callback,highlight,21 if h>45 else 17)
 b.add_theme_color_override("font_color",Color("ffdcaa") if highlight else Color("e6e3db"))
 for k in ["normal","hover","focus","pressed"]:
  var rest=k=="normal"
  var s=StyleBoxFlat.new()
  s.bg_color=Color("281612bf") if highlight and rest else (Color("071014bb") if rest else Color("431913ed"))
  s.border_width_bottom=1
  s.border_color=Color("966a46") if highlight or not rest else Color("72878966")
  if not rest:s.border_width_top=1
  b.add_theme_stylebox_override(k,s)

func load_run(d={}):
 if loader.active:return
 state="loading"
 menu.visible=false
 silence()
 loader.show_load(t("العودة إلى الجناح","Returning to the ward") if d.size() else t("ليلة المناوبة","Night shift"))
 loader.advance(.14)
 await get_tree().process_frame
 await get_tree().process_frame
 loader.advance(.52)
 await get_tree().create_timer(.2).timeout
 loader.advance(.79)
 await get_tree().process_frame
 start_run(d)
 if d.size() and state!="intro":veil.color.a=0.
 await get_tree().process_frame
 await loader.finish()

func credits():
 state="credits"
 panel("",.82)
 var scroll=add(menu,ScrollContainer.new())
 place(scroll,128,50,1024,532)
 var reel=add(scroll,Control.new())
 reel.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var roles=[
  [t("فكرة اللعبة والإخراج","CREATED AND DIRECTED BY"),"Ram Suleiman"],
  [t("الإنتاج وتصميم تجربة الرعب","PRODUCTION  •  HORROR DESIGN"),"Ram Suleiman"],
  [t("القصة وتصميم الألغاز","STORY  •  PUZZLE DESIGN"),"Ram Suleiman"],
  [t("الشخصيات والأزياء","CAST AND COSTUMES"),"Microsoft Rocketbox   /   MakeHuman"],
  [t("التقاط الحركة","MOTION CAPTURE"),"Carnegie Mellon Graphics Lab"],
  [t("المستشفى والمدينة","HOSPITAL  •  CITY"),"Poly Haven   /   Scopia   /   Space Mushrooms"],
  [t("الموسيقى والأجواء","MUSIC AND AMBIENCE"),"Lisboa   /   Vinrax   /   Alexander Holm"],
  [t("المؤثرات الصوتية","SOUND EFFECTS"),"qubodup   /   Till Behrend   /   Kenney"],
  [t("الأداء الصوتي المركّب","SYNTHESIZED VOICES"),"Kokoro   /   Piper"],
  [t("شكر خاص لكل من لعب وشارك ملاحظاته","TO EVERY PLAYER WHO SHARED THEIR NOTES"),t("شكراً لكم","Thank you")]]
 var y=60
 for i in roles.size():
  if i%3==0:rect(reel,464,y-33,80,2,Color("a03b2c"))
  textlabel(reel,roles[i][0],0,y,1008,45,19,GOLD)
  textlabel(reel,roles[i][1],0,y+40,1008,102,64 if not i else 35,Color("f8edd9"),1,true)
  y+=196
 reel.custom_minimum_size=Vector2(1008,y+125)
 var link=btn(t("المصادر والتراخيص","Assets and licences"),359,y,290,43,rights,false,16)
 link.reparent(reel,false)
 front_btn(t("عودة","Back"),449,617,382,52,main_menu)

const LEGAL=["ATTRIBUTION","ROCKETBOX","GODOT","GODOT-COPYRIGHT","CMU","OFL","AMIRI","CINZEL"]
var legal_cache={}
func rights(doc=0,page_no=0):
 state="rights"
 panel(t("المصادر والتراخيص","Assets and licences"),.92)
 var file=LEGAL[doc]
 if not legal_cache.has(file):
  var pages=[]
  var raw=FileAccess.get_file_as_string("res://licenses/"+file+".txt")
  while raw.length()>2900:
   var idx=raw.rfind("\n",2900)
   if idx<1200:idx=2900
   pages.append(raw.left(idx+1))
   raw=raw.substr(idx+1)
  pages.append(raw)
  legal_cache[file]=pages
 var pages=legal_cache[file]
 var index=clampi(page_no,0,pages.size()-1)
 var scroll=add(menu,ScrollContainer.new())
 place(scroll,382,162,786,379)
 var copy=textlabel(scroll,pages[index],0,0,747,373,16,Color("dcd6c8"),0)
 copy.text_direction=Control.TEXT_DIRECTION_LTR
 copy.custom_minimum_size.x=747
 copy.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 for i in LEGAL.size():btn(LEGAL[i],104,157+i*49,238,44,rights.bind(i,0),doc==i,15)
 textlabel(menu,"%d  /  %d"%[index+1,pages.size()],678,554,180,51,17,GOLD)
 btn("‹",394,554,145,51,rights.bind(doc,index-1)).disabled=index==0
 btn("›",998,554,145,51,rights.bind(doc,index+1)).disabled=index>=pages.size()-1
 btn(t("عودة","Back"),480,628,320,51,credits)

func toggle_language():
 opt.lang=1-opt.lang
 writefile("config",opt)
 apply_settings()
 main_menu()

func pause_menu():
 if state in ["play","intro","ending","door"]:prev=state
 state="pause"
 panel(t("توقّف مؤقت","Paused"))
 btn(t("متابعة","Resume"),445,184,390,50,resume,true)
 if prev=="play" and stalk=="":btn(t("حفظ","Save"),445,248,390,50,func():save();resume())
 btn(t("تحميل","Load"),445,312,390,50,func():slots(false))
 btn(t("الإعدادات","Settings"),445,376,390,50,func():settings(0))
 btn(t("القائمة الرئيسية","Main menu"),445,440,390,50,main_menu)
 textlabel(menu,t("يسار للحركة     •     يمين للنظر     •     المس غرضًا لحمله     •     ثبّت زر الاستخدام لنزع المسمار","Left to move     •     Right to look     •     Tap an item to equip     •     Hold Use to pry") if touch_mode else t("حركة  WASD     •     ركض  Shift     •     تفاعل  E     •     مصباح  F     •     تلميح  H","WASD   Move     •     Shift   Run     •     E   Interact     •     F   Light     •     H   Hint"),40,579,1200,56,19,GOLD)

func resume():
 state=prev
 menu.visible=false
 if not touch_mode:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

var active_id=""
var save_page=0

func runs():
 var found=[]
 for file in DirAccess.get_files_at("user://"):
  if not file.begins_with("II11-run") or not (file.ends_with("_auto.json") or file.ends_with("_auto.json.bak")):continue
  var number=file.trim_prefix("II11-run").get_slice("_",0)
  if number.is_valid_int() and int(number)>0 and str(int(number))==number and not found.has(int(number)):found.append(int(number))
 found.sort()
 found.reverse()
 return found

func allocate_run():
 var found=runs()
 var number=maxi(int(readfile("sequence").get("next",1)),1 if found.is_empty() else found[0]+1)
 writefile("sequence",{"next":number+1})
 return "run"+str(number)

func migrate_runs():
 if replay_test or readfile("migrated").size():return
 active_id=""
 for slot in ["auto","slot1","slot2","slot3"]:
  var legacy=readfile(slot)
  if legacy.is_empty():continue
  var id=allocate_run()
  legacy.run=id
  writefile(id+"_auto",legacy)
  if readfile(id+"_auto").is_empty():return
 writefile("migrated",{"version":7})

func run_name(id):
 return readfile(id+"_title").get("name","Save "+id.trim_prefix("run"))

func slots(saving,page=0):
 if saving:
  save()
  pause_menu()
  return
 if state!="slots":settings_origin=state
 state="slots"
 panel(t("متابعة","Continue"),.84)
 var entries=runs()
 var pages=maxi(1,ceili(entries.size()/4.))
 save_page=clampi(page,0,pages-1)
 for line in 4:
  var index=save_page*4+line
  if index>=entries.size():break
  var id="run"+str(entries[index])
  var d=readfile(id+"_auto")
  d.run=id
  var y=151+line*93
  var b=btn("",173,y,540,74,func():load_run(d),index==0)
  var name_tag=textlabel(menu,run_name(id),195,y+4,496,39,20,Color("f7ead4"),0)
  name_tag.clip_text=true
  name_tag.mouse_filter=Control.MOUSE_FILTER_IGNORE
  b.disabled=not d.has("stage")
  textlabel(menu,str(d.get("date","")).left(16).replace("T"," "),195,y+39,492,28,15,GOLD,0).mouse_filter=Control.MOUSE_FILTER_IGNORE
  btn(t("تغيير الاسم","Rename"),725,y,208,74,func():edit_run(id,false))
  var del=btn(t("حذف","Delete"),945,y,162,74,func():edit_run(id,true))
  del.disabled=settings_origin=="pause" and id==active_id
 if not entries.size():textlabel(menu,t("ابدأ لعبة جديدة لإنشاء أول ملف","Start a new game to create your first save"),160,281,960,72,24)
 if pages>1:
  btn("‹",476,531,89,55,func():slots(false,save_page-1)).disabled=save_page==0
  textlabel(menu,str(save_page+1)+" / "+str(pages),565,531,150,55,20,GOLD)
  btn("›",715,531,89,55,func():slots(false,save_page+1)).disabled=save_page==pages-1
 btn(t("عودة","Back"),477,608,326,52,back)

func edit_run(id,erase):
 panel(t("حذف هذا الملف نهائياً؟","Permanently delete this save?") if erase else t("اسم ملف الحفظ","Save name"),.9)
 var field=add(menu,LineEdit.new())
 field.add_theme_font_override("font",font)
 field.add_theme_font_size_override("font_size",24)
 field.max_length=18
 field.text=run_name(id)
 field.editable=not erase
 field.alignment=HORIZONTAL_ALIGNMENT_CENTER
 place(field,339,162,602,68)
 if not erase:field.grab_focus();field.select_all()
 btn(t("حذف","Delete") if erase else t("حفظ","Save"),649,264,292,60,func():
  if erase:
   for key in ["auto","turn","before","title"]:
    for ext in ["",".bak",".writing"]:
     var file=save_path(id+"_"+key)+ext
     if FileAccess.file_exists(file):DirAccess.remove_absolute(file)
  else:
   if field.text.strip_edges()=="":return
   writefile(id+"_title",{"name":field.text.strip_edges()})
  slots(false,save_page),true)
 btn(t("إلغاء","Cancel"),339,264,292,60,func():slots(false,save_page))

func back():
 if state=="settings":
  writefile("config",opt)
  apply_settings(true)
 if state=="inventory":
  prev="play"
  resume()

 elif state=="pause":resume()
 elif settings_origin=="menu":main_menu()
 else:pause_menu()

var help_text

func option_help(id):
 var lines_help={
 "screen":t("الوضع الحصري يأخذ دقّة اللعبة، وملء الشاشة يستخدم دقّة سطح المكتب.","Exclusive uses game resolution. Borderless uses the desktop resolution."),
 "res":t("حجم نافذة اللعبة أو دقّة العرض الحصري بالبكسل.","Pixel dimensions for windowed and exclusive display modes."),
 "scale":t("دقّة المشهد ثلاثي الأبعاد. اتركها عند 100 لعرض التفاصيل الأصلية.","3D scene scale. Leave at 100 for native detail. Menus stay sharp."),
 "vsync":t("يضبط عرض الإطارات مع تردّد الشاشة لتخفيف تمزّق الصورة.","Synchronizes frames with your monitor to reduce tearing."),
 "limit":t("حد أعلى لعدد الإطارات لتقليل حرارة الجهاز واستهلاك الطاقة.","A frame cap can reduce power consumption and heat."),
 "bright":t("ارفع السطوع قليلاً إذا لم تميّز الأثاث في الظلام.","Raise this slightly if furniture disappears in the dark."),
 "shadow":t("الظلال العالية تضيف مصادر ضوء محليّة، والفائقة ترفع دقّة ظلالها.","High adds shadows from nearby lights. Ultra increases shadow resolution."),
 "aa":t("ينعّم حواف المجسّمات. القيم المرتفعة تستهلك ذاكرة أكبر للرسوم.","Smooths jagged object edges. Higher settings use more video memory."),
 "normal":t("يُظهر نتوءات الجدران والخدوش الصغيرة عند توجيه الضوء.","Reveals plaster relief and scratches under the beam."),
 "fog":t("يخفّف وضوح المسافات البعيدة. يبقى ضباب الاستيقاظ لثوانٍ في البداية.","Softens distant objects. The brief waking haze remains at the start."),
 "dust":t("جزيئات معلّقة تظهر في الضوء. يمكن إيقافها لتخفيف الحمل.","Floating specks in the light. Disable to reduce particle work."),
 "grain":t("يضيف نسيجاً خفيفاً للصورة مثل الأفلام القديمة.","Adds a fine film texture over the image."),
 "smart":t("اختياري. يسمح بخفض دقة التصيير مؤقتًا. يبقى تحسين الأداء شغّالًا عند إيقافه، وتثبت الدقة عند اختيارك.","Optional. Allows temporary reductions in render scale. Leave off for a fixed scale. Culling and scheduling stay active."),
 "target":t("معدّل الإطارات الذي تحاول الدقّة الديناميكية الحفاظ عليه.","The frame rate adaptive resolution tries to maintain."),
 "floor":t("أقل نسبة يُسمح للدقّة الديناميكية بالوصول إليها.","Lowest permitted percentage for adaptive resolution."),
 "draw":t("مدى رسم التفاصيل والأغراض البعيدة بالأمتار.","Distance at which distant objects and details are drawn, in metres."),
 "detail":t("الوضع التلقائي يحافظ على الذاكرة في الهواتف والأجهزة الضعيفة. الخيار الفائق يحمّل التفاصيل عند الاقتراب.","Auto saves memory on phones and entry-level PCs. Ultra loads extra detail when you approach."),
 "haze":t("يغيّر كثافة الضباب عند تشغيله من تبويب الرسوم.","Controls mist density when fog is enabled under Graphics."),
 "meter":t("يعرض عدد الإطارات ودقّة المشهد ومدى الرؤية أثناء اللعب.","Displays frame rate, render scale and view distance during play."),
 "mic":t("إذن اختياري. يقيس مستوى الصوت محلياً فقط ولا يسجّل أو يرسل شيئاً.","Opt in to measure local loudness. No recording or transmission."),
 "threshold":t("رقم أكبر يعني أن الطبيب ينتبه لصوت أخف. الخط الذهبي هو العتبة.","A higher number detects quieter sounds. The gold marker is your threshold."),
 "sway":t("خفّضه إذا سبّبت حركة الرأس عند المشي دواراً.","Reduce this to limit head motion when walking."),
 "invert":t("يعكس اتجاه النظر لأعلى وأسفل عند تحريك الفأرة.","Reverses the vertical mouse direction."),
 "fov":t("الزاوية التي تراها الكاميرا بالدرجات. القيمة الأكبر توسّع الرؤية.","Camera viewing angle in degrees. Higher values widen the view."),
 "shake":t("يتحكم في تغيّر مجال الرؤية والألوان عند رؤية الأشباح ونبضات المطاردة.","Controls ghost color shifts, lens distortion and chase pulses."),
 "lang":t("لغة الواجهة والترجمة. الحوار بالإنجليزية.","Interface and subtitles. Speech stays in English.")}
 if is_instance_valid(help_text):help_text.text=lines_help.get(id,t("عدّل القيمة بأزرار الزيادة والنقصان.","Adjust the value using the minus and plus buttons."))

func bind_explain(row,y):
 var help_btn=btn("?",1067,y+3,45,38,option_help.bind(row[0]),false,16)
 help_btn.mouse_entered.connect(option_help.bind(row[0]))
 for dir in [-1,1]:
  var adjust=btn("−" if dir<0 else "+",389+dir*141,y,52,45,change.bind(row,dir))
  adjust.mouse_entered.connect(option_help.bind(row[0]))

func explain_settings(tab):
 help_text=textlabel(menu,"",118,538,1040,54,17,Color("98c6be"))
 help_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 help_text.text=t("مرّر المؤشر على علامة الاستفهام بجانب الخيار لشرح وظيفته.","Hover over a question mark beside an option for an explanation.")
 if touch_mode:help_text.text=t("المس علامة الاستفهام بجانب الخيار لشرح وظيفته.","Tap the question mark next to a setting to learn more.")
 if tab==5:
  option_help("mic")
  var name=AudioServer.input_device
  if name.length()>39:name=name.substr(0,39)+"…"
  var choose=btn(t("تبديل الجهاز    /    ","Switch input    /    ")+name,204,318,549,56,next_device,false,16)
  choose.disabled=not opt.mic
  var btncal=btn(t("معايرة ضوضاء الغرفة","Calibrate room noise"),774,318,307,56,func():
   peak_signal=-85.
   calibration=3.1)
  btncal.disabled=not opt.mic
  textlabel(menu,t("تكلّم لاختبار الشريط. أثناء المعايرة التزم الصمت لثلاث ثوانٍ.","Speak to test the meter. During calibration, stay silent for three seconds."),110,376,1060,36,17,GOLD)
  textlabel(menu,t("فوق الخط الذهبي يسمعك الطبيب. استخدم سماعات الرأس لتفادي التقاط أصوات اللعبة.","Crossing the gold line alerts the doctor. Wear headphones to avoid picking up game audio."),70,477,1140,48,16,Color("c7cdc2"))

func settings(tab):
 if state!="settings":settings_origin=state
 state="settings"
 last_tab=tab
 panel(t("الإعدادات","Settings"),.9)
 for i in (5 if touch_mode else 6):
  btn([t("العرض","Display"),t("الرسوم","Graphics"),t("الصوت","Sound"),t("اللعب","Game"),t("الأداء","Performance"),t("الميكروفون","Microphone")][i],(193 if touch_mode else 103)+i*180,132,174,48,settings.bind(i),tab==i)
 var rez=[]
 for r in RES:rez.append(str(r.x)+" × "+str(r.y))
 var rows=[
 [["screen",t("وضع الشاشة","Display mode"),[t("نافذة","Window"),t("ملء الشاشة","Borderless"),t("ملء حصري","Exclusive")]],["res",t("دقّة النافذة / الوضع الحصري","Window / exclusive resolution"),rez],["scale",t("دقّة التصيير","Render scale"),50,100,5],["bright",t("السطوع","Brightness"),65,150,5],["limit",t("حدّ الإطارات","FPS cap"),["30","60","90","120","144","∞"]],["vsync",t("مزامنة رأسية","VSync")]],
 [["shadow",t("الظلال","Shadows"),[t("إيقاف","Off"),t("المصباح فقط","Flashlight"),t("عالية","High"),t("فائقة","Ultra")]],["aa",t("تنعيم الحواف","MSAA"),["—","2×","4×","8×"]],["normal",t("تضاريس السطوح","Normal maps")],["fog",t("الضباب","Fog")],["grain",t("حبيبات الفيلم","Film grain")],["dust",t("جزيئات الغبار","Dust")]],
 [["voice",t("الحوار","Voices"),0,100,5],["fx",t("المؤثرات","Effects"),0,100,5],["amb",t("المحيط","Ambience"),0,100,5],["sub",t("الترجمة","Subtitles")],["music",t("الموسيقى","Music"),0,100,5]],
 [["lang",t("لغة النص","Text language"),["العربية","English"]],["sens",t("حساسية الفأرة","Mouse sensitivity"),5,100,5],["fov",t("مجال الرؤية","Field of view"),55,95,5],["sway",t("اهتزاز الكاميرا","Camera motion"),0,100,10],["invert",t("عكس المحور الرأسي","Invert Y")],["shake",t("نبضات الهلوسة","Pulse effects")]],
 [["smart",t("دقّة ديناميكية","Adaptive resolution")],["target",t("الإطارات المستهدفة","Target FPS"),["30","45","60","90"]],["floor",t("أدنى دقة ديناميكية","Minimum scale"),50,90,5],["draw",t("مدى الرؤية","View distance"),["24 m","40 m","65 m"]],["meter",t("عداد الأداء","Performance HUD")],["haze",t("كثافة الضباب","Mist density"),[t("خفيف","Thin"),t("متوسط","Medium"),t("كثيف","Dense")]]],
 [["mic",t("السماح بسماع الميكروفون","Allow microphone")],["threshold",t("الحساسية بالديسيبل تحت الصفر","Sensitivity below 0 dB"),20,60,1]]
 ][tab]
 if touch_mode and tab==0:rows=rows.slice(2,5)
 if tab==1:rows.append(["detail",t("تفاصيل الشخصيات","Character detail"),[t("أساسية","Standard"),t("تلقائية","Auto"),t("فائقة عن قرب","Ultra close-up")]])
 if touch_mode and tab==3:rows[1][1]=t("حساسية اللمس","Touch sensitivity")
 for i in rows.size():
  var row=rows[i]
  var y=184+i*(49 if rows.size()>6 else 57)
  var val=opt[row[0]]
  if row.size()==2:row.append([t("إيقاف","Off"),t("تشغيل","On")])
  textlabel(menu,row[1],618,y,424,50,19,Color.WHITE,2)
  textlabel(menu,str(val) if row.size()>3 else row[2][val],304,y,225,50,19,GOLD)
  bind_explain(row,y)
 explain_settings(tab)
 if tab==1:
  btn(t("جهاز ضعيف","Low spec"),213,603,210,53,preset.bind(0))
  btn(t("جودة عالية","High quality"),854,603,210,53,preset.bind(1))
 btn(t("حفظ وعودة","Apply & back"),444,603,392,53,func():
  writefile("config",opt)
  apply_settings(true)
  back(),true)

func change(row,dir):
 var k=row[0]
 if row.size()>3:opt[k]=clampi(opt[k]+row[4]*dir,row[2],row[3])
 else:opt[k]=posmod(opt[k]+dir,row[2].size())
 apply_settings()
 settings(last_tab)
 option_help(k)

func info(a,b,length=4):
 notice.text=t(a,b)
 if touch_mode:
  notice.text=notice.text.replace(" أو بعجلة الفأرة","").replace(" أو بالعجلة","").replace("بعجلة الفأرة أو من الحقيبة","من الحقيبة").replace("with Tab or the wheel","from the bag")
 hint_time=length

func _exit_tree():
 if loading_role!="":
  var path="res://art/cast/"+loading_role+"_close.gltf"
  if ResourceLoader.load_threaded_get_status(path) in [ResourceLoader.THREAD_LOAD_IN_PROGRESS,ResourceLoader.THREAD_LOAD_LOADED]:
   ResourceLoader.load_threaded_get(path)
  loading_role=""
 near_library.clear()
 cast_slots.clear()
 # Detach imported meshes before releasing nested material overrides.
 for part in find_children("*","MeshInstance3D",true,false):
  if part.mesh is ArrayMesh:part.mesh=null
 stop_mic()
 for child in get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D:
   child.stop()
   child.stream=null

func _notification(what):
 if what==NOTIFICATION_WM_GO_BACK_REQUEST and is_instance_valid(pad):
  if state=="menu":get_tree().quit()
  elif closeup:pad.action("lower")
  else:
   var key=InputEventKey.new()
   key.pressed=true
   key.physical_keycode=KEY_ESCAPE
   _input(key)
 if what==NOTIFICATION_APPLICATION_PAUSED and is_instance_valid(pad):
  pad.cancel()
  if state=="play":pause_menu()
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and state=="play" and not replay_test:pause_menu()

func _physics_process(dt):
 if state!="play" or gaze or closeup or kick_age>=0 or pry_id!="" or loader.active or stalk in ["inside","caught","gone"]:return
 var move=Vector3.ZERO
 if Input.is_physical_key_pressed(KEY_W):move.z-=1
 if Input.is_physical_key_pressed(KEY_S):move.z+=1
 if Input.is_physical_key_pressed(KEY_A):move.x-=1
 if Input.is_physical_key_pressed(KEY_D):move.x+=1
 if touch_mode:move=V(pad.stick.x,0,pad.stick.y)
 if stamina<=.05:exhausted=true
 if stamina>1.3:exhausted=false
 crouch_want=pad.crouch if touch_mode else (Input.is_physical_key_pressed(KEY_CTRL) or Input.is_physical_key_pressed(KEY_C))
 var sprint=not crouch_want and (pad.sprint if touch_mode else Input.is_physical_key_pressed(KEY_SHIFT)) and not exhausted and move.length()>0
 stamina=clampf(stamina+dt*(-1 if sprint else .49),0,4)
 var fall_speed=player.velocity.y
 player.velocity=move.limit_length(1.).rotated(Vector3.UP,facing)*(4.15 if sprint else 1.28 if crouch_want else 2.45)
 player.velocity.y=-.23 if player.is_on_floor() else maxf(-16.,fall_speed-9.81*dt)
 player.move_and_slide()
 if story.has("sealed") and absf(player.position.y)<1. and absf(player.position.x)<1.48:player.position.z=minf(-9.51,player.position.z)
 if not stage and absf(player.position.x)<1.02:player.position.z=maxf(-8.63,player.position.z)
 walking=player.get_real_velocity().length()>.35
 if walking:
  var d=player.get_real_velocity().length()*dt
  stride+=d
  gait+=d*3.94
  if stride>(.70 if sprint else .79):
   if sprint:noise=.95
   step()
   stride=0

func once(key,at):
 if timer>=at and not events.has(key):
  events[key]=1
  return true
 return false

func shot(from,to,fov):
 cam.position=from
 cam.look_at(to)
 cam.fov=fov

var mouth=JSON.parse_string(FileAccess.get_file_as_string("res://mouth.json"))
var photo
var lamplight
var linen_mesh
var clocklight
var shade_mat
var rainfall
var face_refs={}

func pipe_run(p,a,b,r,mat):
 var n=piece("tube",p,(a+b)*.5,V(r*2,a.distance_to(b),r*2),mat)
 n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
 return n

func film_plane(p,at,dims):
 var n=add(p,MeshInstance3D.new(),at)
 n.mesh=component("screen")
 n.scale=V(dims.x,dims.y,1.)
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return n

func contact(pos,w,d,parent=self):
 if not shade_mat:
  shade_mat=ShaderMaterial.new()
  var sh=Shader.new()
  sh.code="""shader_type spatial;
 render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
 void fragment(){
 vec2 a=(UV-.5)*2.;
 float dist=dot(a,a);
 ALBEDO=vec3(.004,.003,.003);
 ALPHA=.62*pow(1.-smoothstep(.0,1.,dist),1.5);
 }"""
  shade_mat.shader=sh
 var m=film_plane(parent,pos+Vector3.UP*.011,Vector2(w,d))
 m.rotation.x=-PI/2
 m.material_override=shade_mat

 return m

func photo_frame(pos,rot,s=1.0,with_photo=true):
 var n=add(self,Node3D.new(),pos)
 n.rotation=rot
 n.scale=Vector3.ONE*s
 var edge=material("brown_planks_03",Color("674023"),.46)
 var brass=material("rusty_metal_02",Color("e4b46f"),.26)
 piece("runner",n,Vector3.ZERO,V(.43,.31,.039),edge)
 piece("card",n,V(0,0,.019),V(.394,.271,.002),material("grey_plaster",Color("e8dac0"),.4))

 if with_photo:
  var card=film_plane(n,V(0,0,.022),Vector2(.366,.244))

  var mat=StandardMaterial3D.new()
  mat.albedo_texture=preload("res://art/childrens_hospital.jpg")
  mat.uv1_scale=V(.268,.357,1.)
  mat.uv1_offset=V(.504,.34,0)
  mat.albedo_color=Color("beb5af")
  mat.emission_enabled=true
  mat.emission_texture=mat.albedo_texture
  mat.emission=Color("fce2bc")
  mat.emission_energy_multiplier=.18
  mat.roughness=.38
  mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
  card.material_override=mat
 else:piece("card",n,V(0,0,.022),V(.366,.244,.004),material("brown_leather",Color("4f3f32")))
 return n

func casing(p,x,y,z,w,h,mat):
 piece("runner",p,V(x,y,z),V(w,h,.026),mat)

func lantern(p,pos):
 furnishing("desk_lamp1",pos,.28,.59,p,false)

 var l=light(pos+Vector3.UP*.43,Color("ffb365"),1.08,4.55,true,p)
 return l

func furnish():
 var walnut=material("brown_planks_03",Color("775745"),1.5)
 var trim=material("wood_floor",Color("aa8769"),1.1)
 var metal=material("rusty_metal_02",Color("d4b377"),.6)
 for i in [-1,1]:
  for y in [.092,.97,1.02,3.12]:
   piece("moulding",self,V(i*2.15,y,HOME+.164),V(2.46,.064,.089),trim)
  piece("panel",self,V(i*2.15,.502,HOME+.134),V(2.47,.94,.045),walnut)
  for x in [1.32,2.14,2.96]:casing(self,i*x,.52,HOME+.17,.715,.703,trim)
  for y in [.09,1.0,3.14]:
   piece("moulding",self,V(i*3.23,y,HOME+2.99),V(.12,.078,5.92),trim)
 for i in [-1,1]:
  for z in [HOME+1.12,HOME-1.42]:
   contact(V(2.64*i,0,z),2,3)
 for i in 4:
  model("book_encyclopedia_set_01",V(-2.87,.08+i*.392,HOME+1.95),PI/2,.98)
 model("vintage_grandfather_clock_01",V(2.6,.01,HOME+.45),-.15,.97)
 model("vintage_suitcase",V(2.1,0,HOME+3.69),-.51,.9)
 model("vintage_wooden_drawer_01",V(-1.86,0,HOME+.586),0,.87)
 model("antique_ceramic_vase_01",V(-2.31,.951,HOME+.69),-.35,.73)
 photo=photo_frame(V(-1.79,1.105,HOME+.84),V(-.13,-.13,0))
 model("binder_notebook",V(-1.47,.953,HOME+.83),.35,.76)
 lamplight=lantern(self,V(-1.32,.951,HOME+.524))
 model("hanging_picture_frame_01",V(-1.94,1.99,HOME+.17),0,1.24)
 model("hanging_picture_frame_01",V(1.76,1.95,HOME+.17),0,1.06)
 light(V(.08,2.4,HOME+3.46),Color("edc793"),.59,4.4)
 light(V(2.22,2.6,HOME+1.05),Color("ffb480"),.84,2.9,true)
 piece("rug",self,V(-.25,.007,HOME+3.57),V(3.43,.012,2.36),material("dirty_carpet",Color("986552"),1.72))

 piece("rug",self,V(-1.3,.012,HOME-1.25),V(2.35,.018,1.45),material("dirty_carpet",Color("7a6852"),2.35))
 model("vintage_video_camera",V(-.46,.55,HOME-4.29),.9,.87)
 model("vintage_wooden_drawer_01",V(1.25,0,HOME-5.31),0,1)
 model("vintage_electric_kettle",V(1.8,1.1,HOME-5.36))
 model("book_encyclopedia_set_01",V(.68,1.1,HOME-5.25),0)

 var shaft=add(self,SpotLight3D.new(),V(-3.17,2.69,HOME-2.98))
 shaft.light_color=Color("acc8e0")
 shaft.light_energy=.73
 shaft.spot_range=6
 shaft.spot_angle=41
 shaft.look_at(V(-1.2,.72,HOME-4.34))
 lights.append(shaft)

 contact(V(-1.43,0,HOME-3.85),2.7,4.1)
 contact(V(-1.77,0,HOME+.71),3,1.6)
 contact(V(1.47,0,HOME+1.57),1.34,.83)
 contact(V(0,0,HOME+2.07),1.26,.84)

 for ch in [son,mom]:
  var mesh=ch.find_children("*","MeshInstance3D",true,false)[0]
  face_refs[ch]=[mesh,ch.find_children("*","Skeleton3D",true,false)[0]]
  if replay_test:print("Face morphs ",mesh.get_blend_shape_count())

func bend(rig,id,v):
 var k=rig.find_bone(id)
 if k>=0:rig.set_bone_pose_rotation(k,Quaternion.from_euler(v)*rig.get_bone_pose_rotation(k))

func expression(who,s,talking,look,turn):
 var mesh=face_refs[who][0]
 var rig=face_refs[who][1]
 var blink=fmod(s+.18*sin(s*.39),3.91)
 var speaking=voice.playing and sub_id in talking
 var weight=0.0
 if speaking:
  var clip=mouth.get("en"+str(sub_id),[])
  if clip.size()>0:weight=clip[clampi(int(voice.get_playback_position()*30),0,clip.size()-1)]
 if mesh.get_blend_shape_count()>=3:
  mesh.set_blend_shape_value(0,1-smoothstep(.02,.115,abs(blink-2.52)))
  mesh.set_blend_shape_value(1,weight*.92)
  if mesh.get_blend_shape_count()>=5:
   mesh.set_blend_shape_value(3,weight*(.5+.46*sin(s*21.6)))
   mesh.set_blend_shape_value(4,(.45 if who==mom else .18)*(.6+.32*sin(s*2.83))+weight*.12)
  mesh.set_blend_shape_value(2,.3+.11*sin(s*3)+.49*weight)
 bend(rig,"head",V(look+.018*sin(s*1.72)+weight*.04,turn,.026*sin(s*1.28)))
 bend(rig,"chest",V(.013*sin(s*2.26),turn*.23,.013*cos(s*1.15)))
 if who==mom:
  var gesture=smoothstep(2.69,3.8,s)*(1.-smoothstep(4.14,5.26,s))
  bend(rig,"r-shoulder",V(-.07-.22*gesture,.054,.084+.065*gesture))
  bend(rig,"l-shoulder",V(.047,-.075,-.067))
  bend(rig,"r-elbow",V(-.191-.031*sin(s*1.41)-.39*gesture,-.17*gesture,.062))
  bend(rig,"r-hand",V(.058*gesture,.034*gesture,.08*gesture))
  bend(rig,"l-hand",V(.024,.017*sin(s),.038))
  bend(rig,"l-elbow",V(-.092,0,0))
 else:
  bend(rig,"r-shoulder",V(-.05,.05,.077))
  var gest=smoothstep(.7,1.6,s)*(1-smoothstep(3.7,5.15,s))
  bend(rig,"l-elbow",V(-.33*gest,0,0))

func reach_knob_at(clock_t):
 var strength=smoothstep(2.3,3.04,clock_t)*(1-smoothstep(4.31,4.83,clock_t))
 reach_point(face_refs[son][1],"l-",home_door.to_global(V(1.205,1.139,-.223)),strength)

func reach_point(rig,arm,point,blend):
 var shoulder=rig.find_bone(arm+"shoulder")
 var elbow=rig.find_bone(arm+"elbow")
 var wrist=rig.find_bone(arm+"hand")
 if min(shoulder,elbow,wrist)<0:return
 var target=rig.to_local(point)
 var root=rig.get_bone_global_pose(shoulder).origin
 var hand_now=rig.get_bone_global_pose(wrist).origin
 var elbow_now=rig.get_bone_global_pose(elbow).origin
 var u=root.distance_to(elbow_now)
 var v=hand_now.distance_to(elbow_now)
 var desired=hand_now.lerp(target,blend)
 var line=(desired-root).normalized()
 var dist=clampf(root.distance_to(desired),abs(u-v)+.003,u+v-.002)
 var side=Vector3.DOWN.slide(line).normalized()
 var along=(u*u-v*v+dist*dist)/(2*dist)
 var joint=root+line*along+side*sqrt(maxf(0,u*u-along*along))
 for pair in [[shoulder,elbow,joint],[elbow,wrist,root+line*dist]]:
  var transform_now=rig.get_bone_global_pose(pair[0])
  var forward=(rig.get_bone_global_pose(pair[1]).origin-transform_now.origin).normalized()
  var aim=Quaternion(forward,(pair[2]-transform_now.origin).normalized())
  transform_now.basis=Basis(Quaternion.IDENTITY.slerp(aim,blend))*transform_now.basis
  rig.set_bone_global_pose(pair[0],transform_now)

func play(dt):
 if kick_age>=0:
  strike_tick(dt)
  return
 reveal=move_toward(reveal,1.0,dt*.19) if stage>0 else 0
 var amount=opt.sway*.01
 var bob=(sin(gait*2)*.034 if walking else 0.0)+sin(time*1.83)*.011
 crouch=move_toward(crouch,1. if crouch_want else 0.,dt*3.13)
 cam.position=player.position+V(0,1.6-.81*smoothstep(0,1,crouch)+bob*amount,0)
 cam.rotation=V(pitch,facing,amount*.006*sin(gait))
 cam.fov=opt.fov-(23.+1.2*sin(time*2.1))*hallucination if opt.shake else opt.fov
 lag=lag.lerp(Vector2.ZERO,min(1,dt*9))
 spot.rotation=V(lag.y*.0011,lag.x*.0011,0)
 veil.color=Color(0,0,0,move_toward(veil.color.a,0,dt*.56))
 mission_tick(dt)

func _process(dt):
 if not is_instance_valid(voice):return
 time+=dt
 systems(dt)
 var active=state in ["play","door","intro","ending","caught_scene"]
 post.material.set_shader_parameter("defocus",.88 if state in ["menu","hint","credits","rights","settings","slots"] else 0.)
 var title=state in ["menu","credits","rights"] or (state in ["slots","settings"] and settings_origin=="menu")
 voice.stream_paused=not active and state!="choice"
 if state=="choice":speak(dt)

 ambience_tick(dt)
 if active:
  timer+=dt
  hint_time-=dt
  cooldown-=dt
  speak(dt)
  match state:
   "intro":intro()
   "door":door_scene()
   "play":play(dt)
   "ending":ending()
   "caught_scene":caught_tick()
 if title:
  shot(V(-1.17+.08*sin(time*.27),1.37,3.78),V(1.28,1.34,-3.72),51)
  pose(stranger,"Rest",0)
 cctv_tick(dt)
 var in_house=cam.position.z>25
 post.material.set_shader_parameter("interior",1.0 if in_house else 0.0)
 post.material.set_shader_parameter("lens",1.0 if opt.shadow>=2 else 0.0)
 rainfall.volume_db=linear_to_db(opt.amb*.01)+(-17 if in_house else -80)

 var fps=state in ["play","door","hint"]
 city_tick(dt,not title and not in_house and cam.position.z< -8.97)
 var active_mask=1 if in_house else 0
 if not in_house:active_mask=2 if title else (130|512|(256 if city_on else 0))
 var past_airlock=story.has("sealed") and state=="play" and doors.start.phase==0. and cam.position.z< -10.97
 var visible_layers=active_mask & ~2 if past_airlock else active_mask
 if state=="play" and stage and cam.position.z> -8.72 and doors.start.phase==0. and not story.has("entered"):
  visible_layers=2
 cam.cull_mask=visible_layers | (4096 if visible_layers&128 else 0) | (1024 if state=="play" else 0)
 detail_tick(dt)
 if is_instance_valid(burn_rig):mortuary_motion()
 spot.light_cull_mask=active_mask
 fill.light_cull_mask=active_mask
 for d in dust:
  d.visible=bool(opt.dust) and (d.position-cam.position).length()<20 and not in_house
  d.emitting=d.visible
 visibility_update(dt)
 var dark=(1.-reveal)*.37 if not in_house else 0.
 if not stage and not owns_light() and not title and not in_house:dark=.31
 env.ambient_light_energy=.185 if in_house else lerpf(.123,.025,dark)
 env.fog_enabled=opt.fog==1
 env.fog_density=.006 if in_house else ([.006,.012,.020][opt.haze] if not title else .023)+dark*.083
 env.fog_sky_affect=.55
 env.fog_light_energy=.22 if in_house else .32-dark*.284
 stage_lamp.light_energy=1.15+32.*smoothstep(.0,.47,portals[0].rotation.y) if not stage or title else 1.15
 doorway_spill()
 for i in bulbs.size():
  var b=bulbs[i]
  var on=i<3 and aligned(i)
  b.light_energy=reveal*(2.1 if i<3 else 2.35)
  if i<3:b.light_color=COLD if on else WARM
 uv_beam.visible=fps and held_id()=="uv" and uv_on and not closeup
 update_ink()
 spot.visible=fps and flashlight and owns_light() and held_id()!="uv"
 spot.light_energy=1.92 if not closeup else .24

 fill.visible=fps
 hand_tick(dt)
 if closeup or pry_id!="" or kick_age>=0:hand.visible=false
 palm_fill.omni_range=1.99 if kick_age>=0 else .93
 if kick_age>=0:
  palm_fill.visible=true
  palm_fill.light_energy=.24
 post.material.set_shader_parameter("vision",hallucination if opt.shake and state=="play" else 0.)
 post.material.set_shader_parameter("fear",minf(.86,scare+flash_fx) if opt.shake else 0.0)
 for r in letter:r.visible=active and state!="play"
 notice.visible=state=="play" and hint_time>0 and not closeup
 prompt.visible=state=="play" and pry_id==""
 if closeup:prompt.text=t("E    إعادة الورقة","E    Put away");prompt.position=Vector2(12.,get_viewport().get_visible_rect().size.y*.52);prompt.size.x=251
 else:prompt.position=(get_viewport().get_visible_rect().size-Vector2(1280,720))*.5+Vector2(240,515 if focus.begins_with("tv") else 406);prompt.size.x=800
 dot.visible=state=="play" and not closeup and pry_id=="" and kick_age<0
 guide.follow(self,dt)
 objective.visible=state in ["play","intro"] and not closeup and kick_age<0
 objective.text=t("تخطّي     Space","Skip     Space") if state=="intro" else task()
 subtitles.visible=active and state!="caught_scene"
 gaze_warning.visible=gaze and state=="play"
 if gaze_warning.visible:
  prompt.visible=false
  gaze_warning.text=t("أبعد نظرك","LOOK AWAY")
 if touch_mode:
  pad.sync()
  if state=="intro":objective.visible=false
  if closeup:prompt.visible=false
  if state=="play":
   var dims=get_viewport().get_visible_rect().size
   subtitles.position=Vector2((dims.x-730)*.5,dims.y-170)
   subtitles.size.x=730
   subtitles.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  else:
   subtitles.position=(get_viewport().get_visible_rect().size-Vector2(1280,720))*.5+Vector2(20,557)
   subtitles.size.x=1240
 air.volume_db=linear_to_db(opt.fx*.01)+(-29+scare*12+(4-stamina)*1.75 if fps else -75)

func preset(high):
 opt.detail=2 if high else 0
 opt.scale=100 if high else 75
 opt.draw=1 if high else 0
 opt.smart=0
 opt.floor=70 if high else 55
 opt.target=2 if high else 0
 opt.shadow=2 if high else 0
 opt.aa=1 if high else 0
 opt.normal=high
 opt.grain=high
 opt.dust=high
 opt.fog=high
 opt.limit=1 if high else 0
 apply_settings()
 settings(1)

func dial():
 var center=V(-.34,.653,HOME-4.46)
 var mount=add(self,Node3D.new(),center)
 mount.rotation.y=.745
 second_hand=add(mount,Node3D.new(),V(0,0,.078))
 piece("needle",second_hand,V(0,.031,0),V(.003,.084,.001),material("",RED))

func doorway_spill():
 var effect=post.material
 var leaf=portals[0]
 if state not in ["play","door"] or stage or leaf.rotation.y<.03 or cam.position.z< -8.67 or cam.is_position_behind(V(.4,1.2,-9)):
  effect.set_shader_parameter("spill",0.)
  return
 var pts=PackedVector2Array()
 var dims=get_viewport().get_visible_rect().size
 for corner in [leaf.to_global(V(1.43,2.54,0)),V(.716,2.54,-8.97),V(.716,.012,-8.97),leaf.to_global(V(1.43,.012,0))]:
  if cam.is_position_behind(corner):
   effect.set_shader_parameter("spill",0.)
   return
  pts.append(cam.unproject_position(corner)/dims)
 effect.set_shader_parameter("portal",pts)
 effect.set_shader_parameter("spill",smoothstep(.0,.32,leaf.rotation.y)*smoothstep(0.,.012,pts[1].x-pts[0].x))

func waiting_detail():
 var m=material("rusty_metal_02",Color("50453c"),.75)
 for dir in [-1,1]:
  for i in 4:
   var x=(2.76+i*1.58)*dir
   model("hanging_picture_frame_01",V(x,2.67,-8.818),0,1.28)
   piece("card",self,V(x,2.67,-8.773),V(.657,1.0,.019),material("brown_leather",Color("43413d"),.87))
   var plate=str(17+i+int(dir<0)*4)
   sign3(V(x,2.72,-8.75),plate,plate,0,.0054,Color("9d998e"))
  for x in [4.1,7.88]:
   pipe_run(self,V(dir*x,0,-8.41),V(dir*x,5.78,-8.41),.069,m)

  if dir==-1:model("security_camera_01",V(dir*1.63,3.25,-8.64),-dir*.8)
  for z in [-6,-1,5,11]:
   model("industrial_wall_lamp",V(dir*9.29,1.98,z),-dir*PI/2)
   lower_lights.append(light(V(dir*8.59,2.09,z),Color("ffb57d"),.74,4.96))
 for i in 3:
  var pos=seats[i].position
  contact(Vector3.ZERO,1.48,1.5,seats[i])

 for i in 6:
  var p=V((1 if i%2 else -1)*(2.1+.14*i),0,4.2+1.31*i)
  var seat=model("dining_chair_02",p,PI-.39+i*.18)
  solid(self,V(.47,.95,.56),p+Vector3.UP*.5)
  gallery.append(seat)
 for i in 4:
  model("cardboard_box_01",V(7.99,.017,-7.55+i*.749),i*.25)
 for i in 3:
  var p=V(2.42,3.16+i*.68,-8.62)
  pipe_run(self,p,p+V(5.5,0,0),.041,m)

func sample_curve(clip,sec):
 var c=curves[clip]
 var f=clampf(sec*30.0,0,c.size()-1)
 var index=int(f)
 var p=c[index].duplicate()
 for i in p.size():p[i]=lerpf(c[index][i],c[mini(index+1,c.size()-1)][i],f-index)
 return p

func sequence_voice(ids):
 for k in ids:say(k)

func mixed_walk(obj,a,b,path):
 var rig=face_refs[obj][1]
 pose(obj,"Rest",fmod(time,2.8))
 var prev_pose=[]
 for k in rig.get_bone_count():prev_pose.append(rig.get_bone_pose(k))
 pose(obj,"Walk",a)
 var hip=rig.find_bone("hip")
 var h=rig.get_bone_pose_position(hip)
 h.z=0
 h.x*=.57
 rig.set_bone_pose_position(hip,h)
 for k in rig.get_bone_count():rig.set_bone_pose(k,prev_pose[k].interpolate_with(rig.get_bone_pose(k),b))
 obj.position=path

func intro():
 var s=timer
 var span=8.91
 var u=s-span
 var beat0=2.42
 var beat1=4.52
 var beat2=5.56
 if once("pic",.48):say(19)
 if once("answer",beat0):say(20)
 if once("g",beat1):say(0)
 if once("r",beat2):say(1)
 if once("s",span-1.42):say(2)
 if once("light",span+2.2):say(128)
 var wave=sample_curve("Goodnight",s-beat2+.5)
 pose(mom,"Rest",fmod(s*.76,2.8))
 mom.rotation.y=-1.24-.95*smoothstep(-.4,2.6,u)
 mom.position.x=1.47+wave[0]
 expression(mom,s+.43,[1,20,128],.16*(1-smoothstep(1.7,3.8,s))+wave[7],-.08+.09*sin(s*.45))
 var rig=face_refs[son][1]
 var a=clampf(u*.934,0,2.52)
 var pos=V(0,0,HOME+2.07)
 son.rotation=V(0,1.85+1.29159*smoothstep(-.91,.34,u),0)
 son.scale=Vector3.ONE*1.015
 son.visible=true
 sleeper.visible=false
 linen_mesh.position.y=-.224
 linen_mesh.scale.z=.22
 linen_mesh.position.z=HOME-2.668
 pull_handle(home_door,smoothstep(2.92,3.21,u)*(1.-smoothstep(4.29,4.59,u)))
 home_door.rotation.y=1.31*(1-smoothstep(3.13,4.35,u))
 if u<-.6:
  son.position=pos
  pose(son,"Rest",fmod(s*.83,2.8))
  expression(son,s,[0,2,19],.18*(1-smoothstep(2.4,3.3,s)),.18*(1-smoothstep(2.7,4.5,s))+.24*smoothstep(-1.72,-.3,u))
 elif u<4.96:
  pos.z-=a*1.335
  var turn=smoothstep(3.12,4.35,u)
  pos.x=-.24*smoothstep(1.55,2.88,u)+.42*turn
  pos.z+=.52*turn
  mixed_walk(son,a,smoothstep(-.60,.14,u)*(1-smoothstep(2.35,2.89,u)),pos)
  son.rotation.y+=2.13*smoothstep(1.84,3.07,u)+1.08*turn
  bend(rig,"head",V(.16,-.21+.53*smoothstep(1.65,2.24,u),0))
  var lift=smoothstep(1.53,2.76,u)*(1-smoothstep(4.31,4.85,u))
  bend(rig,"l-shoulder",V(-.50*lift,0,-.24*lift))
  bend(rig,"l-elbow",V(-.61*lift,0,0))
  if u>2.3 and u<4.83:reach_knob_at(u)
 elif u<8.23:
  var prog=smoothstep(4.96,5.51,u)
  var w=clampf((u-5.31)*.991,0,2.55)
  var fraction=w/2.55
  var start=V(.18,0,HOME-.774)
  var goal=V(-.62,0,HOME-3.68)
  mixed_walk(son,w,smoothstep(4.98,5.56,u)*(1-smoothstep(7.5,8.15,u)),start.lerp(goal,fraction))
  son.rotation.y=lerpf(6.35159,PI+.261,prog)-1.832*smoothstep(7.39,8.23,u)
  bend(rig,"head",V(.17+.023*sin(w*5.),-.12-.13*fraction,0))
  bend(rig,"chest",V(.038*prog,.083*sin(PI*prog),.012*sin(w*5.)))
 else:
  var b=sample_curve("Sit",u-8.23)
  pose(son,"Rest",fmod(s,2.8))
  son.position=V(-.62+b[0],.947+b[1],HOME-3.68+b[10])
  rig.set_bone_pose_position(rig.find_bone("hip"),Vector3.ZERO)
  son.rotation=V(b[3],b[2],0)
  bend(rig,"chest",V(b[4],b[12],0))
  for side in ["l-","r-"]:
   bend(rig,side+"upper-leg",V(b[5],0,0))
   bend(rig,side+"knee",V(b[6],0,0))
   bend(rig,side+"shoulder",V(b[8],0,.15 if side=="l-" else -.15))
   bend(rig,side+"elbow",V(b[11] if side=="l-" else b[9],0,0))
  bend(rig,"head",V(b[7],.08,0))
  var cover=smoothstep(11.45,12.95,u)
  linen_mesh.scale.z=.22+.78*cover
  linen_mesh.position.z=HOME-2.668-1.648*cover
  linen_mesh.position.y=-.117*(1-cover)+.004*sin(s*1.69)
  if u>12.76:
   son.visible=false
   sleeper.visible=true
   pose(sleeper,"Rest",fmod(s*.69,2.8))
 for k in 5:
  if once("foot"+str(k),span+(.175+k*.55)/.934):step(son.position)
  if once("bed"+str(k),span+5.31+(.175+k*.55)/.991):step(son.position)
 if once("shut",span+4.14):audio("shut",-8,false,.92)
 if once("catch",span+4.29):audio("click",-8,false,.82)
 if once("insomnia",span+10.73):say(21)
 if once("switch",span+13.54):audio("click",-8,false,1.4)
 clocklight.light_energy=.17*(1-smoothstep(13.54,13.7,u))
 if s<beat0:
  shot(V(-1.56-.024*s,1.25-.008*s,HOME+1.58-.016*s),V(-1.79,1.113,HOME+.84),28)
 elif s<beat1:
  shot(V(-2.73+.043*s,1.53,HOME+4.31),V(.83,1.36,HOME+1.74),31)
 elif s<beat2:
  shot(V(2.24-.03*(s-beat1),1.74,HOME+2.62),V(.17,1.71,HOME+2.02),21)
 elif u<-.56:
  shot(V(-.67+.036*(s-beat2),1.58,HOME+1.31+.041*(s-beat2)),V(1.16,1.489,HOME+1.54),22)
 elif u<2.1:
  shot(V(-2.83+.08*u,1.30+.024*u,HOME+3.07),V(0,.95,HOME+1.81-a*.89),45)
 elif u<3.32:
  shot(V(1.64,1.49,HOME-2.92),V(-.23,1.21,HOME-1.10),43)
 elif u<4.92:
  shot(V(1.68,1.34,HOME-.33),V(.14,1.19,HOME-.78),34)
 elif u<8:
  shot(V(-2.84+.04*u,1.49,HOME-1.22),son.position+V(0,.91,0),51)
 elif u<11.63:
  shot(V(1.64+.07*(u-8),1.53,HOME-2.03),V(-.99,1.25-.24*smoothstep(9.7,11.44,u),HOME-3.75),37)
 elif u<14.24:
  shot(V(.29,1.14,HOME-3.71-.034*(u-11)),V(-.335,.66,HOME-4.48),21)
 else:
  shot(V(-.39-.04*(u-14),1.97+.019*(u-14),HOME-3.95-.067*(u-14)),V(-1.39,.94,HOME-4.52),36)
 veil.color.a=maxf(1-smoothstep(.04,.64,s),smoothstep(17,19.5,u))
 if u>19.95:wake()

func door_normal(n):return atan2(n.x,n.z)

func edge_size(n,w,h,d):return V(abs(n.z)*w+abs(n.x)*d,h,abs(n.x)*w+abs(n.z)*d)

func handle_small(parent,at,length):
 piece("pull",parent,at-V(0,0,.025),V(length,.036,.105),brushed)

func radiograph(obj,at):
 piece("lightbox",obj,at,V(1.22,1.088,.123),steel3)
 for side in [-1,1]:
  var center=at+V(.287*side,0,.069)
  var film=film_plane(obj,center,Vector2(.557,.935))
  film.material_override=negative_material(side>0)

func negative_material(reverse):
 var m=StandardMaterial3D.new()
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.albedo_texture=preload("res://art/00000001_000.png") if reverse else preload("res://art/00027426_000.png")
 m.albedo_color=Color("99d9e7")
 return m

# The source libraries use both metres and centimetres and have different pivots.
# Fit the collision footprint to the imported bounds in floor coordinates.
func furnishing(id,p,yaw,h,parent=self,collide=true):
 var path="res://art/supply/"+id+".glb"
 if not ResourceLoader.exists(path):path="res://art/"+id+"/"+id+".gltf"
 if not packed_models.has(path):packed_models[path]=load(path)
 var pivot=add(parent,Node3D.new(),p)
 pivot.set_meta("prop",id)
 var scene=add(pivot,packed_models[path].instantiate())
 var bounds=AABB()
 for mesh in scene.find_children("*","MeshInstance3D",true,false):
  if id=="fire_hydrant" and not "_aged" in str(mesh.name)+str(mesh.get_parent().name):
   mesh.visible=false
   continue
  if path.ends_with(".glb"):
   for index in mesh.mesh.get_surface_count():
    var base=mesh.get_active_material(index)
    if not base:continue
    var m=base.duplicate()
    var tone=Color("959c98") if parent!=exterior else Color("697687")
    if parent==exterior and base.resource_name in ["Body","Roof","Paint","Carpaint"]:
     tone=[Color("405265"),Color("868b85"),Color("6b3430"),Color("474d4d")][absi(roundi(p.z+p.x))%4]
    if "Lights" in base.resource_name:
     m.emission_enabled=true
     m.emission=Color("cd3925") if "Rear" in base.resource_name else Color("fee6b8")
     m.emission_energy_multiplier=1.44
    if id in ["dryer_machine","clothes_washing_machine","electric_water_heater_big"]:tone=Color("586461")
    m.albedo_color*=tone
    m.metallic_specular=.18
    m.roughness=clampf(m.roughness,.39,.87)
    mesh.set_surface_override_material(index,m)
  var part=(pivot.global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
  bounds=part if not bounds.has_volume() else bounds.merge(part)
  if parent==exterior:mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var ratio=h/bounds.size.y
 if id in ["suv2","van","carSegmentB"]:
  contact(Vector3.ZERO,bounds.size.x*ratio*1.41,bounds.size.z*ratio*1.28,pivot)
 scene.scale*=ratio
 scene.position-=(bounds.get_center()-Vector3.UP*bounds.size.y*.5)*ratio
 pivot.rotation.y=yaw
 if collide:solid(pivot,bounds.size*ratio,Vector3.UP*h*.5)
 if parent==self:world_items.append(pivot)
 return pivot

func cart(obj,i):
 furnishing("hospital-table-on-wheels",Vector3.ZERO,0,1.02,obj)
 if i==1:
  furnishing("folded_clothes",V(0,1.022,0),.1,.147,obj,false)
 else:
  for k in 3:furnishing("medicoscopia_bottle2",V(-.32+k*.143,1.023,-.113),k,.19-.022*k,obj,false)
  model("binder_notebook",V(.22,1.025,.075),.27,.75,obj)

var glazing=[]
var panorama
var city_time=0.
var city_on=false
var vehicles=[]
var lights_out=[]

func make_exit():
 # Airlock facing the road. Only the player can operate the panic bar.
 for s in [-1,1]:
  var x=s*2.186
  piece("wall",self,V(x,1.74,-32.93),V(1.63,3.54,.18),steel3,true)
  piece("moulding",self,V(s*1.319,1.5,-32.87),V(.11,3.01,.196),brushed)
  var panel3=mobile(add(self,Node3D.new(),V(s*.631,1.41,-33.239)))
  city_exit.append(panel3)
  piece("runner",panel3,Vector3.ZERO,V(1.245,2.77,.093),brushed)
  piece("pull",panel3,V(0,-.327,.098),V(1.15,.087,.13),brass3)
  var glass=film_plane(panel3,V(0,0,-.037),Vector2(1.204,2.68))

  glass.material_override=pane
  glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 piece("wall",self,V(0,3.23,-32.91),V(2.84,.858,.211),steel3,true)
 plaque(V(0,3.046,-32.773),0,"رصيف الإسعاف","Ambulance bay",1.77)
 solid(self,V(2.8,2.92,.133),V(0,1.468,-32.91))
 register("release",self,V(0,1.121,-32.745),"ادفع شريط الخروج","Push exit bar",2.63)
 for j in 3:
  var p=V(2.35,0,-27.51-j*1.18)
  model("modern_arm_chair_01",p,-PI/2)
  solid(self,V(.89,.88,1.),p+Vector3.UP*.44)
 model("wheelchair_01",V(-1.75,0,-31.25),.67)
 solid(self,V(1.,.92,1.04),V(-1.75,.46,-31.25))
 model("vintage_suitcase",V(-1.22,.018,-29.88),.37)
 farewell=mobile(add(self,Node3D.new(),V(-1.91,0,-28.3)))
 var figure=actor("mother",Vector3.ZERO,0)
 figure.reparent(farewell)
 figure.position=Vector3.ZERO
 farewell.rotation.y=1.27
 farewell.visible=false
 glazing.append([V(0,1.45,-32.75),V(2.34,0,0)])
 for j in 2:
  pipe_run(self,V(-2.87,.036,-30.+j*.18),V(-2.87,3.42,-30.+j*.18),.044,brass3)
 piece("rug",self,V(0,.01,-31.23),V(2.63,.02,1.06),dark3)

func night_site():
 exterior=add(self,Node3D.new())
 panorama=Sky.new()
 panorama.sky_material=ShaderMaterial.new()
 panorama.sky_material.shader=preload("res://art/skyline.gdshader")
 panorama.sky_material.set_shader_parameter("city",preload("res://art/city.jpg"))
 env.sky=panorama
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED

 # Riverfront loading bay. The street stops at the building foundation so it
 # cannot cross the stair shaft, service rooms or the bedroom set.
 var road=material("worn_asphalt",Color("748399"),5.4,.039)
 var walk=material("concrete_pavement_02",Color("738393"),2.8,.051)
 for s in [-1,1]:
  piece("road",exterior,V(s*48,-.41,-6),V(59.6,.30,64),road)
  piece("sidewalk",exterior,V(s*21.2,-.18,-6),V(6,.36,64),walk)
  piece("sidewalk",exterior,V(s*34,-.18,-6),V(4,.36,64),walk)
  for z in [-28,-16,-4,8]:
   street_prop("street_lamp_01",V(23.61*s,0,z),s*PI/2,4.52)
   light(V(24.22*s,3.54,z),WARM,3.2,9.5).set_meta("street",true)
   street_prop("shrub_02",V(33.64*s,0,z-2.6),PI/2,2.1)
   street_prop("modular_chainlink_fence",V(35.62*s,0,z),PI/2,2.06)
  for i in 4:
   street_prop(["van","suv2","carSegmentB","suv2"][i],V(25.44*s,-.26,-31.6+7.82*i),0 if s==1 else PI,[2.42,1.73,1.43,1.67][i])
  street_prop("painted_wooden_bench",V(21.86*s,0,-13.21),PI/2*s,1.)
  street_prop("metal_trash_can",V(21.65*s,0,-10.65),-.2,.91)
  street_prop("fire_hydrant",V(23.33*s,0,-20.),0,.78)
  street_prop("shrub_02",V(20.04*s,0,-18.),PI/2,1.29)
  street_prop("concrete_road_barrier_02",V(23.68*s,0,-24.12),PI/2,1.04)
 piece("road",exterior,V(0,-.41,-55),V(156,.3,34),road)
 piece("sidewalk",exterior,V(0,-.18,-40.86),V(48.4,.36,5.72),walk)
 piece("sidewalk",exterior,V(0,-.18,-55),V(87,.36,4.),walk)
 piece("sidewalk",exterior,V(0,-.045,-35.50),V(36.4,.09,5.00),walk)
 piece("sidewalk",exterior,V(0,-.055,-29.03),V(36.4,.09,7.94),walk)
 for i in 7:
  var x=-21+7*i
  street_prop("modular_chainlink_fence",V(x,0,-56.5),0,2.18)
  street_prop("shrub_02",V(x+1.32,0,-54.39),PI*(i%2),1.72+.24*(i%3))
 for x in [-18.31,-8.22,4.62,16.33]:
  street_prop("street_lamp_01",V(x,0,-42.98),PI,5.11)
  light(V(x,4.16,-43.9),WARM,4.,10.).set_meta("street",true)
 street_prop("van",V(-6.41,-.26,-45.14),PI/2,2.58)
 street_prop("carSegmentB",V(8.15,-.26,-45.14),PI/2,1.46)
 street_prop("painted_wooden_bench",V(-3.2,0,-40.12),PI,1.)
 street_prop("concrete_road_barrier_02",V(3.2,0,-42),.11,.94)
 street_prop("trashbag",V(4.44,0,-41.6),.21,.61)
 street_prop("industrial_storage_cart",V(2.2,0,-37.32),.15,1.29)
 street_prop("fire_hydrant",V(-1.28,0,-43.21),0,.87)
 light(V(0,3.3,-36),COLD,2.43,7.9).set_meta("street",true)
 for i in 4:
  var car=street_prop(["carSegmentB","suv2","van","carSegmentB"][i],Vector3.ZERO,0,[1.39,1.72,2.47,1.43][i])
  vehicles.append(mobile(car))

func street_prop(id,point,yaw,h):
 return furnishing(id,point,yaw,h,exterior,false)

func city_tick(dt,allowed):
 # The backdrop follows the camera. Near street objects have parallax. Keep the
 # sky out of the interior camera pass whenever all window portals are behind it.
 city_on=false
 if allowed and not scheduler.aperture_changed(cam):city_on=scheduler.aperture_visible
 elif allowed:
  var planes=cam.get_frustum()
  for pane in glazing:
   var delta=pane[0]-cam.position
   if delta.length_squared()>1024. or absf(delta.y)>6.3:continue
   var in_view=true
   for plane in planes:
    var projected=absf(plane.normal.dot(pane[1]))+absf(plane.normal.y)*1.1+.19
    if plane.distance_to(pane[0])>projected:
     in_view=false
     break
   if in_view:
    city_on=true
    break
  scheduler.aperture_visible=city_on
 if allowed and cam.position.z< -31.4 and absf(cam.position.x)<3. and state=="ending":city_on=true
 if not city_on and not streaming:
  exterior.visible=false
  env.background_mode=Environment.BG_COLOR
  return
 exterior.visible=true
 env.background_mode=Environment.BG_SKY
 city_time+=dt
 for i in vehicles.size():
  var p=fmod(city_time*(6.4+.42*i)+i*17.65,88.)-44.
  var car=vehicles[i]
  car.rotation.y=[PI/2,-PI/2,0.,PI][i]
  car.position=[V(p,-.261,-48),V(-p,-.261,-51.12),V(28.42,-.261,p*.78-11),V(-28.36,-.261,-p*.78-11)][i]

func matte3(hex,metallic,rough):
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(hex)
 m.metallic=metallic
 m.roughness=rough
 return m

var finger
var poses={}
# Per-finger HM08 poses retain identical wrist landmarks and UVs.
func torch_body(parent,uv=false):
 var path="res://art/supply/"+("ff6" if uv else "ff1")+".glb"
 var lamp=add(parent,load(path).instantiate())
 for n in lamp.find_children("*","MeshInstance3D",true,false):
  var surface=matte3("232a31",.23,.33)
  match str(n.name):
   "barrel":
    surface=material("grey_plaster",Color("ffea7a") if uv else Color("ff9c14"),.24).duplicate()
    surface.uv1_world_triplanar=false
    surface.normal_scale=.095
    surface.roughness_texture=null
    surface.roughness=.39
    surface.metallic=.23
   "press":surface=matte3("ba4036",.05,.68)
   "rim":surface=matte3("828b97",.66,.35)
   "lens","bulb":surface=material("",Color("9b67fa") if uv else Color("fff7d9"),1,1.52 if uv else .47)
  n.material_override=surface
 return lamp

func make_grip():
 add(cam,hand)
 var aluminum=matte3("6c706f",.59,.34)
 var anodized=matte3("242c2f",.46,.39)
 var rubber=matte3("1e1918",.07,.6)
 var ivory=matte3("c5ae89",.1,.28)
 var skin=matte3("cfac97",.02,.58)
 skin.emission_enabled=true
 skin.emission=Color("42231b")
 skin.emission_energy_multiplier=.36
 skin.albedo_texture=load("res://art/samirskin.jpg")
 skin.cull_mode=BaseMaterial3D.CULL_DISABLED
 finger=add(hand,MeshInstance3D.new())
 finger.mesh=load("res://art/hands/torch.obj")
 finger.material_override=skin
 poses[0]=finger.mesh
 var sleeve=material("denim_fabric",Color("3c4651"),.125)
 var cuff=V(.068,-.006,.001)
 var end=V(.238,-.111,.16)
 var arm=piece("sleeve",hand,(cuff+end)*.5,V(.101,cuff.distance_to(end),.102),sleeve)
 arm.quaternion=Quaternion(Vector3.UP,(end-cuff).normalized())
 arm.material_override=sleeve.duplicate()
 arm.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
 var h=add(hand,Node3D.new())
 handles.append(h)
 torch_body(h).rotation.y=PI/2
 h.position=V(-.003,.003,-.049)
 h.scale=Vector3.ONE*.73
 for n in hand.find_children("*","MeshInstance3D",true,false):
  n.layers=1024
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 palm_fill=add(cam,OmniLight3D.new(),V(.06,.018,-.19))
 palm_fill.light_cull_mask=1024
 palm_fill.layers=1024
 palm_fill.position=V(.055,.007,-.502)
 palm_fill.omni_range=.93
 palm_fill.light_color=Color("f6dfc9")
 palm_fill.omni_attenuation=.98
 var bounce=add(cam,OmniLight3D.new(),V(.37,.08,-.13))
 bounce.layers=1024
 bounce.light_cull_mask=1024
 bounce.omni_range=.64
 bounce.light_energy=.42
 bounce.light_color=Color("bbd3e6")
 hud_item=textlabel(hud,"",40,628,487,55,17,Color("d4bd9e"),0)
 performance=textlabel(hud,"",35,22,413,37,16,COLD,0)
 status_bar=textlabel(hud,"",273,545,734,60,17,GOLD)

func extras():
 var wood=material("brown_planks_03",Color("8f725b"),.46)
 var p=V(1.02,.108,8.71)
 var wreck=model("painted_wooden_chair_01",p+V(.913,.256,-.815),.75,1.05)
 wreck.rotation.z=1.48
 for i in 7:
  var slat=piece("splinter",self,p+V(.39*sin(i*1.831),-.078+i*.009,-.39+.22*cos(i*2.7)),V(.436+i*.029,.035,.086),wood)
  slat.rotation.y=i*1.01
 loose_torch=add(self,Node3D.new(),p)
 var device=loose_torch
 torch_body(device).position.y=-.056
 device.rotation.y=-.52
 flash_glow=light(p+V(-.44,.15,-.17),WARM,1.86,2.31)

func hand_tick(dt):
 var live=state=="play"
 hand.visible=live and not bag.is_empty() and not stalk in ["inside","gone","caught"]
 hud_item.visible=false
 status_bar.visible=live and status_bar.text!=""
 palm_fill.visible=hand.visible
 performance.visible=live and opt.meter
 if not live:return
 tool_timer=move_toward(tool_timer,0,dt)
 if tool_timer<.236:show_gear=gear
 for i in handles.size():handles[i].visible=i==show_gear
 var target_mesh=poses.get(show_gear,poses[0])
 if finger.mesh!=target_mesh:finger.mesh=target_mesh
 var drop=sin(PI*tool_timer/.45)
 var w=float(opt.sway)*.01
 var d=clampf(tan(deg_to_rad(cam.fov*.5))/.727,.72,1.34)
 var pos=V(.222*d,-.176*d,-.354)

 var carry=CARRY.get(equipped.find_key(show_gear),Vector3.ZERO)
 pos+=V(carry.x,carry.y,0)
 var inertia=.58 if not walking else (1.29 if player.velocity.length()>3. else .95)
 pos+=V(.009*sin(gait)*inertia,-.006*inertia,.011*sin(gait*2)*inertia)*w
 hand.position=pos+V(.006*sin(gait)*w-lag.x*.00035,-.246*drop+w*(.004*cos(gait*2)+.003*sin(time*1.95)+lag.y*.00051),.052*drop)
 hand.rotation=V(.07-drop*.68+.013*cos(gait)*w+lag.y*.002,.24+.018*sin(time*1.54)+lag.x*.002,-.34+carry.z+.03*sin(gait)*w)

 spot.light_color=light_color
 spot.spot_angle=31
 uv_beam.spot_angle=33
 uv_beam.spot_range=12.
 palm_fill.light_color=Color("aa70ff") if uv_beam.visible else Color("fff0d9")
 palm_fill.light_energy=1.39 if flashlight or uv_beam.visible else .77

func group_solids(first,last):
 var batches={}
 for i in range(first,last):
  var top=get_child(i)
  if not (top is Node3D):continue
  if top==exterior:continue
  var todo=[top]
  while todo.size()>0:
   var n=todo.pop_back()
   if n.has_meta("moving"):continue
   if n is MeshInstance3D:
    if n.get_child_count()!=0 or not n.material_override or not n.has_meta("module") or n.material_override==pane:continue
    if n.material_override is ShaderMaterial:continue
    var bounds=n.get_aabb().size*n.scale

    if bounds.length()>11.:continue
    var pt=n.global_position
    var bin3=Vector3i(floori(pt.x/8.0),floori((pt.y+.01)/4.),floori(pt.z/8.0))
    var tiny=bounds.length()<.58 or (minf(bounds.x,minf(bounds.z,bounds.y))<.035 and bounds.length()<2.1)
    if tiny:n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var key=[bin3,n.material_override,n.cast_shadow]
    if not batches.has(key):batches[key]=[]
    batches[key].append(n)
   elif n.get_class()=="Node3D" and n.scene_file_path=="":todo.append_array(n.get_children())
 for key in batches:
  var nodes=batches[key]
  if nodes.size()<3:continue
  var origin=Vector3(key[0])*V(8,4,8)+V(4,0,4)
  var st=SurfaceTool.new()
  for part in nodes:
   var tr=part.global_transform
   tr.origin-=origin
   st.append_from(part.mesh,0,tr)
   part.get_parent().remove_child(part)
   part.free()
  var m=add(self,MeshInstance3D.new(),origin)
  m.mesh=st.commit()
  m.material_override=key[1]
  m.cast_shadow=key[2]
  m.set_meta("batched",true)
  geometry_in+=nodes.size()
  batch_count+=1
 if replay_test or args.has("test"):print("STATIC GEOMETRY ",geometry_in," -> ",batch_count)

# The stream never renders its own display surface (layer 512). Share the world
# and stagger refreshes so a bank of three CRTs costs at most one extra view.
var streaming=false
var sights=[V(-1,.4,-18),V(-3,8.4,-31),V(-9,4.72,-18)]
func build_monitors():
 feeds=[V(4.79,3.18,-10.33),V(8.82,11.28,-22.87),V(-5.27,7.19,-10.53)]
 var i=0
 for v in feeds:
  model("security_camera_01",v,1.02)
  var p=V(-10.72+i*.97,-2.615,-20.11)
  var crt=mobile(add(self,load("res://art/supply/monitor.glb").instantiate(),p+V(.023,-.103,.011)))
  crt.rotation.y=PI
  crt.scale=V(1.37,.93,1.05)
  register("tv"+str(i),self,p+V(.026,.046,.428),"تبديل القناة","Change channel",2.67)
  var viewport=add(self,SubViewport.new())
  viewport.size=Vector2i(384,256)
  viewport.world_3d=get_viewport().world_3d
  viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
  var eye=add(viewport,Camera3D.new(),v)
  eye.fov=53
  eye.cull_mask=128|2|256
  eye.current=true
  var screen=film_plane(self,p+V(.026,.046,.428),Vector2(.69,.474))

  screen.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  screen.material_override=ShaderMaterial.new()
  screen.material_override.shader=preload("res://art/crt.gdshader")
  screen.material_override.set_shader_parameter("video",viewport.get_texture())
  var stamp=mark(screen,V(0,.182,.005),"","",.00081)
  var caption=mark(screen,V(0,-.179,.005),"","",.00082)
  for line in [caption,stamp]:
   line.shaded=false
   line.outline_size=8
   line.modulate=Color("d4ffdd")
  monitors.append({"view":viewport,"eye":eye,"screen":screen,"stamp":stamp,"caption":caption,"snow":0.})
  i+=1

func signal_for(index):
 return int(story.get("crt"+str(index),[0,1,3][index]))

func tune(i):
 var tv=monitors[i]
 if tv.snow>0.:return
 tv.snow=.35
 tv.screen.material_override.set_shader_parameter("tuning",true)
 tv.stamp.visible=false
 tv.caption.visible=false
 audio("static",-7,false,1.,tv.screen.position)

func finish_tune(i):
 var channel=(signal_for(i)+1)%4
 story["crt"+str(i)]=channel
 if channel==2:story.footage=true
 refresh_tv(i)
 if i<2 and story.get("appeal",false) and current_lead()=="pair":pair_feeds()
 save()

func pair_feeds():
 if monitors[0].snow>0. or monitors[1].snow>0. or signal_for(0)!=0 or signal_for(1)!=1:return
 story.pair=true
 refresh_case()
 info("يوجد سامران في الدقيقة نفسها. لابد أن أصحّح سجل الزوار.","Two Samirs in the same minute. I need to correct the visitor log.",6.)

func refresh_tv(i):
 var tv=monitors[i]
 if tv.snow>0.:return
 var ch=signal_for(i)
 var failed=ch==3
 tv.screen.material_override.set_shader_parameter("offline",failed)
 tv.caption.text=[t("الاستقبال","RECEPTION"),t("المشرحة","MORTUARY"),t("١٤   •   نداء ١٢","WARD 14   /   CALL 12"),t("انقطع البث","LINK DOWN")][ch]
 tv.stamp.text="CH 0%d      %s"%[ch+1,"-- : --" if failed else night_clock(-420)]
 if failed:return
 tv.eye.position=feeds[ch]+(sights[ch]-feeds[ch]).normalized()*.54
 tv.eye.look_at(sights[ch])
 tv.view.render_target_update_mode=SubViewport.UPDATE_ONCE

func close_feed():
 for tv in monitors:tv.view.render_target_update_mode=SubViewport.UPDATE_DISABLED
 streaming=false
 scene_origin=V(999,999,999)

func cctv_tick(dt):
 for i in monitors.size():
  var tv=monitors[i]
  if tv.snow<=0.:continue
  tv.snow-=dt
  if tv.snow<=0.:
   tv.screen.material_override.set_shader_parameter("tuning",false)
   tv.stamp.visible=true
   tv.caption.visible=true
   finish_tune(i)
 var p=player.position
 if state!="play" or p.y> -2 or p.x> -3.8 or p.z< -21.4 or not scheduler.panel_in_view(cam,monitors[1].screen.position) and not scheduler.panel_in_view(cam,monitors[0].screen.position) and not scheduler.panel_in_view(cam,monitors[2].screen.position):
  if streaming:close_feed()
  return
 if not streaming:
  streaming=true
  scene_origin=V(999,999,999)
  for i in monitors.size():refresh_tv(i)
 cctv_elapsed+=dt
 if cctv_elapsed<.06:return
 cctv_elapsed=0.
 for n in 3:
  var index=cctv_next
  cctv_next=(cctv_next+1)%3
  if signal_for(index)==3 or not scheduler.panel_in_view(cam,monitors[index].screen.position):continue
  refresh_tv(index)
  break

func night_clock(offset=0):
 var sec=3*3600+17*60+offset
 return "%02d:%02d:%02d"%[int(sec/3600),int(sec/60)%60,sec%60]

func make_meter():
 meter_base=add(ui,Control.new())
 meter_base.mouse_filter=Control.MOUSE_FILTER_IGNORE
 rect(meter_base,0,0,294,57,Color("071319da"))
 live_value=textlabel(meter_base,"",11,0,270,28,14,Color("dfd6bf"),0)
 for j in 35:meter_pips.append(rect(meter_base,10+j*7.9,33,5.6,13,Color("2d4142")))
 limit_mark=rect(meter_base,0,28,2,23,GOLD)
 meter_base.visible=false

func level_from_pcm(pcm):
 var val=0.
 for sample in pcm:val+=maxf(sample.x*sample.x,sample.y*sample.y)
 return maxf(-90.,linear_to_db(sqrt(val/maxi(1,pcm.size()))))

func mic_read(dt=.0166):
 if not is_instance_valid(mic):
  ProjectSettings.set_setting("audio/driver/enable_input",true)
  var bus=AudioServer.get_bus_index("LocalMeter")
  if bus<0:
   AudioServer.add_bus()
   bus=AudioServer.bus_count-1
   AudioServer.set_bus_name(bus,"LocalMeter")
   capture=AudioEffectCapture.new()
   capture.buffer_length=.46
   AudioServer.add_bus_effect(bus,capture)
   AudioServer.set_bus_mute(bus,true)
  else:capture=AudioServer.get_bus_effect(bus,0)
  capture.clear_buffer()
  mic=add(self,AudioStreamPlayer.new())
  mic.bus="LocalMeter"
  mic.stream=AudioStreamMicrophone.new()
  mic.play()
  freshness=0
  heard_seconds=0
  heard_cut=0
 freshness+=dt
 heard_seconds+=dt
 var n=capture.get_frames_available()
 if n>0:
  heard_db=level_from_pcm(capture.get_buffer(n))
  freshness=0.
  if heard_db> -88:heard_cut=heard_seconds
 elif freshness>.16:heard_db=-90.
 if calibration>0:
  if heard_db> -87:peak_signal=maxf(peak_signal,heard_db)
  calibration-=dt
  if calibration<=0:
   if peak_signal> -85:opt.threshold=clampi(roundi(-peak_signal-9),20,60)
   settings(5)
 decibels=lerpf(decibels,heard_db,1.-exp(-dt*(27 if heard_db>decibels else 6)))

func meter_tick(dt):
 var preview=state=="settings" and last_tab==5
 var listen=state=="play" and player.position.y>3 and player.position.y<5
 var on=bool(opt.mic) and (preview or listen)
 meter_base.visible=on
 if not on:
  if is_instance_valid(mic):stop_mic()
  return
 mic_read(dt)
 var dims=get_viewport().get_visible_rect().size
 meter_base.position=(dims-Vector2(1280,720))*.5+(Vector2(493,416) if preview else Vector2(49,543))
 var thresh=clampf((76.-opt.threshold)/76.,0.,1.)
 var strength=clampf((76.+decibels)/76.,0.,1.)
 limit_mark.position.x=9+276.5*thresh
 for j in 35:
  var high=(j+.5)/35.0>=thresh
  meter_pips[j].color=(Color("fa5043") if high else Color("83ded0")) if (j+.5)/35.0<strength else (Color("48292b") if high else Color("314143"))
 var silent=heard_seconds-heard_cut>3.
 var caption=t("صوتك","MIC")
 if silent:caption=t("لا إشارة. راجع جهاز الإدخال","No signal. Check input.")
 elif calibration>0:caption=t("الزم الهدوء","Stay silent")+"  "+str(ceili(calibration))
 elif heard_db> -opt.threshold:caption=t("فوق الحد","Too loud")
 live_value.text=caption+"     "+str(roundi(decibels))+" dB    /    −"+str(opt.threshold)
 live_value.modulate=RED if strength>thresh else GOLD

func next_device():
 var choices=AudioServer.get_input_device_list()
 if choices.is_empty():return
 stop_mic()
 AudioServer.input_device=choices[posmod(choices.find(AudioServer.input_device)+1,choices.size())]
 settings(5)

func stop_mic():
 if is_instance_valid(mic):
  mic.stop()
  mic.queue_free()
  mic=null
  capture.clear_buffer()
  ProjectSettings.set_setting("audio/driver/enable_input",false)
 decibels=-89.
 heard_db=-100
 heard_seconds=0.
 calibration=0.

func visibility_update(dt):
 vis_age+=dt
 var center=cam.position
 var distance_sq=center.distance_squared_to(scene_origin)
 if distance_sq<.000001:return
 if vis_age<.18+.025*scheduler.pressure and distance_sq<2.1*2.1:return
 vis_age=0.
 scene_origin=center
 cable_detail(center)
 var budget=[0,0,3,5][opt.shadow]
 var dist=[24.,40.,65.][opt.draw]
 var ranked=[]
 for light3 in local_lights:
  var d=light3.global_position.distance_to(center)
  light3.distance_fade_enabled=true
  light3.distance_fade_begin=15.
  light3.distance_fade_length=8.
  light3.distance_fade_shadow=12.
  var on=d<minf(dist,26.) and (light3.position.z>25)==(center.z>25)
  light3.visible=on
  if on and budget and light3 in lights and d<16 and light3.light_energy>.07:ranked.append([d,light3])
 ranked.sort_custom(func(a,b):return a[0]<b[0])
 var selected=[]
 for i in mini(budget,ranked.size()):selected.append(ranked[i][1])
 for light3 in lights:light3.shadow_enabled=light3 in selected
 for item in world_items:
  var delta=item.position.distance_squared_to(center)
  var show=delta<dist*dist and (absf(item.position.y-center.y)<8.6 or streaming)
  if item.visible!=show:item.visible=show

func performance_tick(dt):
 var target=[30,45,60,90][opt.target]
 if opt.limit!=5:target=mini(target,[30,60,90,120,144][opt.limit])
 if state in ["play","intro","ending"]:scheduler.sample(dt,target)
 frame_count+=1
 if state!="play" or replay_test:
  frame_count=0;ratio_time=0
  return
 ratio_time+=dt
 if ratio_time<1.25:return
 var fps=frame_count/ratio_time
 var old=auto_scale
 if opt.smart:
  if fps<target*.88:
   auto_scale=maxf(mini(opt.floor,opt.scale),auto_scale-5)
   calm=0
  elif fps>target*.965:
   calm+=1
   if calm>=3:auto_scale=minf(opt.scale,auto_scale+2);calm=0
  else:calm=0
  if old!=auto_scale:get_viewport().scaling_3d_scale=auto_scale*.01
 performance.text="%d FPS   %d%%   %d m   P90 %.1f ms"%[roundi(fps),int(auto_scale),[24,40,65][opt.draw],scheduler.p90_ms]
 frame_count=0
 ratio_time=0

# The building uses one continuous coordinate system. Floors are 4 m apart.
var doors={}
var moving={}
var floor_lamps=[]
var emergency=[]
var desk_wood
var tile
var ink
var plaster
var rail
var paper
var action_stripe
var belt=[]
var bag=[]
var catalog={}
var pickup={}
var targets={}
var drawers={}
var planks=[]
var nails=[]
var relay
var runner
var doctor
var double_actor
var bell
var door_from
var danger_clock=0.
var bag_ui
var walk_cycles={}
var records={}
var closeup=false
var air_time=0.
var hall_ghost

func mobile(n):
 n.set_meta("moving",true)
 return n

func lever(root,x,dir,mat):
 var joint=add(root,Node3D.new(),V(x,1.12,dir*.084))
 joint.add_to_group("levers")
 piece("knob" if dir>0 else "rear_knob",joint,V(-.081,0,.041*dir),V(.249,.082,.107),mat).rotation.y=PI

func pull_handle(root,w):
 for n in root.get_children():
  if n.is_in_group("levers"):n.rotation.z=.51*w

func mark(parent,pos,ar,en,size=.001,col=null,angle=0.):
 var label=sign3(pos,ar,en,angle,size,col if col else ivory_color(),parent)
 label.outline_size=0
 label.shaded=true
 label.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 return label

func ivory_color():return Color("f1e7cf")

func plaque(pos,ang,ar,en,w=2.15):
 var p=add(self,Node3D.new(),pos)
 p.rotation.y=ang
 piece("tablet",p,Vector3.ZERO,V(w,.043,.247),brushed).rotation.x=PI/2
 piece("screen",p,V(0,0,.024),V(w-.034,.21,1),placard)

 var label=mark(p,V(.019,0,.034),ar,en,minf(.00202,(w-.136)/(maxi(ar.length(),en.length())*35.)),Color("e5dfc8"))
 label.shaded=false

 return p

func register(id,node,offset,ar,en,r=2.25):
 targets[id]=[node,offset,ar,en,r]

func door(id,p,yaw,ar,en):
 var root=mobile(add(self,Node3D.new(),p))
 root.rotation.y=yaw
 var leaf=add(root,Node3D.new(),V(-.73,0,0))
 var mat=material("painted_plaster_wall",Color("b1cdc4") if p.y>0 else Color("c2d2c8"),1.27).duplicate()
 mat.uv1_world_triplanar=false
 for side in [-1,1]:

  if id=="observe":
   piece("catch",leaf,V(1.307,1.12,.071*side),V(.072,.081,.052),brass3)

  else:lever(leaf,1.307,side,brushed)
 piece("doorcase",root,V(0,1.322,0),V(1.696,2.644,.31),steel3)
 var glazed=id in ["observe","ward","linen","lab","archive","staffroom","quiet"]
 var panel3=furnishing("glass_door" if glazed else "door",V(.73,.009,0),0.,2.54,leaf,false)
 panel3.scale.x=1.44*201.84/(2.54*(88.297 if glazed else 79.979))
 panel3.scale.z=.11*201.84/(2.54*(4.546 if glazed else 3.835))
 for mesh in panel3.find_children("*","MeshInstance3D",true,false):
  for i in mesh.mesh.get_surface_count():
   if "glass" not in mesh.get_active_material(i).resource_name.to_lower():mesh.set_surface_override_material(i,mat)
 for side in [-1,1]:piece("panel",leaf,V(.73,.201,.058*side),V(1.39,.31,.012),brushed)
 piece("hinges",leaf,V(.004,1.29,0),V(.049,2.21,.049),brass3)
 connect_door(id,leaf)
 plaque(p+V(0,2.82,0)+V(0,0,.131).rotated(Vector3.UP,yaw),yaw,ar,en,1.23)

func connect_door(id,leaf):
 var hit=solid(leaf,V(1.455,2.49,.128),V(.73,1.267,0))
 doors[id]={"leaf":leaf,"phase":0.,"goal":0.,"hit":hit,"swing":1.,"turn":0.}
 register(id,leaf,V(.99,1.26,.0),"فتح الباب","Open door",2.5)

func slab(x1,x2,z1,z2,y,m,ceiling=true):
 piece("floor",self,V((x1+x2)*.5,y-.1,(z1+z2)*.5),V(x2-x1,.2,z2-z1),m,true)
 if ceiling:piece("floor",self,V((x1+x2)*.5,y+3.68,(z1+z2)*.5),V(x2-x1,.21,z2-z1),plaster,true)

var ward_window
func partition(y,axis,a,b,c,hole=null,side=false,window=false):
 # Side walls run along z. Gaps accept a 1.6 m door or a wide glazed bay.
 var dir=V(0,0,1) if side else V(1,0,0)
 var norm=V(dir.z,0,dir.x)
 var origin=norm*axis+V(0,y,0)
 var w=2.18 if window else .81
 var ranges=[[a,b]] if hole==null else [[a,hole-w],[hole+w,b]]
 for span in ranges:
  var length=span[1]-span[0]
  if length<.01:continue
  var mid=origin+dir*(span[0]+span[1])*.5
  piece("wall",self,mid+V(0,1.82,0),edge_size(norm,length,3.64,.204),c,true)
  for part in [[.1,.195,.241,steel3],[.954,.096,.244,rail],[1.028,.018,.249,brushed],[3.47,.09,.241,ivory3]]:
   piece("moulding",self,mid+Vector3.UP*part[0],edge_size(norm,length,part[1],part[2]),part[3])
 if hole==null:return
 var center=origin+dir*hole
 if not window:
  piece("wall",self,center+V(0,3.103,0),edge_size(norm,1.62,1.06,.213),c,true)
  return
 for k in [[.54,1.08],[3.31,.66]]:
  piece("wall",self,center+V(0,k[0],0),edge_size(norm,w*2,k[1],.21),c,true)
 solid(self,edge_size(norm,w*2,2,.079),center+V(0,2,0))
 var frame3=piece("window",self,center+V(0,2.041,0),V(4.44,2.04,.21),steel3)
 frame3.rotation.y=PI/2 if side else 0
 var glass=film_plane(self,center+V(0,2.041,0),Vector2(4.35,1.95))

 glass.rotation.y=PI/2 if side else 0
 glass.material_override=pane
 if not (y==8 and axis==-21):glazing.append([glass.position,dir*2.18])
 var broken=(side and axis==14) or (y==4 and axis in [-15,-33]) or (y==8 and axis in [18,-18]) or glazing.size()%5==1
 if y==4 and axis==-10 and not side:
  ward_window=glass
  broken=false
 if broken:
  var fracture=ShaderMaterial.new()
  fracture.shader=preload("res://art/crack.gdshader")
  fracture.set_shader_parameter("strike",Vector2(.32+.15*(glazing.size()%3),.39+.08*(glazing.size()%2)))
  glass.material_override=fracture
 glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 if y>=4 or side or axis==14:return
 for side_x in [-1,1]:
  var cloth=piece("curtain",self,center+dir*side_x*1.973+V(0,2.002,0)-norm*.141,V(.489,2.193,.116),material("denim_fabric",Color("82786a"),1.2))
  cloth.rotation.y=PI/2 if side else 0

func imported_part(p,key,pos,scale3,mat):
 var n=add(p,MeshInstance3D.new(),pos)
 n.mesh=load("res://art/shift/"+key+".obj")
 n.scale=scale3
 n.material_override=mat
 return n

func lamp_at(p,warm=false,power=2.55):
 var color=Color("f7c788") if warm else Color("acdaeb")
 var fixture=mobile(furnishing("ceiling-lamp",p+V(0,3.114,0),0,.47,self,false))
 var tubes=[]
 for mesh in fixture.find_children("*","MeshInstance3D",true,false):
  for i in mesh.mesh.get_surface_count():
   var diffuser=mesh.get_active_material(i)
   if "white" in diffuser.resource_name.to_lower():
    diffuser=diffuser.duplicate()
    mesh.set_surface_override_material(i,diffuser)
    diffuser.emission=color
    diffuser.emission_energy_multiplier=1.7
    diffuser.emission_enabled=true
    tubes.append(diffuser)
 var l=light(p+V(0,3.085,0),color,power,8.52,true)
 floor_lamps.append([l,power,tubes])

func stairs():
 for j in range(-1,3):
  var y=j*4
  slab(6,8,-21,-13,y,tile,false)
  if j!=2:partition(y,-21,6,14,plaster)
  partition(y,-13,6,14,plaster)
  partition(y,14,-21,-13,plaster,-17 if j>=0 else null,true,j>=0)
  partition(y,6,-21,-19.94,plaster,null,true)
  partition(y,6,-14.06,-13,plaster,null,true)
  # Split landings have no ceiling slab. Close the exposed joint above the windows.
  for z in [-21,-13]:piece("wall",self,V(10,y+3.82,z),V(8,.36,.204),plaster,true)
  for z in [-20.47,-13.53]:piece("wall",self,V(6,y+3.81,z),V(.204,.40,1.08),plaster,true)
  piece("wall",self,V(14,y+3.82,-17),V(.204,.36,8),plaster,true)
  var captions=[["الأمن","Security"],["الاستقبال","Reception"],["العنبر","Ward"],["المشرحة","Mortuary"]]
  var post=V(8.,y+1.66,-17)
  piece("column",self,post,V(.126,3.32,1.18),rail,true)
  for d in [-1,0,1]:
   if j+d< -1 or j+d>2:continue
   var c=captions[j+d+1]
   var way=["B","G","1","2"][j+d+1]+"   "
   var q=plaque(post+V(-.088,d*.315,0),-PI/2,way+c[0],way+c[1],1.12)
   if d:
    mark(q,V(.43*d,.0,.033),"↑" if d>0 else "↓","↑" if d>0 else "↓",.0022,cyan3.albedo_color)
  model("security_light",V(7.91,y+3.09,-17),-PI/2,.83)
  light(V(7.69,y+2.97,-17),WARM,1.82,5.5)
  if j==2:break_stair_top(y)
  else:
   slab(12,14,-21,-13,y+2,tile,false)
   for dir in [1,-1]:
    var z=-17+dir*2
    var y0=y+(0 if dir==1 else 2)
    var ramp=solid(self,V(sqrt(20.)+.07,.096,4.),V(10,y0+.95,z))
    ramp.rotation.z=atan(.5*dir)
    var flight=piece("stair",self,V(10,y0+1,z),V(4.012,2.,4.),tile)
    var soffit=piece("wall",self,V(10,y0+.846,z),V(4.47,.252,3.998),plaster)
    soffit.rotation.z=ramp.rotation.z
    if dir<0:flight.rotation.y=PI

    for side in [-1,1]:
     var left=V(10-dir*2,y0+.94,z+1.811*side)
     var right=left+V(dir*4,2,0)
     pipe_run(self,left,right,.046,rail)
     for k in 6:
      var p=left.lerp(right,.20*k)
      pipe_run(self,p,p-Vector3.UP*.994,.022,brushed)
   piece("wall",self,V(10,y+2,-17),V(4,4,.162),plaster,true)
   model("security_light",V(13.01,y+5.14,-20.87),0,.87)
   light(V(13.01,y+5.02,-20.61),COLD,2.6,6.1)
 slab(8,14,-21,-17,-4,tile,false)
 partition(-4,8,-21,-17,plaster,null,true)
 piece("floor",self,V(10,11.67,-17),V(8,.21,8),plaster,true)

func break_stair_top(y):
 piece("wall",self,V(8,y+.57,-15),V(.104,1.14,4),steel3,true)
 pipe_run(self,V(8,y+1.14,-17),V(8,y+1.14,-13),.052,brass3)

func build_hospital():
 var total=get_child_count()
 steel3=material("rusty_metal_02",Color("66665c"),1.25)
 brass3=material("rusty_metal_02",Color("c49a68"),.65)
 ivory3=material("white_plaster_rough_01",Color("ccc5ab"),1.45)
 dark3=material("brown_leather",Color("322922"),1.36)
 cyan3=material("",Color("9ee6d7"),1,1.32)
 placard=material("",Color("102126"),1,.14)
 bone=material("dirty_tiles",Color("acc8be"),1.08)
 brushed=matte3("76848a",.39,.59)
 brushed.albedo_texture=load("res://art/grey_plaster_Diffuse.jpg")
 brushed.uv1_triplanar=true
 brushed.uv1_scale=Vector3.ONE*.78
 maroon=material("brown_leather",Color("8e1919"),.22)
 pane=ShaderMaterial.new()
 pane.shader=load("res://art/rain.gdshader")
 plaster=material("painted_plaster_wall",Color("959a8f"),2.6)
 desk_wood=material("brown_planks_03",Color("8f6242"),1.54)
 tile=material("concrete_floor_damaged_01",Color("8c887f"),2.75)
 rail=material("peeling_painted_wall",Color("5c817f"),1.12)
 ink=material("",Color("1a2a30"))
 paper=matte3("f9faf7",0.,.85)
 paper.emission_enabled=true
 paper.emission=Color("f1f3eb")
 paper.emission_energy_multiplier=.18

 connect_door("start",portals[0])
 blocks[0].get_child(0).disabled=true
 register("torch",loose_torch,Vector3.ZERO,"خذ المصباح","Take flashlight",2.92)
 stairs()
 var plaster2=material("grey_plaster",Color("a7a48a"),2.56)
 # Reception and visitors' lounge
 slab(-6,6,-25,-9,0,material("dirty_tiles",Color("ad9b87"),3.12))
 partition(0,-25,-6,6,plaster,0)
 partition(0,6,-13,-9,plaster,null,true)
 partition(0,6,-25,-21,plaster,null,true)
 partition(0,-6,-25,-20,plaster,-22.46,true)
 door("admissions",V(-6,0,-22.46),PI/2,"القبول","Admissions")
 slab(-14,-6,-25,-20,0,tile)
 partition(0,-14,-25,-20,plaster,null,true)
 partition(0,-25,-14,-6,plaster)
 partition(0,-6,-20,-9,plaster,-15,true)
 door("lounge",V(-6,0,-15),PI/2,"الزوار","Visitors")
 slab(-14,-6,-20,-10,0,material("herringbone_parquet",Color("806654"),2.64))
 partition(0,-14,-20,-10,plaster2,-15,true,true)
 for z in [-10,-20]:partition(0,z,-14,-6,plaster2)
 door("exit",V(0,0,-25),0,"خروج","Exit")
 slab(-3,3,-33,-25,0,tile)
 for x in [-3,3]:partition(0,x,-33,-25,plaster,null,true)
 lamp_at(V(0,0,-29),true)
 lamp_at(V(-9,0,-15),true)
 lamp_at(V(-2,0,-13),true)
 lamp_at(V(-2,0,-20))
 lamp_at(V(4,0,-18))
 plaque(V(5.87,1.93,-11.01),-PI/2,"الدرج   ←","STAIRS    ←")
 plaque(V(-2.,.61,-18.574),0,"الاستقبال","Reception",1.33)
 # B / service level
 slab(-6,6,-21,-13,-4,tile)
 partition(-4,-13,-6,6,tile)
 partition(-4,-6,-21,-13,tile,-17,true)
 door("security",V(-6,-4,-17),PI/2,"الأمن","Security")
 slab(-13,-6,-21,-13,-4,material("dirty_carpet",Color("6b625a"),1.7))
 partition(-4,-13,-21,-13,tile,null,true)
 partition(-4,-21,-14,-6,tile)
 partition(-4,-13,-13,-6,tile)
 partition(-4,-21,-6,6,tile,0)
 door("plant",V(0,-4,-21),0,"الكهرباء","Power")
 slab(-6,6,-31,-21,-4,tile)
 partition(-4,-6,-31,-21,tile,-27,true)
 partition(-4,6,-31,-21,tile,null,true)
 partition(-4,-31,-6,6,tile)
 partition(-4,-2.62,-30,-24,tile,null,true)
 partition(-4,-24,-6,-4.73,tile)
 lamp_at(V(-10,-4,-17),true)
 lamp_at(V(0,-4,-17))
 lamp_at(V(2,-4,-26))
 for p in [V(-5,-1.62,-20.71),V(1.55,-1.54,-30.65),V(-10,-1.64,-20.71),V(4,2.32,-24.68)]:
  var fixture=model("security_light",V(p.x,p.y,-30.88 if p.z< -29 else (-24.88 if p.z< -23 else -20.88)),0,.94)
  for mesh in fixture.find_children("*","MeshInstance3D",true,false):
   for j in mesh.mesh.get_surface_count():
    var m=mesh.get_active_material(j)
    if "bulb" in m.resource_name:
     var lens=m.duplicate()
     lens.emission_enabled=true
     lens.emission=RED
     lens.emission_energy_multiplier=3.6
     mesh.set_surface_override_material(j,lens)
  emergency.append(light(p+V(0,-.25,.25),RED,1.62,5.4))
 # 1 / nursing bay, staff room and sealed records
 slab(-4,6,-24,-10,4,bone)
 partition(4,-10,-4,6,plaster2,1,false,true)
 partition(4,6,-13,-10,plaster2,null,true)
 partition(4,6,-24,-21,plaster2,null,true)
 partition(4,-4,-20,-10,rail,-16,true)
 door("ward",V(-4,4,-16),PI/2,"عنبر ١٤","Ward 14")
 partition(4,-4,-24,-20,rail,-22,true)
 door("staffroom",V(-4,4,-22),PI/2,"استراحة","Break room")
 slab(-10,-4,-24,-20,4,desk_wood)
 partition(4,-10,-24,-20,rail,null,true)
 slab(-15,-4,-20,-10,4,material("dirty_tiles",Color("978a73"),2.2))
 partition(4,-15,-20,-10,plaster2,-15,true,true)
 partition(4,-20,-15,-4,plaster2)
 partition(4,-10,-15,-4,plaster2)
 partition(4,-24,-10,6,plaster,1)
 door("archive",V(1,4,-24),0,"الأرشيف","Records")
 slab(-10,6,-33,-24,4,material("old_wood_floor",Color("705540"),1.94))
 partition(4,-10,-33,-24,plaster,null,true)
 partition(4,6,-33,-24,plaster,-28.52,true)
 door("cinema",V(6,4,-28.52),-PI/2,"غرفة العرض","Projection")
 slab(6,14,-33,-24,4,desk_wood)
 partition(4,14,-33,-24,rail,null,true)
 for z in [-24,-33]:partition(4,z,6,14,plaster)
 partition(4,-33,-10,6,plaster,-3,false,true)
 for v in [V(-9,4,-15),V(-7,4,-22),V(1,4,-14),V(1,4,-22),V(2,4,-29),V(-7,4,-29)]:lamp_at(v,v.z< -21)
 # 2 / observation and autopsy hall
 slab(-3,6,-21,-13,8,bone)
 partition(8,-13,-3,6,rail,1,false,true)
 partition(8,-3,-21,-13,rail,-17,true)
 door("observe",V(-3,8,-17),PI/2,"المراقبة","Viewing")
 slab(-11,-3,-21,-13,8,tile)
 partition(8,-11,-21,-13,plaster,-16.29,true)
 partition(8,-13,-11,-3,plaster)
 partition(8,-21,-14,-3,bone,-7,false,true)
 partition(8,-21,-3,10,bone,1)
 door("mortuary",V(1,8,-21),0,"المشرحة","Mortuary")
 slab(-14,10,-38,-21,8,material("dirty_tiles",Color("98a5a1"),2.66))
 partition(8,-14,-38,-21,bone,-28,true,true)
 partition(8,10,-38,-30,bone,null,true)
 partition(8,10,-30,-21,bone,-25.57,true)
 partition(8,-38,-14,10,bone)
 for v in [V(-7,8,-17),V(1,8,-17),V(-8,8,-34),V(-2,8,-35),V(6,8,-33),V(-8,8,-26),V(0,8,-26),V(6,8,-25)]:lamp_at(v,false,3.54)
 equip_building()
 building_detail()
 case_props()
 new_rooms()
 install_mains()
 night_site()
 group_solids(total,get_child_count())
 for j in range(total,get_child_count()):
  var n=get_child(j)
  if n is VisualInstance3D:n.layers=128
  if n is Node3D and n.scene_file_path!="" and n not in [runner,doctor,double_actor,hall_ghost,strike]:world_items.append(n)
  for mesh in n.find_children("*","VisualInstance3D",true,false):mesh.layers=128
 for n in exterior.find_children("*","VisualInstance3D",true,false):n.layers=256
 for mesh in signed_copy.find_children("*","VisualInstance3D",true,false):mesh.layers=1
 for tv in monitors:tv.screen.layers=512
 install_reel()
 for n in strike.find_children("*","MeshInstance3D",true,false):n.layers=1024
 for l in local_lights:
  l.layers=255
  l.light_cull_mask=256 if l.has_meta("street") else (1 if l.position.z>25 else 254)
  if l.has_meta("street"):l.layers=256
  l.shadow_bias=.094
  l.shadow_reverse_cull_face=true
  l.shadow_normal_bias=1.33
 spot.layers=255
 fill.layers=255
 make_grip()
 make_meter()
 make_belt()
 score=audio("overture",-65,true)
 saved_mark=textlabel(hud,"",40,572,450,44,15,COLD,0)

func counter_top(p,w=3.0):
 piece("counter",self,p+V(0,.468,0),V(w-.2,.936,.76),desk_wood,true)
 piece("worktop",self,p+V(0,.977,0),V(w,.082,1.04),brushed)

 contact(p,w*1.35,1.76)

func field_item(id,p,ar,en,parent=self):
 var root=mobile(add(parent,Node3D.new(),p))
 pickup[id]=root
 catalog[id]=[ar,en]
 register(id,root,Vector3.ZERO,("اقرأ " if id in records else "خذ ")+ar,("Read " if id in records else "Take ")+en)
 item_shape(root,id)
 return root

func page(id,p,title_ar,title_en,ar,en,voices=[],parent=self):
 records[id]=[ar,en,voices]
 var root=field_item(id,p,title_ar,title_en,parent)
 root.rotation.x=-PI/2
 root.rotation.y=.17
 return root

func page_text(root,id):
 piece("paper",root,Vector3.ZERO,V(.218,.306,.004),paper)

 piece("paper",root,V(.002,-.002,-.00042),V(.218,.306,.001),matte3("c6cbc8",0.,.86)).rotation.z=-.016
 var rule=matte3("c5cec9",0.,.78)
 for k in range(-6,7):piece("screen",root,V(0,k*.0157,.0031),V(.189,.00032,1),rule)
 mark(root,V(0,.142,.0034),"مستشفى النور    /    السجلات","AL NOOR   /   MEDICAL RECORDS",.000097,Color("3b5a56"))
 for y in [.107,-.108]:piece("screen",root,V(0,y,.003),V(.186,.0007,1),ink)
 mark(root,V(0,.123,.0034),catalog[id][0],catalog[id][1],.000223,Color("621e17"))
 var text=mark(root,V(0,.001,.0035),records[id][0],records[id][1],.000226,Color("152025"))
 text.width=820
 text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 text.line_spacing=9
 if not opt.lang:text.font=preload("res://art/Amiri.ttf")
 mark(root,V(.046,-.122,.0036),"السجل الطبي","FILE  /  0317",.000129,Color("712220"))

func item_shape(p,id):
 if id in ["pliers","screwdriver"]:model(id,Vector3.ZERO,0.,1.2,p)
 elif id=="handle":
  piece("valve",p,Vector3.ZERO,V(.218,.218,.057),maroon).rotation.x=-PI/2
 elif id=="uv":
  torch_body(p,true).rotation.y=PI
 elif id=="slide":
  piece("tablet",p,Vector3.ZERO,V(.192,.008,.149),ink)
  var slide3=film_plane(p,V(0,.0055,0),Vector2(.173,.135))
  slide3.rotation.x=-PI/2
  slide3.material_override=negative_material(false)
 elif id=="seal":
  piece("signet",p,Vector3.ZERO,V(.093,.029,.092),brass3)

 elif id=="reel":make_reel(p)
 elif records.has(id):
  page_text(p,id)
 elif id=="crowbar":
  var iron=model("crowbar_01",V(0,-.007,.003),0,1.59,p)
  iron.rotation.z=PI*.5
 elif id=="fuse":
  spare_fuse(p,Vector3.ZERO).rotation.z=PI/2
 elif id=="band":
  piece("cuff",p,Vector3.ZERO,V(.15,.038,.15),ivory3)
  piece("card",p,V(0,.022,.062),V(.112,.032,.002),paper).rotation.x=-PI/2

  mark(p,V(0,.029,.062),"14  •  N","14  •  N",.00024,Color.BLACK).rotation.x=-PI/2
 elif id=="key":
  var keys=furnishing("keys",Vector3.ZERO,0.,.04,p,false)
  var scale_to_fit=keys.get_child(0)
  var area=AABB()
  for m in scale_to_fit.find_children("*","MeshInstance3D",true,false):
   var part=keys.global_transform.affine_inverse()*m.global_transform*m.get_aabb()
   area=part if not area.has_volume() else area.merge(part)
  keys.scale=Vector3.ONE*.157/area.size[area.size.max_axis_index()]
  keys.position.y=-.02*keys.scale.y
 elif id=="recording":
  var player3=model("portable_cassette_player",V(.016,0,0),0,1.36,p)
  player3.rotation.x=-PI/2
 elif id=="cup":
  var cup=furnishing("cup",V(0,-.059,0),0.,.118,p,false)
  if p.get_parent()==hand or p!=pickup.get(id):
   for saucer in cup.find_children("plate*","MeshInstance3D",true,false):saucer.visible=false
 else:
  piece("card",p,Vector3.ZERO,V(.098,.155,.003),ivory3).rotation.x=-PI/2

  mark(p,V(0,.006,.008),"أمن","STAFF",.00032,Color.BLACK).rotation.x=-PI/2

func tray(id,p,width,depth,high,title,body=false):
 var base=add(self,Node3D.new(),p)
 var frame=brushed if body else desk_wood
 piece("receptacle",base,V(0,0,-depth*.51),V(width+.04,high+.04,depth),frame)

 var slide=mobile(add(base,Node3D.new()))
 var bottom=-high*.5+.042
 piece("drawer" if not body else "slide",slide,V(0,bottom+.04,-depth*.5),V(width-.066,.12,depth),brushed)

 var hinge=add(slide,Node3D.new(),V(0,bottom,0))
 var front=add(hinge,Node3D.new(),V(0,-bottom,0))
 piece("lid",front,V(0,0,.007),V(width-.008,high-.007,.05),frame)
 handle_small(front,V(width*.16,.038,.105),width*.35)
 piece("card",front,V(-width*.252,0,.039),V(.211,.112,.014),paper)
 mark(front,V(-width*.252,0,.048),title,title,.00114,Color("42251c"))
 var collision=solid(front,V(width-.05,high-.027,.057),V(0,0,.014))
 solid(slide,V(width-.07,.05,depth),V(0,bottom,-depth*.5))
 var handle=V(.07,.033,.122)
 register(id,front,handle,"اسحب الدرج","Pull drawer",2.5)
 drawers[id]={"n":slide,"hinge":hinge,"tilt":.92 if body else .26,"travel":depth*.84,"want":0.,"v":0.,"f":0.,"w":width,"h":high,"empty":false}
 if body:
  if id in ["cold12","cold16","cold18"]:
   spill(slide,V(0,bottom+.103,-.77),int(id.right(2))%3,Vector2(width*.88,1.44))
 elif id.begins_with("drawer"):
  piece("rug",slide,V(0,bottom+.036,-.26),V(.725,.031,.375),dark3)

  if id=="drawer1":field_item("badge",V(-.151,bottom+.054,-.26),"بطاقة الأمن","staff badge",slide)
  if id=="drawer1":field_item("fuse",V(.147,bottom+.083,-.26),"مصهر احتياطي","spare fuse",slide)
 else:
  for j in 3:furnishing("medicoscopia_bottle2",V(-.251+j*.123,bottom+.017,-.417),j,.139,slide,false)
 if id=="cold14":
  piece("pillow",slide,V(0,bottom+.134,-.51),V(.805,.211,.52),ivory3)
  field_item("key",V(.12,bottom+.258,-.467),"مفتاح السجل","registry key",slide).scale=Vector3.ONE*1.45
  page("tag",V(-.15,bottom+.25,-.48),"بطاقة نقل","Transfer slip","الدرج ١٤. سوار نادر. سُجّل باسم سامر. نسختان لدى مكتب الطبيب في المشرحة.","Drawer 14. Nadir’s band. Entered as Samir. Two copies at the mortuary desk.",[72,73],slide)
 return slide

var burn_rig
var burn_wrist=-1
var burn_rest=Quaternion.IDENTITY
var echo_hand=0.
func mortuary_motion():
 if burn_wrist<0:return
 var distance=cam.global_position.distance_to(Vector3(-9.28,9.12,-28.87))
 if state=="play" and distance<2.6 and opt.shake and echo_hand==0. and not story.has("wrist"):
  echo_hand=time
  story.wrist=true
 if echo_hand<=0.:return
 var t=clampf((time-echo_hand)/1.63,0.,1.)
 var flick=sin(t*PI)*sin(t*PI)*(.34+.054*sin(t*34.))
 burn_rig.set_bone_pose_rotation(burn_wrist,Quaternion(Vector3.FORWARD,-flick)*burn_rest)
 if t>=1.:echo_hand=0.

func spare_fuse(p,at):
 var carrier=add(p,Node3D.new(),at)
 var cartridge=add(carrier,load("res://art/supply/cartridge.glb").instantiate())
 for mesh in cartridge.find_children("*","MeshInstance3D",true,false):
  var contact_metal=matte3("a1adb4",.7,.28)
  var ceramic=matte3("f6f7ec",.04,.26)
  mesh.material_override=contact_metal if str(mesh.name)=="nickel" else ceramic
 for a in [0.,PI]:
  var stamp=mark(carrier,V(0,0,.0178 if a==0 else -.0178),"10A  250V","10A  250V",.000184,Color("214053"),a)
  stamp.rotation.z=-PI/2
 return carrier

func spill(p,at,index,dims,horizontal=true):
 var decal=film_plane(p,at,dims)
 var pigment=ShaderMaterial.new()
 pigment.shader=preload("res://art/residue.gdshader")
 pigment.set_shader_parameter("shape",[preload("res://art/splat03.png"),preload("res://art/splat12.png"),preload("res://art/splat29.png")][index])
 pigment.set_shader_parameter("grit",preload("res://art/rusty_metal_02_Rough.jpg"))
 decal.material_override=pigment
 if horizontal:decal.rotation.x=-PI/2

func theatre(p):
 var unit=add(self,Node3D.new(),p)
 solid(unit,V(2.42,1.01,1.04),V(0,.505,0))
 piece("bedbase",unit,V(0,.476,0),V(2.42,.952,1.04),steel3)
 piece("worktop",unit,V(0,1.002,0),V(2.48,.108,1.04),brushed)

 furnishing("caged_hanging_light",V(0,2.39,0),0.,1.15,unit,false)
 table_lights.append(light(p+V(0,2.16,0),COLD,1.26,3.25))
 # The middle station remains clear for the intercom and specimen labels.
 var station=0 if p.x< -6 else (2 if p.x>0 else 1)
 if station==1:
  furnishing("medicoscopia_bottle2",V(-.88,1.057,-.2),.73,.27,unit,false)
  model("binder_notebook",V(.72,1.06,0),.23,.87,unit)
 else:
  var dir=1 if station==0 else -1
  var patient=cast_model("remains" if station==0 else "patient",V(dir*.896,1.159,.032*dir),dir*PI/2,1. if station==0 else 1.032,unit)
  patient.rotate_object_local(Vector3.RIGHT,-PI/2)
  pose(patient,"Rest",.17 if station==0 else 1.39)
  var rig=patient.find_children("*","Skeleton3D",true,false)[0]
  bend(rig,"head",V(.039,dir*.41,-.047))
  bend(rig,"l-shoulder",V(.043,0,.21 if station==0 else .058))
  bend(rig,"r-shoulder",V(.039,0,-.045 if station==0 else -.24))
  var cloth=patient.find_children("*","MeshInstance3D",true,false)[0]
  if station==0:
   var charred=material("burned_ground_01",Color("4d423d"),.37)
   charred.roughness=1.
   charred.metallic_specular=.056
   charred.normal_scale=1.38
   cloth.material_override=charred
  if cloth.get_blend_shape_count():cloth.set_blend_shape_value(0,1.)
  spill(unit,V(-.126*dir,1.059,.024),station,Vector2(1.31,.88))
  if station==0:
   burn_rig=rig
   burn_wrist=rig.find_bone("l-hand")
   if burn_wrist>=0:burn_rest=rig.get_bone_pose_rotation(burn_wrist)

  if station==2:
   unit.rotation.y=.39
   table_lights[-1].light_color=Color("f6c288")
  else:table_lights[-1].light_energy=.83
 contact(p,3.4,1.96)

func equip_building():
 catalog["carbon"]=["نسخة الطلب","Petition copy"]
 records["carbon"]=["أطلب تصحيح اسم المتوفى إلى نادر ناصر. سامر زائر. القرار: مرفوض.","Change the name of the deceased to Nadir Nasser. Samir was a visitor. Petition denied.",[76,77,78]]
 signed_copy=mobile(add(self,Node3D.new(),V(-1.46,1.016,HOME+.834)))
 page_text(signed_copy,"carbon")
 signed_copy.rotation=V(-PI/2,-.12,0)
 signed_copy.visible=false
 # Objects on the front desk and in the two optional waiting areas.
 counter_top(V(-2,0,-19),3.7)
 counter_top(V(-4.57,0,-19),1.45)
 model("desk_lamp_arm_01",V(-3.23,1.02,-19))
 bell=add(self,Node3D.new(),V(-1.55,1.024,-18.81))
 mobile(bell)
 bell_base=bell_model("service")

 register("bell",bell,V(0,.1,0),"اضغط جرس الاستقبال","Ring the reception bell")
 page("log",V(-2.48,1.03,-18.79),"سجل المناوبة","Shift report","٠٣:١٧. اختفى طلب النقل. راجعوا الكاميرا ٣. مصهر الطوارئ في أدراج الأمن بالقبو. عجلة الصمام بالمغسلة.","03:17. Transfer request missing. Check camera 03. Spare fuse in a Security drawer downstairs. Valve wheel taken to Laundry.",[8])
 counter_top(V(2.5,0,-24.35),1.69)
 furnishing("office",V(2.5,1.022,-24.4),0.,.39,self,false)
 register("phone",self,V(2.5,1.28,-24.19),"سماعة الهاتف","Use telephone")
 plaque(V(2.5,2.3,-24.85),0,"تحويلة ١٤","Extension 14",1.38)
 for j in 3:
  var p=V(-7.74-2.14*j,0,-18.83)
  model("modern_arm_chair_01",p)
  solid(self,V(1.05,.94,.88),p+Vector3.UP*.48)
 moving["rock"]=model("Rockingchair_01",V(-12,0,-12.1),2.38)
 solid(self,V(.78,1.13,.77),V(-12,.565,-12.1))
 solid(self,V(.57,2.,.61),V(-8.26,1,-10.51))
 model("vintage_grandfather_clock_01",V(-8.26,0,-10.51),PI)
 counter_top(V(-10,0,-15),2.24)
 page("letter",V(-10,1.031,-15),"رسالة لم تُرسل","Unsent letter","كانوا يطفئون نور الممر بعد الزيارة. كنت أجلس تحت النافذة كي يعرف أنني ما زلت هنا. أمّك.","They switched off the hall light after visiting hours. I sat under his window so he knew I was still here. Mum.",[118,119])
 # Security desk, fuse holder, switch and generator.
 counter_top(V(-9.75,-4,-20.07),3.42)
 build_monitors()
 var cabinet=V(-7.23,-4,-19.94)
 for j in 3:tray("drawer"+str(j),cabinet+V(0,.216+j*.342,0),.92,.68,.323,str(j+1))
 solid(self,V(1.,1.117,.68),cabinet+V(0,.556,-.355))
 piece("worktop",self,cabinet+V(0,1.093,-.328),V(1.014,.06,.765),brushed)
 piece("plating",self,cabinet+V(0,1.25,-.68),V(1.04,.335,.12),desk_wood)
 plaque(cabinet+V(0,1.25,-.57),0,"الاحتياطي","SPARES",1.01)
 counter_top(V(-12.1,-4,-20.07),.98)
 model("vintage_radio_transceiver",V(-12.1,-2.965,-20.1),0,.46)
 model("portable_generator",V(-1.09,-4,-29.54),.19,1.38)
 solid(self,V(1.72,1.25,1.05),V(-1.09,-3.39,-29.54))
 # Steam feed and return terminate in the risers on both sides of the room.
 for j in 2:
  var x=4.81+j*.54
  var top=V(x,-.54,-30.63)
  var end=V(x,-.54,-21.36)
  pipe_run(self,top,end,.086,brushed)
  for point in [top,end]:
   pipe_run(self,point,V(x,-4,point.z),.082,steel3)
   pipe_run(self,point-V(0,.104,0),point+Vector3.UP*.1,.103,brass3)
  for z in [-22,-24.94,-27.9,-30.06]:pipe_run(self,V(x,-.61,z),V(x,-.39,z),.045,steel3)
 counter_top(V(-.2,-4,-25.9),2.69)
 field_item("crowbar",V(-.26,-2.956,-25.66),"كروبار","crowbar")
 model("metal_toolbox",V(-1,-2.946,-26.11),0,.78)
 var panel3=add(self,Node3D.new(),V(1.73,-2.5,-30.79))
 var power_box=mobile(model("power_box_01",V(3.43,-2.50,-30.79),0,3.55))
 furnishing("tool_cart",V(-1.61,-4,-27.23),1.44,.93)
 furnishing("metal_tool_chest",V(.72,-2.979,-26.18),0.,.268,self,false)
 for tool in ["pliers","screwdriver"]:
  var obj=field_item(tool,V(0,-2.957,-25.58),"كمّاشة" if tool=="pliers" else "مفكّ","Pliers" if tool=="pliers" else "Screwdriver")
  obj.rotation.x=PI/2
  obj.rotation.y=PI/2
 piece("panelbox",panel3,Vector3.ZERO,V(.84,.88,.257),steel3)
 for i in 3:
  var x=(i-1)*.211
  piece("selector",panel3,V(x,0,.126),V(.177,.52,.082),ink)
  if i!=1:spare_fuse(panel3,V(x,0,.194))
 relay=mobile(spare_fuse(panel3,V(0,0,.194)))
 moving.broken=mobile(spare_fuse(panel3,V(0,0,.194)))
 for child in moving.broken.find_children("*","MeshInstance3D",true,false):child.material_override=dark3
 moving.cover=mobile(add(panel3,Node3D.new(),V(-.404,0,.252)))
 piece("panel",moving.cover,V(.405,0,0),V(.81,.8,.037),brushed)
 piece("push",moving.cover,V(.718,0,.025),V(.079,.079,.031),brass3)
 mark(moving.cover,V(.385,.103,.025),"مصهر الطوارئ","FUSES",.00149,Color.BLACK)
 register("insert",panel3,V(0,0,.247),"ركّب المصهر","Fit the fuse")
 moving["switch"]=power_box.find_child("isolate",true,false)
 register("switch",power_box,V(.044,-.111,.044),"اسحب القاطع","Pull main switch")
 plaque(V(2.97,-1.36,-30.84),0,"لوحة الطوارئ","Emergency power",1.58)
 # Children's ward. One pair of beds is marked with transposed names.
 for j in 4:
  var p=V(-6.43-1.955*j,4,-18.19)
  var bed_height=[.91,.934,.96,.93][j]
  p.z+=[-.21,.0,-.12,.16][j]
  furnishing("adjustable-hospital-bed",p,[-.047,.027,0.,.079][j],bed_height,self,false)
  solid(self,V(1.09,.748,2.14),p+Vector3.UP*.374)
  if j==1:furnishing("folded_clothes",p+V(.11,.77,.52),.27,.18,self,false)
  contact(p,1.73,3.22)
  plaque(V(p.x,5.764,-19.857),0,str(12+j),str(12+j),.734)
  if j==2:
   field_item("band",p+V(0,.805,.63),"سوار نادر","Nadir’s wristband")
   light(p+V(0,1.62,.45),WARM,1.02,2.8)
 model("wheelchair_01",V(-13.1,4,-12),1.28)
 solid(self,V(1.,.96,.81),V(-13.1,4.48,-12))
 counter_top(V(-7.65,4,-12.2),2.62)
 field_item("recording",V(-7.2,5.041,-12.09),"مسجّل الممرّضة","nurse recorder")
 model("binder_notebook",V(-8.28,5.03,-12.23))
 counter_top(V(-7,4,-23.32),3.75)
 model("vintage_electric_kettle",V(-8,5.024,-23.34))
 field_item("cup",V(-6.67,5.082,-23.14),"كوب قهوة","coffee mug")
 for k in 2:
  model("dining_chair_02",V(-8.4+k*1.57,4,-20.67),PI)
  solid(self,V(.59,.9,.57),V(-8.4+k*1.57,4.45,-20.67))
 for j in 3:
  var p=V(-8.73+j*2.35,4,-29.72)
  for d in [0,1]:
   model("wooden_bookshelf_worn",p+V(0,0,d*.66),PI*d)
  solid(self,V(1.69,2.23,1.31),p+V(0,1.113,.32))
 counter_top(V(1,4,-30.42),3.4)
 model("desk_lamp_arm_01",V(2.19,5.024,-30.61))
 desk_lamps["records"]=light(V(2.1,5.67,-30.48),WARM,1.35,2.65)
 page("file",V(.95,5.033,-30.12),"أمر النقل","Transfer order","نادر ناصر. السوار ١٤. نُقل من السرير ١٤ إلى البراد ١٤. مفتاح سجلّ الوفيات مع متعلقاته. احتفظ بنسخة من طلب الأم.","Nadir Nasser. Band 14. Bed 14 to cold drawer 14. Registry key with personal effects. Keep a copy of the mother’s petition.",[76,77,78])
 barricade()
 # Mortuary with real sliding trays and washable workstations.
 for j in 4:
  model("dining_chair_02",V(-9.66+1.31*j,8,-17.5),PI)
  solid(self,V(.6,.95,.6),V(-9.66+1.31*j,8.475,-17.5))
 for i in 12:
  var number=10+i
  var p=V(-6.27+(i%6)*1.177,8.675+floori(i/6.)*.923,-35.77)
  tray("cold"+str(number),p,1.135,2.032,.883,str(number),true)
 solid(self,V(7.14,2.6,2.066),V(-3.32,9.3,-36.935))
 plaque(V(-3.32,10.56,-35.814),0,"حفظ الجثامين","Cold storage",1.78)
 for x in [-9.28,-3.18,4.27]:
  theatre(V(x,8,-27.91 if x>0 else -28.87))
  if x!= -3.18:cart(add(self,Node3D.new(),V(x+1.35,8,-30.12)),int(x>0))

 counter_top(V(6.26,8,-35.67),3.94)
 model("desk_lamp_arm_01",V(7.49,9.02,-35.65))
 radiograph(self,V(6.56,9.94,-37.76))
 var book=add(self,Node3D.new(),V(5.87,9.047,-35.42))
 piece("binder",book,Vector3.ZERO,V(.57,.067,.37),dark3)
 piece("pageblock",book,V(0,.04,0),V(.54,.017,.354),paper)
 mark(book,V(0,.05,0),"سجلّ الوفيات   •   ١٤","DEATH REGISTER   /   14",.00054,Color.BLACK).rotation.x=-PI/2
 var lid=mobile(add(book,Node3D.new(),V(-.282,.065,0)))
 piece("binder",lid,V(.282,0,0),V(.565,.024,.386),dark3)
 mark(lid,V(.28,.014,0),"سجل الوفيات","Death register",.00071).rotation.x=-PI/2
 piece("catch",lid,V(.544,.016,0),V(.051,.013,.082),brass3)
 moving["lid"]=lid
 var comparison=mobile(add(book,Node3D.new(),V(-.176,.074,.077)))
 item_shape(comparison,"band")
 moving["comparison"]=comparison
 register("register",book,Vector3.ZERO,"افتح سجل الوفيات","Unlock the death register")
 light(V(7.39,9.65,-35.49),WARM,1.21,3.15)
 plaque(V(5.68,10.84,-37.84),0,"سجل الوفيات","REGISTRY")
 doctor=actor("doctor",V(2,4,-12),0)
 runner=shadow_actor()
 pursuer=shadow_actor()
 var locker=mobile(add(self,Node3D.new(),V(-2.35,4.,-23.53)))
 var oak=matte3("735039",.05,.51)
 oak.albedo_texture=preload("res://art/shift/oak.jpg")
 var ratio=Vector3.ONE*.0105
 var origin=V(-.0074,.00735,-.333)
 imported_part(locker,"closet",origin,ratio,oak)
 imported_part(locker,"right",origin,ratio,oak)
 closet_hinge=add(locker,Node3D.new(),V(-.46,0,.329))
 imported_part(closet_hinge,"left",origin-closet_hinge.position,ratio,oak)
 closet_hinge.rotation.y=-.43
 solid(locker,V(.971,2.11,.66),V(0,1.055,0))
 register("hide0",locker,V(-.11,1.26,.526),"اختبئ","Hide",2.69)
 double_actor=actor("samir",V(-.1,8,-33.16),0,1.06)
 var twin=double_actor.find_children("*","MeshInstance3D",true,false)[0]
 var scars=ShaderMaterial.new()
 scars.shader=preload("res://art/shift/skin.gdshader")
 scars.set_shader_parameter("skin",preload("res://art/cast/m017_head_color.jpg"))
 scars.set_shader_parameter("bumps",preload("res://art/cast/m017_head_normal.jpg"))
 scars.set_shader_parameter("transfer",preload("res://art/shift/stain.webp"))
 scars.set_shader_parameter("crust",preload("res://art/burned_ground_01_Rough.jpg"))
 scars.set_shader_parameter("drops",preload("res://art/splat12.png"))
 twin.set_surface_override_material(1,scars)
 blade=add(self,Node3D.new())
 var tool=add(blade,preload("res://art/shift/scalpel.glb").instantiate(),V(.283,-.237,-.152))
 tool.scale=Vector3.ONE*.0000006
 for part in tool.find_children("*","MeshInstance3D",true,false):part.material_override=matte3("e6e9e9",.71,.19)
 blade.visible=false
 hall_ghost=actor("mother",V(-9.3,8,-16.32),PI,.975)

 for n in [doctor,runner,double_actor,hall_ghost]:n.visible=false

var equipped={"torch":0}
var paper_view
var pry_age=0.
var pry_started=false
var pry_id=""
var pry_tool
var runner_time=-1.
var shake_age=0.
var page_scale=1.36
var fallers=[]

func toggle_torch():
 if held_id()=="uv":uv_on=not uv_on
 else:
  flashlight=not flashlight
  if flashlight:equip("torch")

func owns_light():return "torch" in bag

func clear_action():
 stop_ring()
 if is_instance_valid(flight):flight.stop()
 if is_instance_valid(closet_hinge):closet_hinge.rotation.y=-.43
 chase_path.clear()
 uv_on=true
 for tv in monitors:
  tv.snow=0.
  tv.caption.visible=true
  tv.stamp.visible=true
  tv.screen.material_override.set_shader_parameter("tuning",false)
 surge=-1.
 stalk=""
 if is_instance_valid(pursuer):pursuer.visible=false
 if is_instance_valid(blind):blind.visible=false
 guide.task=""
 if is_instance_valid(signed_copy):signed_copy.visible=false
 if is_instance_valid(strike):
  strike.visible=false
  for n in splinters:n.visible=false
  for j in city_exit.size():city_exit[j].position.x=(2*j-1)*.631
  farewell.visible=false
  clear_visions()
 kick_age=-1.
 latch_age=0.
 for n in [runner,doctor,double_actor,hall_ghost]:
  if is_instance_valid(n):n.visible=false
 for n in fallers:
  if is_instance_valid(n):n.queue_free()
 fallers.clear()
 if is_instance_valid(pry_tool):pry_tool.visible=false
 pry_id=""
 pry_age=0.
 closeup=false
 runner_time=-1.
 echo_seen=false
 dark_beat=0.
 shake_age=0.
 danger=0.
 flash_fx=0.
 noise=0.
 hold_alert=0.
 loud_time=0.
 if is_instance_valid(paper_view):paper_view.visible=false

func save(slot="auto"):
 if kick_age>=0 or stalk!="":return
 if slot=="auto":
  save_age=0.
  mark_until=time+1.4
  saved_mark.text=t("تم الحفظ","Saved")
 writefile(slot,snapshot())

func snapshot():
 var x=player.position
 if x.z< -25. and absf(x.x)<3. and absf(x.y)<1. and story.has("named"):x.z=-23.75
 var opened={}
 for id in doors:opened[id]=[doors[id].goal,doors[id].swing]
 var ext={}
 for id in drawers:ext[id]=drawers[id].want
 return {"version":8,"run":active_id,"intro":state=="intro","story":story,"bag":bag,"selected":held_id(),"x":x.x,"y":x.y,"z":x.z,"stage":stage,"facing":facing,"pitch":pitch,"flash":flashlight,"doors":opened,"drawers":ext,"date":Time.get_datetime_string_from_system(false,true)}

const SEAT_FACING=[1,3,2]
func aligned(i):
 return int(story.get("seat"+str(i),0))==SEAT_FACING[i]

func turn_seat(id):
 var i=int(id.right(1))
 story[id]=(int(story.get(id,0))+1)%4
 audio("Gate_Open",-20,false,1.31,seats[i].position)
 if aligned(i):
  audio("click",-8,false,.82+.12*i,seats[i].position)
  if aligned(0) and aligned(1) and aligned(2):
   story.seats=true
   audio("latch",-8,false,.76,V(0,1.13,-9))
   info("صدر صوت من مقبض الباب.","The door handle just clicked.")
  else:info("ثبت الكرسي.","The chair clicked into place.")
 save()

func compartment(id):
 return story.get("locations",{}).get(id,"drawer1" if id in ["badge","fuse"] else "cold14")

# Only reachable supports, never crossing a locked boundary. Bed 14 still
# carries the band. The tablet, ward notes and telephone clues keep their meaning.
const ON_SUPPORT={
 "band":[-10.34,-10.51,-10.19],
 "recording":[-7.2,-6.91,-7.69],
 "cup":[-6.67,-6.27,-6.02],
 "reel":[-6.58,-6.18,-6.87],
 "handle":[-9.46,-9.85,-9.61],
 "slide":[11.225,10.94,11.38],
 "uv":[0.,-.28,.28]
}
func dress_run(fresh):
 if fresh:
  var slots=["drawer0","drawer1","drawer2"]
  slots.shuffle()
  story.locations={"badge":slots[0],"fuse":slots[1],"key":["cold10","cold11","cold13","cold14","cold15"].pick_random(),"stamp":[-.28,.26].pick_random(),"tool":randf_range(-.12,.36)}
 var available=[-11.2,-8.32,-10.26,-9.27]
 available.shuffle()
 if not story.has("locations"):story.locations={}
 for id in ["screwdriver","pliers"]:
  if not story.locations.has(id):story.locations[id]=available.pop_back()
  pickup[id].position=V(story.locations[id],-2.95,-19.61)
 if story.has("power") or story.has("insert") or story.has("previous"):
  story.cover=true
  story.extracted=true
  if story.has("power") or story.has("previous"):story.generator=true
 for name in ON_SUPPORT:
  var choices=ON_SUPPORT[name]
  if fresh:story.locations[name]=choices.pick_random()
  pickup[name].position.x=story.get("locations",{}).get(name,choices[0])
 for id in ["badge","fuse","key"]:
  var dest=compartment(id)
  if pickup[id].get_parent()!=drawers[dest].n:pickup[id].reparent(drawers[dest].n,false)
  if id=="key":pickup[id].position.y=-.4415+.042+(.26 if dest=="cold14" else .11)
 pickup.seal.position.x=story.get("locations",{}).get("stamp",.264)
 pickup.crowbar.position.x=story.get("locations",{}).get("tool",-.26)
 for i in 3:seats[i].rotation.y=int(story.get("seat"+str(i),0))*PI*.5
 if story.has("entered"):story.seats=true

func start_run(d={}):
 if is_instance_valid(ward_window):ward_window.material_override=pane
 blade.visible=false
 safe_eye=Vector3.INF
 recovery=0.
 moving.memory.visible=false
 if burn_wrist>=0:burn_rig.set_bone_pose_rotation(burn_wrist,burn_rest)
 echo_hand=0.
 check_cast_in=0.
 stranger.position=V(0,0,-7.35)
 stranger.rotation.y=PI
 moving.rock.rotation.x=0.
 if d.is_empty():active_id=allocate_run()
 elif str(d.get("run","")).trim_prefix("run").is_valid_int():active_id="run"+str(int(str(d.run).trim_prefix("run")))
 if touch_mode:
  pad.cancel()
  pad.sprint=false
  pad.crouch=false
 clear_action()
 close_feed()
 stop_mic()
 silence()
 events.clear()
 focus=""
 story=d.get("story",{}).duplicate(true)
 bag=d.get("bag",[]).filter(func(id):return not records.has(id))
 bag_press.clear()
 belt_offset=-1
 restore_drops()
 dress_run(d.is_empty())
 scheduler.index_targets(targets)
 stage=int(d.get("stage",0))
 facing=d.get("facing",0.)
 pitch=d.get("pitch",0.)
 flashlight=d.get("flash",false)
 gear=equipped.get(d.get("selected","torch"),0)
 if bag.size() and not held_id() in bag:gear=equipped[bag[0]]
 show_gear=gear
 tool_timer=0.
 player.position=V(d.get("x",0),d.get("y",.035),d.get("z",10.9))
 player.velocity=Vector3.ZERO
 player.reset_physics_interpolation()
 stamina=4.
 exhausted=false
 lag=Vector2.ZERO
 crouch=0.
 timer=0.
 scare=0.
 cooldown=0.
 hint_time=0.
 reveal=1. if stage else 0.
 save_age=0.
 mark_until=0.
 menu.visible=false
 home_door.rotation.y=1.31
 pull_handle(home_door,0.)
 son.visible=true
 sleeper.visible=false
 mom.visible=true
 mom.position=V(1.47,0,HOME+1.57)
 mom.rotation=V(0,-1.16,0)
 son.rotation=V(0,1.85,0)
 son.position=V(0,0,HOME+2.07)
 stranger.visible=false
 clocklight.light_energy=.17
 dawn.light_energy=0.
 veil.color=Color.BLACK
 for id in doors:
  var b=doors[id]
  var stored=d.get("doors",{}).get(id,[1. if id=="start" and not stage else 0.,1.])
  b.goal=0. if id=="start" and story.has("sealed") else stored[0]
  b.phase=b.goal
  b.swing=stored[1]
  b.turn=0.
  b.leaf.rotation.y=.57 if id=="start" and not stage else b.phase*1.52*b.swing
  pull_handle(b.leaf,0.)
 for id in drawers:
  var slide=drawers[id]
  slide.want=d.get("drawers",{}).get(id,1. if id in ["cold12","cold18"] else 0.)
  slide.f=slide.want
  slide.v=0.
  slide.n.position.z=slide.travel*slide.f
  slide.hinge.rotation.x=slide.tilt*smoothstep(.04,.77,slide.f)
 for i in 4:
  nails[i].position=nails[i].get_meta("rest")
  nails[i].visible=not story.has("nail"+str(i))
 for i in 2:planks[i].visible=not freed(i)
 state="intro" if d.is_empty() or d.get("intro",false) else "play"
 if d.is_empty():save()
 runner.visible=false
 if doors.plant.goal>0:story.passed=true
 runner.position=V(.25,-4,-23.71)
 double_actor.position=V(-.12,8,-33.16)
 doctor.position=V(2,4,-12)
 patrol=0
 actor_target=doctor.position
 air_time=18.
 danger_clock=0.
 restore_case(d)
 refresh_items()
 refresh_power()
 if not touch_mode:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func wake():
 state="play"
 silence()
 events.clear()
 timer=0
 reveal=0
 veil.color=Color.BLACK
 say(3)
 if touch_mode:info("اسحب يسار الشاشة للمشي ويمينها للنظر. وجّه النقطة واضغط استخدام.","Drag left to walk, right to look. Aim the dot and tap Use.",6)
 else:info("تحرّك WASD     •     تفاعل E     •     المصباح F     •     الحقيبة Tab","WASD   Move     •     E   Interact     •     F   Light     •     Tab   Bag",6)
 save()

func door_scene():
 var s=timer
 var goal=V(0,1.25,-9)
 var from=cam.position
 var dir=(goal-from).normalized()
 var tr=smoothstep(.0,.68,s)
 cam.quaternion=door_from.slerp(Basis.looking_at(dir).get_rotation_quaternion(),tr)
 cam.fov=lerpf(opt.fov,opt.fov-8.,smoothstep(.0,.67,s)*(1.-smoothstep(1.25,1.86,s)))
 pull_handle(portals[0],smoothstep(.26,.58,s)*(1.-smoothstep(1.11,1.37,s)))
 portals[0].rotation.y=.57*(1.-smoothstep(.43,1.19,s))
 if once("knob",.41):audio("click",-12,false,.9,V(.6,1.13,-9))
 if once("slam",1.14):audio("slam",-10,false,.84,V(0,1,-9))
 if s>1.82:
  state="play"
  facing=cam.rotation.y
  pitch=cam.rotation.x
  stage=1
  doors.start.goal=0.
  doors.start.phase=0.
  timer=0.
  save()

# Wrist-relative handle anchor and tool orientation.
const GRIP={
 "pliers":[Vector3(0,-.06,0),Vector3(-1.51,.02,.15)],
 "screwdriver":[Vector3(0,-.024,0),Vector3(-1.57,0.,0.)],
 "crowbar":[Vector3(.158,0,0),Vector3(0,-1.57,0.)],
 "key":[Vector3(.04,0,0),Vector3(0,-1.33,.81)],
 "reel":[Vector3(.115,0,0),Vector3(.22,-.13,.06)],
 "band":[Vector3(.071,0,0),Vector3(.23,-.21,.04)],
 "badge":[Vector3(.032,.0,.054),Vector3(1.47,-.135,.19)],
 "recording":[Vector3(.069,0,.059),Vector3(1.14,0,.12)],
 "cup":[Vector3(.084,.003,0),Vector3(.03,-.06,.08)],
 "fuse":[Vector3(-.018,0,0),Vector3(0,1.57,.0)],
 "handle":[Vector3(.099,0,0),Vector3(.18,-.21,.04)],
 "slide":[Vector3(.076,0,.049),Vector3(1.50,-.13,.14)],
 "seal":[Vector3(0,0,.036),Vector3(-1.32,0,-.31)],
 "uv":[Vector3(-.037,0,0),Vector3(0,-1.57,0)]}

func make_belt():
 catalog["torch"]=["مصباح","Flashlight"]
 for id in catalog:
  if id=="torch" or id in records:continue
  var h=add(hand,Node3D.new())
  equipped[id]=handles.size()
  handles.append(h)
  item_shape(h,id)
  var grip=GRIP[id]
  h.rotation=grip[1]
  h.position=-(h.basis*grip[0])
  if id=="uv":h.scale=Vector3.ONE*.78;h.position=V(-.004,.003,-.027)
  if id in ["pliers","recording","reel"]:h.scale=Vector3.ONE*{"pliers":.86,"recording":.76,"reel":.63}[id];h.position=-(h.basis*grip[0])
  poses[equipped[id]]=load("res://art/hands/"+id+".obj")
  for m in h.find_children("*","VisualInstance3D",true,false):
   m.layers=1024
   m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 action_stripe=rect(ui,0,0,4,43,Color("edc14c"))
 objective.add_theme_constant_override("outline_size",5)
 objective.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 bag_ui=add(ui,Control.new())
 for i in 5:
  var slot=item_tile(bag_ui,58. if i in [0,4] else 69.)
  if i in [0,4]:
   var fade=ShaderMaterial.new()
   fade.shader=preload("res://art/fringe.gdshader")
   fade.set_shader_parameter("reverse",i==0)
   for child in slot[0].get_children():child.material=fade
  belt.append(slot)

func item_tile(parent,edge):
 var field=add(parent,Control.new())
 field.size=Vector2(edge,edge)
 field.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var plate=rect(field,0,0,edge,edge,Color("071316e6"))
 var edge_line=rect(field,0,edge-3,edge,3,GOLD)
 var img=add(field,TextureRect.new())
 img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 img.mouse_filter=Control.MOUSE_FILTER_IGNORE
 place(img,6,3,edge-12,edge*.67)
 var caption=textlabel(field,"",2,edge*.681,edge-4,edge*.25,16 if edge>100 else 13)
 caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
 caption.clip_text=true
 return [field,edge_line,caption,img,plate]

var pocket_photos={}
func set_tile(slot,id,on):
 var label=t(catalog[id][0],catalog[id][1])
 if not pocket_photos.has(id):pocket_photos[id]=load("res://art/icons/"+id+".png")
 if slot[2].text!=label:
  slot[3].texture=pocket_photos[id]
  var size=17 if slot[0].size.x>100 else 14
  while size>10 and font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>slot[0].size.x-6:size-=1
  slot[2].add_theme_font_size_override("font_size",size)
  slot[2].text=label
 slot[1].visible=on
 slot[2].modulate=Color("f7da99") if on else Color("cedeeb")
 slot[4].color=Color("392b1bdc") if on else Color("041016bd")

func update_belt():
 var dims=get_viewport().get_visible_rect().size
 place(objective,dims.x-644,15,623,55)
 place(action_stripe,dims.x-4,24,4,36)
 action_stripe.visible=state=="play" and not closeup
 bag_ui.visible=state=="play" and stalk=="" and bag.size()>0 and not closeup and kick_age<0
 if not bag_ui.visible:return
 var center=bag.find(held_id())
 var count=mini(3,bag.size())
 var start=clampi(center-1 if belt_offset<0 else belt_offset,0,bag.size()-count)
 bag_ui.position=Vector2(roundf((dims.x-(count*74.-5.))*.5),dims.y-81)
 for i in 5:
  var slot=belt[i]
  var index=start+i-1
  var field=slot[0]
  field.visible=index>=0 and index<bag.size()
  if not field.visible:continue
  field.position=Vector2(-63 if i==0 else (i-1)*74,6 if i in [0,4] else 0)
  field.set_meta("item",bag[index])
  if i in [0,4]:
   slot[4].material.set_shader_parameter("left",field.global_position.x/dims.x)
   slot[4].material.set_shader_parameter("width",58./dims.x)
  set_tile(slot,bag[index],index==center)

func held_id():
 return equipped.find_key(gear) if bag.size() else ""

func equip(id):
 if not id in bag:
  if bag.size() and not held_id() in bag:gear=equipped[bag[0]]
  return
 belt_offset=-1
 gear=equipped[id]
 if id=="uv":uv_on=true
 tool_timer=.45
 audio("click",-22,false,1.42)

func shift_bag(k):
 if bag.size():equip(bag[posmod(bag.find(held_id())+k,bag.size())])

func inventory():
 if stalk!="":return
 bag_buttons.clear()
 state="inventory"
 panel(t("المقتنيات","Belongings"))
 if bag.is_empty():textlabel(menu,t("الحقيبة فارغة","Nothing collected yet"),340,265,600,80)
 var cols=8
 for i in bag.size():
  var id=bag[i]
  var col=i%cols
  var row=floori(i/float(cols))
  var offset=64+(cols-mini(cols,bag.size()-cols*row))*72
  var b=btn("",offset+col*144,134+row*143,134,134,func():pass,id==held_id())
  bag_buttons[id]=b
  var tile=item_tile(b,128.)
  tile[0].position=Vector2(3,3)
  set_tile(tile,id,id==held_id())
  b.tooltip_text=t(catalog[id][0],catalog[id][1])
 textlabel(menu,t("المس لحمل الغرض، واضغط مطوّلًا لإسقاطه","Tap to hold   ·   Long press to drop"),150,562,980,44,18,GOLD)
 btn(t("عودة","Back"),458,621,364,55,back)

func inspect_item(id):
 back()
 equip(id)
 if id in records:read_page(id)
 if id=="recording":play_recording()

func read_page(id):
 if is_instance_valid(paper_view):
  signs=signs.filter(func(row):return row[0].get_parent()!=paper_view)
  paper_view.queue_free()
 paper_view=add(cam,Node3D.new(),V(0,.0,-.43))
 page_text(paper_view,id)
 for n in paper_view.get_children():
  if n is MeshInstance3D:
   var treatment=n.material_override.duplicate()
   treatment.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   treatment.uv1_world_triplanar=false
   treatment.uv1_scale=Vector3.ONE/.32
   treatment.emission_enabled=false
   if n.scale.y>.2:treatment.albedo_color=Color("f6f7f4")
   n.material_override=treatment
  if n is Label3D:
   n.shaded=false
   n.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
   n.modulate=n.modulate.darkened(.13)
   n.outline_size=1
   n.outline_modulate=Color("261b13")
   n.position.z+=.001
 for m in paper_view.find_children("*","VisualInstance3D",true,false):
  m.layers=1024
  m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 page_scale=1.36
 closeup=true
 if not records[id][2].is_empty():one_audio("paper"+id,records[id][2])

func play_recording():
 if story.has("listened"):return
 recorded([74,75,59,91] if not story.has("sync") else [74,75,92,93,94,95])
 story.listened=true
 save()

func refresh_items():
 loose_torch.visible=not owns_light() and not story.get("drops",{}).has("torch")
 flash_glow.light_energy=1.94 if loose_torch.visible else 0.
 for id in pickup:pickup[id].visible=id in records or not story.has(id)
 moving["lid"].rotation.z=PI*.97 if story.has("unsealed") else 0.
 moving["comparison"].visible=story.has("matched")
 relay.visible=story.has("insert")
 moving.cover.rotation.y=-1.67 if story.has("cover") else 0.
 moving.broken.visible=not story.has("extracted")
 moving["switch"].rotation.x=-.57 if story.has("power") and not story.has("blackout") else .48

func _input(e):
 if state=="caught_scene":return
 if not is_instance_valid(loader) or loader.active or state=="loading":return
 if stalk!="" and state=="play":
  if e is InputEventKey and e.pressed and e.physical_keycode in [KEY_G,KEY_TAB]:return
 if state=="reel":
  if reel_input(e):get_viewport().set_input_as_handled()
  return
 if bag_input(e):
  get_viewport().set_input_as_handled()
  return
 if touch_mode and is_instance_valid(pad):
  if e is InputEventScreenTouch or e is InputEventScreenDrag:
   if pad.handle(e):get_viewport().set_input_as_handled()
   return
  if e is InputEventMouseButton or e is InputEventMouseMotion:return
 var key=e.physical_keycode if e is InputEventKey and e.pressed and not e.echo else 0
 var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
 var wheel=0
 if e is InputEventMouseButton and e.pressed:
  if e.button_index==MOUSE_BUTTON_WHEEL_UP:wheel=1
  if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:wheel=-1
 if closeup:
  if key in [KEY_ESCAPE,KEY_R,KEY_E,KEY_TAB] or click:
   closeup=false
   paper_view.visible=false
   refresh_items()
  elif wheel:page_scale=clampf(page_scale+.09*wheel,1.05,1.85)
  elif e is InputEventMouseMotion:
   paper_view.rotation.y=clampf(paper_view.rotation.y+.003*e.relative.x,-.61,.61)
   paper_view.rotation.x=clampf(paper_view.rotation.x+.003*e.relative.y,-.56,.56)
  return
 if state=="hint":
  if key in [KEY_ESCAPE,KEY_H,KEY_E,KEY_SPACE] or click:
   prev="play"
   resume()
  return
 if key==KEY_ESCAPE:
  if state=="rights":credits();return
  if state=="menu":return
  if state in ["done","credits"]:main_menu()
  elif state in ["play","intro","door","ending"]:pause_menu()
  elif state=="choice":resolve_choice("call",2)
  elif state=="clock":prev="play";resume()
  else:back()
  return
 if state=="inventory" and key==KEY_TAB:back();return
 if state=="intro" and key==KEY_SPACE:wake();return
 if state!="play" or pry_id!="" or kick_age>=0:return
 if e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
  var motion=e.relative*opt.sens*.000044
  facing-=motion.x
  pitch=clampf(pitch-motion.y*(1 if not opt.invert else -1),-1.42,1.42)
  lag=(lag+e.relative*.16).limit_length(48)
 if key==KEY_E or click:
  if Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  else:interact(focus)
 elif key==KEY_G:drop_object(held_id())
 elif key==KEY_TAB:inventory()
 elif key==KEY_F and owns_light():
  toggle_torch()
  audio("click",-14,false,1.51)
 elif key==KEY_H:direction_hint()
 elif key==KEY_R:
  if held_id() in records:read_page(held_id())
  elif held_id()=="recording":play_recording()
 elif key==KEY_F5:save()
 elif wheel:shift_bag(-wheel)
 elif key>=KEY_1 and key<=KEY_9 and key-KEY_1<bag.size():equip(bag[key-KEY_1])

func freed(i):
 return story.has("nail"+str(2*i)) and story.has("nail"+str(2*i+1))

func barricade():
 for i in 2:
  var center=V(1,5.024+i*.642,-23.73)
  var plank=mobile(piece("stock",self,center,V(2.07,.197,.082),desk_wood))
  plank.rotation.z=.074 if i else -.104
  planks.append(plank)
  for j in 2:
   var p=plank.global_position+plank.global_basis.orthonormalized()*V(.772*(2*j-1),0,.057)
   var screw=mobile(add(self,Node3D.new(),p))
   var iron=add(screw,preload("res://art/shift/nail.glb").instantiate(),V(0,0,-.034))
   iron.rotation.x=PI/2
   iron.scale=Vector3.ONE*.092
   for mesh in iron.find_children("*","MeshInstance3D",true,false):mesh.material_override=matte3("a99b84",.77,.36)

   screw.set_meta("rest",p)
   register("nail"+str(nails.size()),screw,Vector3.ZERO,"انزع المسمار","Pry out nail",2.32)
   nails.append(screw)
 pry_tool=mobile(add(self,Node3D.new()))
 item_shape(pry_tool,"crowbar")
 pry_tool.visible=false

func advance_pry(dt):
 if pry_id=="":return
 var held=pry_started or (pad.held.values().has("use") if touch_mode else (Input.is_physical_key_pressed(KEY_E) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)))
 if touch_mode:pad.queue_redraw()
 pry_age=clampf(pry_age+dt*(1. if held else -2.),0.,1.)
 pry_started=false
 if pry_age<=0.:
  nails[int(pry_id.right(1))].position=nails[int(pry_id.right(1))].get_meta("rest")
  pry_tool.visible=false
  pry_id=""
  return
 var index=int(pry_id.right(1))
 var n=nails[index]
 var u=smoothstep(.13,.74,pry_age)
 n.position=n.get_meta("rest")+V(0,.018*u,.172*u)
 pry_tool.rotation=V(0,-.84-.68*u,.13-.52*u)
 pry_tool.position=n.position-pry_tool.basis*V(-.395,.009,.146)
 if pry_age<.82:return
 n.visible=false
 story[pry_id]=true
 pry_id=""
 pry_tool.visible=false
 audio("key",-13,false,.94,n.position)
 var j=floori(index/2.)
 if freed(j):
  var source=planks[j]
  source.visible=false
  var b=add(self,RigidBody3D.new(),source.position)
  b.rotation=source.rotation
  b.mass=2.74
  b.collision_layer=4
  b.collision_mask=5
  b.continuous_cd=true
  var col=add(b,CollisionShape3D.new())
  col.shape=BoxShape3D.new()
  col.shape.size=source.scale
  piece("stock",b,Vector3.ZERO,col.shape.size,desk_wood).layers=128
  b.apply_central_impulse(V(.22,0,1.78))
  b.angular_velocity=V(-2.41,.2,-.48)
  fallers.append(b)
  audio("Gate_Open",-16,false,.97,b.position)
 save()

func required_key(id):
 match id:
  "start":return "" if stage and story.has("seats") and not story.has("sealed") else "seats"
  "security":return "" if story.has("bell") else "bell"
  "plant":return "" if "badge" in bag else "badge"
  "archive":return "" if freed(0) and freed(1) else "crowbar"
  "ward":return "" if story.has("power") else "power"
  "mortuary":return "" if story.has("file") and story.has("band") else "file"
  "exit":return "" if current_lead() in ["exit","departure"] else "register"
 return ""

func visible_to(a,b,exclude=[]):
 var query=PhysicsRayQueryParameters3D.create(a,b,1,exclude)
 var hit=get_world_3d().direct_space_state.intersect_ray(query)
 return hit.is_empty() or hit.position.distance_to(b)<.151

func usable(id):
 if stalk!="":return id.begins_with("hide") and stalk=="chase"
 if id.begins_with("hide"):return false
 if story.get("drops",{}).has(id):return true
 if id.begins_with("seat"):return stage==1 and not story.has("seats") and not aligned(int(id.right(1)))
 if id=="lamp1":return journey()=="still"
 if id=="torch":return not owns_light()
 if id=="handle" and story.has("fitted"):return false
 if id=="uv" and not story.has("cipher"):return false
 if id=="seal" and drawers.labdrawer.f<.65:return false
 if (id=="safe" or id.begins_with("wheel")) and story.has("cipher"):return false
 if id in ["echo0","echo2","echo3","echo5","echo7"] and story.has("answer"+id.right(1)):return false
 if id=="echo1" and story.has("vent"):return false
 if id=="phone" and story.has("call"):return story.has("amend")
 if id=="release":return story.has("named") and not story.has("appeal") and story.has("exit_open")
 if id=="start" and not stage:return not owns_light()
 if id.begins_with("nail") or id in pickup:
  if story.has(id) and id not in records:return false
  if id in ["badge","fuse","tag","key"] and drawers[compartment(id)].f<.65:return false
 if id=="insert" and story.has("insert"):return false
 if id=="switch" and story.has("power"):return journey()=="cutoff"
 return true

func find_target():
 focus=""
 var best=999.
 for id in scheduler.nearby(cam.position):
  var target=targets[id]
  var at=V(0,1.34,-8.92) if id=="start" and not stage else target[0].to_global(target[1])
  var delta=at-cam.position
  var squared=delta.length_squared()
  if squared>target[4]*target[4] or not usable(id):continue
  var dist=sqrt(squared)
  var align=delta.normalized().dot(-cam.basis.z)
  if align<.72:continue
  var diff=delta.cross(cam.basis.z).length()
  var allowed=.29 if id in pickup or id.begins_with("nail") or id in drawers else .57
  if id in doors:allowed=.84
  if id.begins_with("wheel") or id=="safe":allowed=.174
  if id.begins_with("tv"):allowed=.39
  if diff>allowed+maxf(0.,dist-1.6)*.09:continue
  var val=diff+dist*.082+(.23 if id in doors else (.07 if id in drawers else 0.))
  if val>=best or not visible_to(cam.position,at,[player.get_rid()]):continue
  focus=id
  best=val
 prompt.text=""
 dot.modulate=GOLD if focus!="" else Color.WHITE
 if focus=="":return
 var ob=targets[focus]
 var title=t(ob[2],ob[3])
 if focus=="insert" and not story.has("cover"):title=t("فكّ الغطاء","Unscrew cover")
 elif focus=="insert" and not story.has("extracted"):title=t("اسحب المصهر التالف","Pull burnt fuse")
 if focus=="projector" and current_lead()=="print":title=t("افحص النسخة","Inspect carbon")
 if focus=="terminal" and current_lead()=="amend":title=t("أرسل التصحيح","Submit correction")
 if focus=="projector" and not story.has("mount"):title=t("ركّب البكرة","Mount reel")
 if focus=="register" and story.has("unsealed"):
  if story.has("named"):title=t("راجع السجل","Read entry")
  elif not story.has("matched"):title=t("طابق السوار","Compare wristband")
  elif not story.has("certified") and not story.has("previous"):title=t("اختم الطلب","Stamp petition")
  elif not story.has("copy"):title=t("راجع طلب الأم","Review the petition")
  else:title=t("حدّد اسم المريض","Identify the patient")
 if story.has("hunt"):
  var intent=journey()
  if intent=="fork" and focus in START_POINTS:title=[t("اتبع الصوت","Trace voice"),t("ابحث عن السائق","Find driver"),t("استرجع الفيلم","Rewind film")][START_POINTS.find(focus)]
  if STEPS.get(intent,"")==focus:title=t(Casebook.LEADS[intent][1],Casebook.LEADS[intent][2])
 if focus in doors:
  if focus=="start" and not stage:title=t("افتح الباب","Open door")
  elif doors[focus].goal>0:title=t("أغلق الباب","Close door")
  elif focus=="observe" and not story.has("kicked"):title=t("اركل الباب","Kick door")
  elif required_key(focus)!="":title=t("الباب مقفل","Door locked")
 if focus in drawers and drawers[focus].want>0:title=t("أغلق الدرج","Close drawer")
 if focus in drawers:title+="   "+(focus.trim_prefix("cold") if focus.begins_with("cold") else str(int(focus.right(1))+1))
 if focus.begins_with("nail"):title=t("اضغط باستمرار لانتزاع المسمار","Hold to pry out this nail")
 prompt.text=title if touch_mode else "[ E ]   "+title

func swing(id):
 if id=="start" and not stage:
  info("أحس إني نسيت شيئًا عند الكراسي…","I think I left something by the chairs…")
  return
 var d=doors[id]
 if id=="start" and d.goal>0. and stage and player.position.z< -9.49:
  seal_entrance(true)
  return
 if d.turn>0:return
 if id=="plant" and runner_time>=0 and runner_time<2.8:return
 var req=required_key(id)
 if req!="":lock_response(id);return
 if id=="observe" and not story.has("kicked"):
  begin_strike()
  return
 if id=="exit":
  if d.goal==0.:story.exit_open=true
  else:story.erase("exit_open")
 if d.goal==0:
  var pivot=d.leaf.get_parent()
  d.swing=1. if pivot.to_local(player.position).z>d.leaf.position.z else -1.
  d.goal=1.
 else:d.goal=0.
 d.turn=.94
 var sound="ward_hinge" if id in ["ward","archive","linen","staffroom"] else ("keeper" if id in ["plant","exit","security","mortuary"] else "hinge")
 if d.goal>0:audio(sound,-10,false,randf_range(.94,1.05),d.leaf.global_position)
 else:audio("latch",-17,false,.92,d.leaf.global_position)
 if id=="plant" and not story.has("passed"):
  runner_time=0.
  events.runpos=0
  runner.visible=true
  animate_shadow(runner,true)
  audio("shock",-8,false,.92,runner.position+Vector3.UP)
 if id=="start" and not story.has("entered"):story.entered=true;say(6)
 if id=="mortuary" and not story.has("warned"):story.warned=true;say(10)
 save()

func move_parts(dt):
 for i in 3:
  var aim=int(story.get("seat"+str(i),0))*PI*.5
  seats[i].rotation.y=lerp_angle(seats[i].rotation.y,aim,1.-exp(-dt*9.))

 latch_tick(dt)
 for id in doors:
  var d=doors[id]
  if d.turn<=0:continue
  var u=.94-d.turn
  pull_handle(d.leaf,smoothstep(0,.18,u)*(1.-smoothstep(.72,.93,u)))
  if u>.134:
   var delta=d.leaf.to_local(player.position)
   if not (id=="start" and story.has("sealed")) and d.goal==0 and delta.x>-.14 and delta.x<1.78 and abs(delta.z)<.4 and abs(delta.y)<1.9:
    d.goal=1.
   d.phase=move_toward(d.phase,d.goal,dt*1.41)
   d.leaf.rotation.y=smoothstep(.0,1.,d.phase)*1.52*d.swing
  d.turn=maxf(0,d.turn-dt)
  if d.turn<=0 and absf(d.phase-d.goal)>.01:d.turn=.11
  if d.turn<=0:
   d.phase=d.goal
   d.leaf.rotation.y=d.phase*1.52*d.swing
   pull_handle(d.leaf,0.)
   if d.goal==0:audio("heavy_close" if id in ["plant","exit","security","mortuary"] else "shut",-10,false,randf_range(.89,1.06),d.leaf.global_position)
 for id in drawers:
  var d=drawers[id]
  if abs(d.f-d.want)<.0002 and abs(d.v)<.001:continue
  var p=d.n.to_local(player.position)
  if d.want>d.f and absf(p.x)<d.w*.5+.29 and p.z<.43+sin(d.hinge.rotation.x)*d.h and p.z>0 and p.y<0 and p.y> -1.84:
   d.v=0.
   continue
  var count=ceili(dt*115)
  for sub in count:
   var h=dt/count
   d.v+=((d.want-d.f)*83.-d.v*18.)*h
   d.f=clampf(d.f+d.v*h,0.,1.)
  d.n.position.z=d.f*d.travel
  d.hinge.rotation.x=d.tilt*smoothstep(.04,.77,d.f)
  if absf(d.f-d.want)<.001:
   d.f=d.want
   d.v=0.
   d.n.position.z=d.f*d.travel
   audio("click",-19,false,.74,d.n.global_position)
 advance_pry(dt)

func interact(id):
 if gaze or state=="caught_scene":return
 if stalk=="gone":
  if id!=hide_id:return
  exit_wardrobe()
  return
 if kick_age>=0 or id=="" or cooldown>0 or not usable(id) or pry_id!="":return
 cooldown=.27
 if id.begins_with("hide"):
  hide_inside(id)
  return
 if id in story.get("drops",{}):
  story.drops.erase(id)
  drops[id].queue_free()
  drops.erase(id)
  targets[id]=native_targets[id]
  scheduler.index_targets(targets)
  bag.append(id)
  equip(id)
  if id=="torch":flashlight=true
  refresh_items()
  save()
  return
 if id.begins_with("seat"):turn_seat(id);return
 if id in records and id in pickup:
  story[id]=true
  pickup[id].visible=false
  read_page(id)
  save()
  return
 if evidence_action(id):return
 if id.begins_with("tv"):tune(int(id.right(1)));return
 if extra_interact(id):return
 if id in doors:swing(id);return
 if id in drawers:
  var d=drawers[id]
  d.want=1.-d.want
  if d.want>0. and d.n.global_position.distance_to(player.position)<2.06:info("ارجع خطوة ليفتح الدرج بالكامل.","Step back to let the drawer slide out.",2.2)
  audio("Gate_Open",-18,false,1.28,d.n.global_position)
  if id=="cold14" and not story.has("cold"):story.cold=true;say(67)
  return
 if id.begins_with("nail"):
  if not "crowbar" in bag:info("يلزمني شيء للرفع.","I need leverage.");return
  if held_id()!="crowbar":
   info("اختر الكروبار من الحقيبة أو بعجلة الفأرة ثم انزع كل مسمار.","Equip the crowbar with Tab or the wheel, then pull each nail.")
   return
  pry_id=id
  pry_age=0.
  pry_started=true
  pry_tool.visible=true
  audio("Gate_Open",-17,false,.83,nails[int(id.right(1))].position)
  return
 if id in pickup or id=="torch":
  story[id]=true
  bag.append(id)
  equip(id)
  if id=="torch":flashlight=true
  if id=="band":sequence_voice([55,56])
  if id=="badge":say(38)
  if id=="key":say(84)
  if id=="reel":say(26)
  refresh_items()
  if id in records:read_page(id)
  if id=="recording":play_recording()
  save()
  return
 match id:
  "bell":
   ring_bell()
   if not story.has("bell"):
    story.bell=true
    line_voice("quiet")
    info("المكان هادئ جدًا.","This place is so quiet.",2.75)
    surge=0.
    save("turn")
  "insert":
   if not story.has("cover"):
    if held_id()!="screwdriver":info("يلزمني مفكّ.","I need a screwdriver.");return
    story.cover=true
    create_tween().tween_property(moving.cover,"rotation:y",-1.67,.43)
    audio("Gate_Open",-15,false,1.6)
    save()
    return
   if not story.has("extracted"):
    if held_id()!="pliers":info("المصهر محشور. أحتاج كمّاشة.","It’s wedged in. I need pliers.");return
    story.extracted=true
    moving.broken.visible=false
    audio("switch151",-8)
    save()
    return
   if not "fuse" in bag:info("خذ المصهر من أدراج مكتب الأمن.","Take the fuse from the security drawers.");return
   if held_id()!="fuse":info("اختر المصهر بعجلة الفأرة أو من الحقيبة أولاً.","Equip the fuse with Tab or the wheel first.");return
   story.insert=true
   bag.erase("fuse")
   equip("torch")
   relay.visible=true
   audio("click",-10)
  "switch":
   if not story.has("vent") and not story.has("previous"):info("ضغط الأنابيب مرتفع.","Line pressure too high.");return
   if not story.has("insert"):info("ركّب المصهر في الفتحة الفارغة يسار القاطع.","Fit the fuse in the empty holder on the left.");return
   if not story.has("generator"):info("المولّد متوقف.","The generator is off.");return
   story.power=true
   create_tween().tween_property(moving["switch"],"rotation:x",-.57,.37).set_trans(Tween.TRANS_SINE)
   refresh_power()
   say(24)
   audio("Gate_Open",-11,false,.71)
  "phone":
   if not story.has("power"):info("الهاتف مفصول عن التيار.","No power to the telephone.");return
   if story.has("call"):return
   choose("call")
  "register":
   if current_lead() not in ["unsealed","matched","copy","named","exit","departure"]:
    var need=task()
    info(need,need)
    return
   if story.has("named"):
    info("حُفظ الاسم في السجل.","The name is on file.")
    return
   if not "key" in bag:info("المفتاح في أحد أدراج الصف السفلي.","The key is in the lower bank of drawers.");return
   if not "band" in bag:return
   if not story.has("unsealed"):
    if held_id()!="key":info("اختر المفتاح من الحقيبة أو بالعجلة.","Equip the registry key with Tab or the wheel.");return
    story.unsealed=true
    audio("click",-12)
    moving["lid"].rotation.z=PI*.97
    say(71)
   elif not story.has("matched"):
    if held_id()!="band":info("اختر سوار نادر وطابقه مع السجل.","Select Nadir’s band and compare it with the register.");return
    story.matched=true
    moving["comparison"].visible=true
    say(126)
   else:
    story.copy=1
    story.named=1
    story.hunt=true
    suggestion=-1
    save("before")
    read_page("carbon")
 save()

var ring_player
var ring_wait=0.
var phone_eye
var phone_age=0.
var phone_fov
var flight
var closet_hinge
var chase_path=[]
var chase_end=false

func stop_ring():
 if is_instance_valid(ring_player):
  ring_player.stop()
  ring_player.queue_free()
 ring_player=null
 ring_wait=0.

func phone_tick(dt):
 if state=="choice":
  phone_age+=dt
  var u=smoothstep(0.,.56,phone_age)
  var frame=Transform3D(Basis.IDENTITY,V(2.57,1.74,-23.48)).looking_at(V(2.5,1.18,-24.4))
  cam.transform=phone_eye.interpolate_with(frame,u)
  cam.fov=lerpf(phone_fov,41.,u)
  return
 var ringing=state=="play" and story.has("power") and not story.has("blackout") and (not story.has("call") or story.has("amend"))
 if not ringing:
  if ring_player!=null:stop_ring()
  return
 ring_wait-=dt
 if ring_wait<=0. and cam.position.distance_squared_to(V(2.5,1.18,-24.4))<245.:
  ring_player=audio("desk_ring",-3,false,1.,V(2.5,1.18,-24.4))
  ring_wait=4.62

func choose(id):
 stop_ring()
 state="choice"
 phone_eye=cam.transform
 phone_fov=cam.fov
 phone_age=0.
 if touch_mode:pad.cancel()
 panel("",.0)
 silence()
 recorded([13])
 var txt=textlabel(menu,lines[13][opt.lang],128,418,1024,73,25,Color("f7ead5"))
 txt.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 txt.visible=bool(opt.sub)
 btn(t("أصغي إليها","Stay on the line"),284,512,344,60,resolve_choice.bind(id,1))
 btn(t("أعيد السماعة","Hang up"),652,512,344,60,resolve_choice.bind(id,2))

func resolve_choice(id,i):
 story[id]=i
 prev="play"
 resume()
 cam.transform=phone_eye
 cam.fov=phone_fov
 if i==2:silence()
 recorded([42,62] if i==1 else [63])
 save()

const Casebook=preload("res://casebook.gd")
const LEVELS=["B","G","1","2"]

const START_POINTS=["flowers","autoclave","projector"]
var suggestion=-1
const STEPS={"rocking":"rock","night_call":"pull3","cutoff":"switch","still":"lamp1","clean":"xray","lining":"wash1","signout":"terminal","page_driver":"bell","rewind":"projector","proof":"chart"}
func journey():
 match story.get("route",""):
  "echo":
   for id in ["rocking","night_call","cutoff","still"]:
    if not story.has(id):return id
  "road":
   for id in ["clean","lining","signout","page_driver"]:
    if not story.has(id):return id
   return "departure" if story.has("exit_open") else "exit"
  "film":
   for id in ["rewind","print","pair","proof","amend","callback"]:
    if not story.has(id):return id
 return "fork"

func path_action(id):
 if not story.has("hunt"):return false
 var lead=journey()
 if lead=="fork" and id in START_POINTS:
  save("before")
  story.route=["echo","road","film"][START_POINTS.find(id)]
  match id:
   "flowers":
    info("خاتم أمّي في الماء. أسمع كرسيها يهتزّ في صالة الانتظار.","Mum’s ring in the water. Her chair is rocking downstairs.",5)
    moving.rock.rotation.x=-.089
   "autoclave":
    info("لوحة سائق الإسعاف عالقة في صينية الأدوات. النقش لا يظهر إلا من الخلف.","An ambulance badge in the instrument tray. The engraving only shows from behind.",5)
    story.plate=true
   "projector":
    story.appeal=true
    line_voice("earlier")
    info("في زجاج العدسة انعكاس لأمّي. وصلت قبل التسجيل بأربع دقائق.","Mum in the reflection. She arrived four minutes before the tape starts.",6)
    film_clock=0.
 elif lead=="night_call" and id.begins_with("pull"):
  var i=int(id.right(1))
  var j=int(story.get("echo_step",0))
  var expected=[3,1,0]
  create_tween().tween_property(pulls[i][0],"position:y",4.997,.39).from(4.898).set_trans(Tween.TRANS_BACK)
  story.echo_step=j+1 if expected[j]==i else 0
  audio("key",-8,false,.78+.17*story.echo_step)
  if story.echo_step==3:
   story.night_call=true
   info("هدأت الأسرّة. الطنين يصعد من قاطع القبو.","The beds are quiet. The hum is coming from the basement breaker.",5)
  elif story.echo_step==0:info("انقطع اللحن. ١٥ ثم ١٣ ثم ١٢.","The tune broke off. 15, then 13, then 12.")
 elif STEPS.get(lead,"")==id:
  match lead:
   "rocking":
    var rock=create_tween()
    for a in [.076,-.049,.021,0.]:rock.tween_property(moving.rock,"rotation:x",a,.48)
    info("خدوش على المسند. ١٥، ١٣، ١٢. أرقام أسرّة العنبر.","Cut into the armrest. 15, 13, 12. Bed numbers.",6)
   "cutoff":
    create_tween().tween_property(moving["switch"],"rotation:x",.48,.38)
    story.blackout=true
    refresh_power()
    audio("heavy_close",-15,false,.63)
    info("تحت الضوء طاولة فارغة. السوار هو كل ما بقي من نادر.","An empty table under the light. His wristband is all I have left.",6)
   "still":
    if held_id()!="band":
     info("كان هذا مكانه. أخرج سوار نادر.","His place. I should get Nadir’s wristband.")
     return true
    moving.memory.visible=true
    finish_start(0)
    return true
   "clean":
    plate_light.visible=true
    info("ظهر رقم الغسالة ٢ خلف الشارة. معطف السائق لم يغادر المستشفى.","Washer 2 is scratched on the reverse. The driver’s coat is still here.",6)
   "lining":
    audio("Gate_Open",-12,false,.78)
    info("إيصال في البطانة يحمل رقم نادر. عليّ توقيع سجل النقل عند الاستقبال ببطاقة الأمن.","A slip in the lining bears Nadir’s number. I can sign him out with the staff badge at Reception.",5)
   "signout":
    if held_id()!="badge":
     info("أحتاج بطاقة الأمن لتسجيل خروج النقّالة.","I need the security badge to log out the stretcher.")
     return true
    line_voice("driver")
    info("رنّتان لطلب نقّالة. هكذا أستدعي السائق.","Two rings for a stretcher. That’s how I call the driver.",5)
   "page_driver":
    ring_bell()
    if not story.has("rang_once"):
     story.rang_once=true
     info("رنّة أخرى.","Once more.")
     save()
     return true
    info("السائق ينتظر النقّالة خلف الباب الزجاجي. يمكنني الخروج معه.","The ambulance has stopped outside the glass doors. I can leave with the driver.")
   "rewind":
    open_reel(true)
    return true
   "proof":
    if held_id()!="uv" or not uv_on:
     info("اختفى التوقيع. أضيء الورقة بالأشعة البنفسجية.","The signature faded. I need UV on the chart.")
     return true
    info("سامر، زائر. نادر، مريض. سأصحح سجلّ الاستقبال.","Samir, visitor. Nadir, patient. I can correct the desk record.",5)
  story[lead]=true
 else:return false
 audio("click",-10,false,.89)
 refresh_case()
 save()
 return true

func current_lead():
 if stalk!="":return "escape"
 var need=missing_item()
 if need!="":return "recover"
 return story_lead()

func missing_item():
 var lost=story.get("drops",{})
 if lost.is_empty():return ""
 if lost.has("torch") and not story.has("sealed"):return "torch"
 var lead=story_lead()
 var needed={"spares":"badge","insert":"fuse","vent":"handle","violet":"uv","nails":"crowbar","mount":"reel","developed":"slide","examined":"slide","unsealed":"key","matched":"band","certified":"seal","proof":"uv","signout":"badge","still":"band"}.get(lead,"")
 if lost.has(needed):return needed
 if lead in ["screwdriver","pliers"] and lost.has(lead):return lead
 if lead in ["cover","extracted","insert","handle","vent","generator","power","pliers","screwdriver"] and lost.has("badge") and doors.plant.goal==0.:return "badge"
 return ""

func story_lead():
 if story.has("hunt") and not story.has("legacy"):return journey()
 if story.get("appeal",false):
  for key in ["print","pair","amend","callback"]:
   if not story.has(key):return key
 if story.has("legacy") and story.has("named"):return "departure" if story.has("exit_open") else "exit"
 if not owns_light() and not story.has("sealed"):return "torch"
 if not stage:return "door"
 if not story.has("seats") and not story.has("entered"):return "seats"
 var classic=story.has("legacy")
 for id in ["entered","bell","log","footage"]:
  if classic and id in ["log","footage"]:continue
  if not story.has(id):return id
 if not story.has("badge") or not story.has("fuse"):return "spares"
 if not story.has("insert"):
  if not story.has("cover"):return "cover" if "screwdriver" in bag else "screwdriver"
  if not story.has("extracted"):return "extracted" if "pliers" in bag else "pliers"
 for id in ["insert","handle","vent","generator","power","crowbar","call","letter","cipher","index","uv","band","recording","rota","violet"]:
  if classic and (id in ["letter","index","rota"] or (id in ["call","recording"] and story.has("file"))):continue
  if story.has("previous") and id in ["handle","vent","cipher","uv","violet"]:continue
  if not story.has(id):return id
 if not classic and not story.has("cord"):return "second" if story.has("first_cord") else "cord"
 if not freed(0) or not freed(1):return "nails"
 for id in ["file","reel","mount","sync","kicked","witness","slide","developed","examined","key","tag","unsealed","matched","seal","certified","copy","named"]:
  if classic and id in ["reel","mount","sync","witness","tag"]:continue
  if story.has("previous") and id in ["kicked","slide","developed","examined","seal","certified"]:continue
  if not story.has(id):return id
 return "departure" if story.has("exit_open") else "exit"

func next_clue():
 return Casebook.LEADS[current_lead()]

func task():
 if stalk=="inside":return t("ابقَ ساكنًا","Stay still")
 if stalk=="gone":return t("اخرج من الخزانة","Leave the wardrobe")
 if not story.has("sealed") and not story.has("legacy") and absf(player.position.y)<1. and player.position.z> -9.49:return t("اخرج من الغرفة","Leave the room")
 var key=current_lead()
 var row=Casebook.LEADS[key]
 var line=t(row[1],row[2])
 if key=="recover":
  var name3=catalog[missing_item()]
  return line+"   ·   "+t(name3[0],name3[1])
 if key=="nails":
  var count=0
  for n in 4:count+=int(story.has("nail"+str(n)))
  line+="   %d / 4"%count
 if key=="developed":line+="   %d / 3"%int(story.get("bath",0))
 if key in ["torch","door","entered","seats","fork"]:return line
 return LEVELS[row[0]+1]+"   ·   "+line

func touch_hint(detail):
 if opt.lang==0:
  return detail.replace("بضغط E","بزر الإعادة").replace(" E،"," زر الاستخدام،").replace(" E."," زر الاستخدام.").replace(" E "," زر الاستخدام ").replace("بعجلة الفأرة","من الحقيبة").replace("بالعجلة","من الحقيبة")
 return detail.replace("Lower it with E.","Tap Lower to put it away.").replace("with Tab","from the bag").replace(" E."," Use.").replace(" E "," Use ").replace("with the wheel","from the bag")

func direction_hint():
 if stalk in ["inside","gone","caught"]:return
 guide.task=current_lead()
 if guide.task=="fork":suggestion=(suggestion+1)%3
 guide.age=0.
 state="hint"
 panel("",.47)
 var row=next_clue()
 var floor_id=row[0]
 if guide.task=="recover":floor_id=clampi(roundi(drops[missing_item()].position.y/4.),-1,2)
 var detail=t(row[3],row[4])
 if guide.task=="fork":
  floor_id=[2,2,1][suggestion]
  detail=[t("اتبع صوت أمك إلى المزهرية في غرفة العائلة.","Follow Mum’s voice to the family room vase."),t("ابحث عن سائق الإسعاف. افتح صندوق أدوات التعقيم.","Look for the driver. Open the Sterile instrument case."),t("ابحث عن دليل براءة أمك. شغّل الجهاز في غرفة العرض.","Clear Mum’s name. Start the reel in Projection.")][suggestion]+t("   اطلب التلميح مرة أخرى لمسار آخر.","   Hint again to preview another route.")
 if guide.task=="spares":
  detail+="  "+t("البطاقة %d، المصهر %d","Badge %d, fuse %d")%[1+int(compartment("badge").right(1)),1+int(compartment("fuse").right(1))]
 if guide.task=="key":detail+="  "+t("رقم ","No. ")+compartment("key").trim_prefix("cold")
 if touch_mode:detail=touch_hint(detail)
 var route=t("الجناح ١٤","WARD 14")+"    /    "+night_clock()
 if absf(floor_id*4.-player.position.y)>1.3:
  var up=player.position.y<floor_id*4.
  route+="    ·    "+(t("اصعد من يمين عمود الدرج","Take the right flight up") if up else t("انزل من يسار عمود الدرج","Take the left flight down"))+"   "+LEVELS[floor_id+1]
 textlabel(menu,route,55,218,1170,53,19,Color("d4c7a5"))
 rect(menu,563,281,154,1,Color("a98662"))
 var headline=textlabel(menu,task(),40,313,1200,94,39,GOLD,1,true)
 if headline.get_minimum_size().x>1170:headline.add_theme_font_size_override("font_size",30)
 var body=textlabel(menu,detail,182,412,916,107,21,Color("eee9db"))
 body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 textlabel(menu,t("المس واتبع النقطة","Tap and follow the dot") if touch_mode else t("H    اتبع النقطة","H    Follow the dot"),180,630,920,43,17,Color("aac0be"))

var call_points=[]
var pulls=[]
var table_lights=[]
var projector_text
var negative
var film_view
var film_eye
var film_key
var film_doctor
var film_light
var picture=-1

# Reproduce the incident in a private camera layer using the same actual
# hospital and imported cast. Never move a puzzle item or a live NPC.
const REEL_SHOTS=[
 [-7.3,1.51,-13,-11,1.31,-15.86,26],
 [1.37,1.77,-22.82,2.51,1.57,-24.76,22],
 [-7.6,5.25,-15.2,-6.43,5.19,-18.68,32],
 [-10.13,5.55,-16.46,-10.34,4.87,-17.32,23],
 [-8.87,9.74,-20.56,-7.41,8.84,-17.5,39],
 [-3.1,10.3,-32.79,-2.01,8.87,-35.81,31],
 [2.17,9.55,-18,1.,9.26,-21,42],
 [2.23,9.21,-20.41,1.56,9.044,-20.79,35],
 [1.,9.48,-18.92,.98,9.53,-20.71,30],
 [1.,9.48,-18.92,.98,9.53,-20.71,30]]

func install_reel():
 film_view=add(self,SubViewport.new())
 film_view.size=Vector2i(640,450)
 film_view.world_3d=get_viewport().world_3d
 film_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
 film_eye=add(film_view,Camera3D.new())
 film_eye.cull_mask=128|2048
 film_eye.current=true
 film_key=add(self,Node3D.new(),V(1.577,9.0,-20.761))
 item_shape(film_key,"key")
 film_key.rotation=V(.32,-PI/2,0)
 film_key.scale=Vector3.ONE*1.65
 film_doctor=actor("doctor",V(1,8,-20.53),.07)
 for subject in [film_doctor,film_key]:
  for part in subject.find_children("*","VisualInstance3D",true,false):part.layers=2048
  subject.visible=false
 film_light=add(self,OmniLight3D.new())
 film_light.layers=2048
 film_light.light_cull_mask=128|2048
 film_light.omni_range=6.
 film_light.light_energy=1.19
 film_light.visible=false
 negative.layers=4096
 negative.material_override.set_shader_parameter("frame",film_view.get_texture())

func expose(i):
 if i==picture or not film_view:return
 var a=REEL_SHOTS[posmod(i,10)]
 picture=i
 film_eye.global_position=V(a[0],a[1],a[2])
 film_eye.look_at(V(a[3],a[4],a[5]))
 film_eye.fov=a[6]
 film_doctor.visible=i==8
 film_key.visible=i==7
 film_light.light_energy=.33 if i==8 else (1.34 if i==7 else 2.15)
 film_light.position=film_eye.global_position+V(.1,.21,0)
 film_light.visible=true
 film_view.render_target_update_mode=SubViewport.UPDATE_ONCE
 if not RenderingServer.frame_post_draw.is_connected(extinguish_reel):
  RenderingServer.frame_post_draw.connect(extinguish_reel,CONNECT_ONE_SHOT)

func extinguish_reel():
 film_light.visible=false
 film_key.visible=false
 film_doctor.visible=false

var projector_header
var film_clock=0.
var spool
var valve_wheel
var desk_lamps={}
var flash_lamp
var terminal

func make_reel(parent):
 piece("film",parent,Vector3.ZERO,V(.254,.254,.067),brushed)

func call_point(p,yaw=0.,scale3=1.):
 var i=call_points.size()
 var root=mobile(add(self,Node3D.new(),p))
 root.rotation.y=yaw
 root.scale=Vector3.ONE*scale3
 piece("console",root,Vector3.ZERO,V(.178,.222,.063),brushed)
 piece("push",root,V(0,-.045,.033),V(.062,.062,.025),brass3)
 var led=piece("push",root,V(.044,.045,.033),V(.026,.026,.014),material("",Color("ffb849"),1,3.8))

 call_points.append(led)
 var row=Casebook.FIXTURES[i]
 register("echo"+str(i),root,V(0,0,.06),row[0],row[1],2.42)

func case_props():
 # Admissions. The visitor's date of birth and the ward's admission number
 # are independent of bed assignment.
 lamp_at(V(-10,0,-22.55),true)
 counter_top(V(-9.7,0,-23.26),3.37)
 model("binder_notebook",V(-9.83,1.027,-23.25),.14)
 page("index",V(-9.48,1.04,-23.1),"إذن زيارة","Visitor pass","سامر ناصر. ٢٣ نيسان. زائر، مرافق نادر ناصر. رقم دخول نادر ٨٦١. كتبت الأم على الهامش «راجعوا تاريخ الميلاد».","Samir Nasser. 23 April. Visitor to Nadir Nasser, admission 861. A note from Mum in the margin reads “Check the birthday.”",[22])
 model("desk_lamp_arm_01",V(-8.48,1.023,-23.5),-.71)
 desk_lamps["admission"]=light(V(-8.61,1.65,-23.18),WARM,1.32,2.4)
 register("admission",self,V(-8.48,1.31,-23.39),"مصباح القبول","Admissions lamp")
 model("vintage_suitcase",V(-12.2,0,-21.2),.49)
 solid(self,V(.89,.41,.58),V(-12.2,.205,-21.2))
 for n in 3:
  var s=V(-13.41,0,-20.96-1.42*n)
  model("wooden_bookshelf_worn",s,PI/2)
  solid(self,V(.67,2.,1.43),s+Vector3.UP)
  for h in 4:piece("volumes",self,s+V(.27,.204+h*.426,0),V(1.04,.32,.29),dark3 if h%2 else desk_wood).rotation.y=PI/2
 # Hand over the call lead physically, at the end of each bed.
 page("rota",V(-7.38,5.035,-23.19),"تسليم المناوبة","Handover","نادر ناصر، ٤ آب، ملف ٨٦١. أرقام الأسرة على اللوح بحبر الفحص. أعيدوا النداء بالترتيب.","Nadir Nasser, 4 August, chart 861. Bed transfers marked in inspection ink on the chart. Test the cords in order.",[39])
 for j in 4:
  var foot=V(-6.43-1.955*j+.48,4,-17.01)
  piece("tube",self,foot+V(0,.61,0),V(.034,1.22,.034),brushed)
  piece("selector",self,foot+V(0,1.24,0),V(.188,.165,.086),steel3)

  var bulb=mobile(model("lightbulb_01",foot+V(0,1.314,0),0,.86))
  for part in bulb.find_children("*","MeshInstance3D",true,false):
   for surf in part.mesh.get_surface_count():
    var m=part.get_active_material(surf).duplicate()
    m.emission_enabled=true
    m.emission=Color("f7ab4a")
    m.emission_energy_multiplier=1.5
    part.set_surface_override_material(surf,m)
  var grip=mobile(add(self,Node3D.new(),foot+V(0,.997,.08)))
  piece("cable",grip,V(0,.142,0),V(.018,.24,.018),ivory3)
  piece("cuff",grip,Vector3.ZERO,V(.116,.025,.116),maroon).rotation.x=PI/2

  register("pull"+str(j),grip,Vector3.ZERO,"اسحب حبل النداء  "+str(j+12),"Pull cord  "+str(j+12))
  pulls.append([grip,bulb])
 # Film sorting bench and records shelves.
 counter_top(V(-6.46,4,-25.99),2.73)
 field_item("reel",V(-6.58,5.054,-25.92),"بكرة العائلة","Family reel").rotation.x=-PI/2
 model("vintage_video_camera",V(-7.22,5.04,-26),.64,.77)
 for j in 3:
  for side in [-1,1]:
   for k in 4:
    var origin=V(-8.73+j*2.35,4.264+.448*k,-29.39+.474*side)
    for n in [-1,1]:
     var stack=piece("files",self,origin+V(.288*n,0,0),V(.565,.365,.282),[rail,dark3,maroon,desk_wood][(j+n+k)%4])
     if side<0:stack.rotation.y=PI

 lamp_at(V(11,4,-27.1),true,1.34)
 counter_top(V(10,4,-28.43),2.45)
 model("filmstrip_projector_8mm",V(9.58,5.029,-28.52),PI/2,1.42)
 # Front face of the upper spindle, transformed from the 8 mm model.
 var hub=V(9.75025,5.39366,-28.414)
 spool=mobile(add(self,Node3D.new(),hub))
 piece("film",spool,Vector3.ZERO,V(.249,.249,.036),brushed)
 for minute in 10:
  var a=minute*REEL_PITCH
  var tick=mark(spool,V(-sin(a)*.098,cos(a)*.098,.0198),str(minute+10),str(minute+10),.000264,ivory_color())
  tick.rotation.z=a
  tick.shaded=false
  tick.outline_size=5
  tick.outline_modulate=Color("111820")
 var index=mark(self,hub+V(0,.122,.022),"▼","▼",.00033,GOLD)
 index.shaded=false
 reel_readout=mark(self,hub+V(0,0,.026),"","",.000373,GOLD)
 reel_readout.shaded=false
 reel_readout.outline_size=5
 reel_readout.outline_modulate=Color("071312")
 reel_reference=mark(self,hub+V(-.173,-.123,.013),"","",.000307,ivory_color())
 reel_reference.shaded=false
 reel_reference.outline_size=4
 register("projector",self,hub,"جهاز العرض","Use projector")
 var pos
 piece("lightbox",self,V(10,5.97,-32.84),V(4.79,2.21,.096),ink)
 piece("screen",self,V(10,5.97,-32.775),V(4.6,2.,.039),material("",Color("162223"),1,.58))
 projector_header=mark(self,V(10,6.71,-32.74),"","",.0032,Color("d2c7af"))
 projector_header.shaded=false
 negative=film_plane(self,V(9.03,5.875,-32.74),Vector2(1.76,1.237))

 negative.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 negative.material_override=ShaderMaterial.new()
 negative.material_override.shader=preload("res://art/film.gdshader")
 # The film camera is bound after assigning layers to the hospital.
 projector_text=mark(self,V(11.04,5.86,-32.73),"","",.0031,Color("fee1bb"))
 projector_text.shaded=false
 for i in 12:
  piece("push",self,V(7.96+i*.37,5.137,-32.745),V(.21,.084,.018),steel3)
 for i in 3:
  pos=V(8.52+1.54*i,4,-25.7)
  model("dining_chair_02",pos,PI)
  solid(self,V(.61,.96,.58),pos+V(0,.48,0))
 moving.memory=mobile(add(self,Node3D.new(),V(-3.18,9.045,-28.89)))
 item_shape(moving.memory,"band")
 moving.memory.visible=false
 # Viewing and cold room
 var photo=V(-5.73,8.764,-17.165)
 piece("runner",self,photo-V(0,.021,.063),V(.354,.375,.115),dark3)
 light(photo+V(0,.61,.41),WARM,.54,1.8)
 page("witness",photo,"ظهر الصورة","Back of the photo","أمسك سامر بقميص نادر حتى باب العمليات. دخلت الممرضة وحدها. قيل له إن نادر كان وحيدًا. في الزجاج أرى يد أمّي تمسك بيده.","Samir held Nadir’s shirt all the way to surgery. They said his brother went in alone. In the reflection I see Mum holding his hand.",[116,30]).rotation=V(-.02,.0,-.071)
 for x in [-9.28,-3.18,4.27]:
  var p=V(x,9.022,-28.34)
  var id="lamp"+str([-9.28,-3.18,4.27].find(x))
  if x== -3.18:
   register("lamp1",self,V(x,9.08,-28.92),"أعد سوار نادر","Return Nadir’s band",2.72)
   continue
  register(id,self,p,"مصباح التشريح","Theatre lamp")
  piece("selector",self,p,V(.24,.116,.067),brass3)

 register("xray",self,V(6.56,9.94,-37.62),"تفحّص صورة الأشعة","Inspect X-ray",2.55)
 register("rock",self,V(-12,1.097,-12.1),"حرّك الكرسي","Rock the chair")
 register("clock",self,V(1.97,2.27,-9.173),"اقرأ الساعة","Read the clock")
 register("generator",self,V(-1.09,-3.21,-29.01),"شغّل المولّد","Start generator")
 register("desk",self,V(-3.23,1.29,-18.96),"مصباح الاستقبال","Reception lamp")
 desk_lamps["desk"]=light(V(-3.17,1.51,-18.78),WARM,1.29,2.27)
 # Call lamps are fastened to each station, never billboarded.
 call_point(V(-11.92,-2.841,-19.67))
 valve_wheel=mobile(add(self,Node3D.new(),V(4.81,-2.55,-30.46)))
 piece("valve",valve_wheel,V(0,0,-.021),V(.452,.452,.146),maroon)

 call_point(valve_wheel.position+V(0,0,.043),0,.72)
 call_point(V(-8.26,1.12,-10.77),PI,.71)
 piece("console",self,V(-9.7,1.55,-24.76),V(.422,.61,.211),steel3,true)

 call_point(V(-9.7,1.458,-24.618))
 call_point(V(-8,5.111,-23.175),0,.54)
 call_point(V(-12.69,4.713,-12.23),1.25,.68)
 call_point(V(2.19,5.124,-30.41),0,.75)
 call_point(V(-8.58,8.85,-20.846))
 call_point(V(-3.18,9.023,-28.311),0,.6)
 # Standalone status display on the desk. No screen overlays in the room.
 var at=V(-4.94,1.027,-18.862)
 var ledger=mobile(add(self,Node3D.new(),at))
 ledger.rotation=V(-PI/2,-.08,0)
 piece("paper",ledger,Vector3.ZERO,V(.45,.397,.008),matte3("b0a78f",0.,.97))
 for i in range(-4,5):piece("screen",ledger,V(0,i*.035,.0044),V(.405,.0007,1),brushed)
 mark(ledger,V(0,.162,.005),"سجلّ النداءات   /   الإسعاف","CALL LOG    /    TRANSPORT",.00036,Color("753527"))
 mark(ledger,V(0,.087,.005),"٠٣:١٧     |     نقل     |     ٨٦١","03:17      TRANSFER      861",.00035,Color("162b34"))
 terminal=mark(ledger,V(0,.015,.006),"","",.00039,Color("763631"))
 mark(ledger,V(0,-.087,.005),"رنّتان لطلب نقالة من السائق","Stretcher request     /     Ring twice",.000306,Color("153640"))
 register("terminal",ledger,V(0,0,.07),"سجلّ النداءات","Call log")
 flash_lamp=light(V(9.71,5.195,-28.76),WARM,0,2.1)

func restore_case(d):
 if int(d.get("version",8))==7 and story.has("named") and not story.has("appeal") and not story.has("exit_open"):
  story.hunt=true
  if story.has("legacy"):story.erase("hunt")
 if not d.is_empty() and int(d.get("version",4))<6:
  story.previous=true
  if int(d.get("version",4))<5:story.legacy=true
  if story.has("entered") and player.position.z< -10.97:
   story.sealed=true
   doors.start.goal=0.
   doors.start.phase=0.
   doors.start.leaf.rotation.y=0.
  if doors.observe.goal>0.:story.kicked=true
  story.erase("seconds")
 clear_visions()
 sync_rooms()
 film_clock=0.
 negative.set_meta("last",7)
 refresh_case()

func refresh_case():
 var minutes=int(story.get("dial",0))
 var ready=story.has("sync")
 var loaded=story.has("mount")
 spool.visible=loaded
 reel_readout.visible=loaded
 reel_reference.visible=loaded
 reel_reference.text=t("الصوت","AUDIO")+"   "+("03:13" if journey()=="rewind" else "03:17")
 reel_readout.text="03:%02d"%(10+minutes)
 if state!="reel" and film_clock<=0:spool.rotation.z=-REEL_PITCH*minutes
 negative.visible=loaded
 if loaded:expose(minutes)
 else:picture=-1
 projector_header.text=t("ملف ٨٦١     /     كاميرا الجناح","CHART 861   /   WARD CAMERA")
 if journey()=="rewind":projector_text.text=t("أول ظهور   03:13\nالصورة   03:%02d","FIRST SEEN    03:13\nFILM    03:%02d")%(10+minutes)
 elif ready:
  projector_text.text=t("٠٣:١٧\nمفتاح العمليات","03:17\nTHEATRE KEY")
 elif loaded:
  projector_text.text=t("الصوت     03:17\nالصورة     03:%02d","AUDIO    03:17\nFILM       03:%02d")%(10+minutes)
 else:projector_text.text=t("لا توجد بكرة","NO REEL")
 flash_lamp.light_energy=.42 if loaded else 0.
 for j in 4:
  pulls[j][1].visible=(j==0 and story.has("first_cord")) or (j in [0,2] and story.has("cord"))
  if journey()=="night_call":pulls[j][1].visible=j in [3,1,0].slice(0,int(story.get("echo_step",0)))
 for k in desk_lamps:desk_lamps[k].light_energy=0. if story.get("off"+k,false) else 1.38
 for i in 3:
  table_lights[i].light_energy=0. if story.get("offlamp"+str(i),false) else 1.26
  if story.has("blackout"):table_lights[i].light_energy=1.84 if i==1 else 0.
 valve_wheel.rotation.z=PI*.5 if story.has("answer1") else 0.
 if story.has("print"):projector_text.text=t("٠١  القبول  /  ٠٢  المشرحة","01  RECEPTION   /   02  MORTUARY")
 terminal.text=t("سامر  •  زائر","SAMIR   /   VISITOR") if story.has("amend") else t("نادر    /    نقل معلّق","NADIR    /    ON HOLD")
 if story.has("signout"):terminal.text=t("إسعاف   •   رنّتان","DISPATCH   •   2 RINGS")

func time_tick(dt):
 if state!="play" or loader.active:return
 if film_clock>0.:
  film_clock=maxf(0.,film_clock-dt)
  var frame=7+clampi(int((7.-film_clock)/1.8),0,2)
  if film_clock==0.:frame=7
  if frame!=negative.get_meta("last",7):
   negative.set_meta("last",frame)
   expose(frame)

func evidence_action(id):
 if path_action(id):return true
 if not story.get("appeal",false):return false
 var lead=current_lead()
 if lead=="print" and id=="projector":
  story.print=true
  film_clock=7.
  create_tween().tween_property(spool,"rotation:z",spool.rotation.z+TAU,1.)
  audio("key",-11)
  refresh_case()
  info("خلف الختم رقمان. ٠١ للاستقبال و٠٢ للمشرحة.","Under the stamp, two numbers. 01 for Reception, 02 for Mortuary.",6.)
 elif lead=="pair" and id in ["tv0","tv1"]:
  if signal_for(0)!=0 or signal_for(1)!=1:
   tune(int(id.right(1)))
   return true
  pair_feeds()
 elif lead=="amend" and id=="terminal":
  story.amend=true
  line_voice("match_band")
  info("رقم سواره يطابق السجل.","The number on his band matches the register.",3.6)
  refresh_case()
  audio("click",-8)
 elif lead=="callback" and id=="phone":
  finish_start(2)
  return true
 else:return false
 save()
 return true

func extra_interact(id):
 if additional_action(id):return true
 if id.begins_with("pull"):
  if not story.has("violet") and not story.has("previous"):info("رقم التحويل ممسوح.","The transfer number is erased.");return true
  var i=int(id.right(1))
  var grip=pulls[i][0]
  create_tween().tween_property(grip,"position:y",4.997,.39).from(4.898).set_trans(Tween.TRANS_BACK)
  audio("key",-13,false,1.07+.079*i)
  if story.has("cord"):return true
  if i==0:
   story.first_cord=true
   info("نداء ١٢. أُحيل إلى سرير آخر.","Call 12. Transferred to another bed.")
  elif i==2 and story.has("first_cord"):
   story.cord=true
   erased_chart.visible=false
   sequence_voice([54,59])
   info("السريران موصولان باسم واحد. نادر ناصر.","Both calls are under one name. Nadir Nasser.")
  else:
   story.erase("first_cord")
   info("انقطع النداء. الترتيب في ورقة تسليم المناوبة بالاستراحة.","Call lost. Check the sequence on the break room handover.")
  refresh_case()
  save()
  return true
 if id=="projector":
  audio("click",-14,false,1.16)
  if not story.has("mount"):
   if not story.has("reel"):info("البكرة على طاولة الفرز في الأرشيف.","The reel is on the sorting bench in Records.");return true
   if held_id()!="reel":info("اختر البكرة من الحقيبة أولًا.","Select the reel in your bag first.");return true
   bag.erase("reel")
   equip("torch")
   story.mount=true
   sequence_voice([85,86])
  elif story.has("sync"):film_clock=7.;one_audio("projection",[92,93])
  else:
   open_reel(false)
   return true
  refresh_case()
  save()
  return true
 if id in desk_lamps or id in ["lamp0","lamp2"]:
  toggle_bulb(id)
  return true
 match id:
  "xray":info("رقم الملف ٨٦١. تاريخ الميلاد ٤ آب. في السجل ٢٣ نيسان.","Chart 861. Born 4 August. The register says 23 April.",6)
  "rock":
   var motion=create_tween()
   for angle in [-.11,.074,-.039,.02,0.]:motion.tween_property(moving.rock,"rotation:x",angle,.49).set_trans(Tween.TRANS_SINE)
   one_audio("rock",[9])
  "clock":
   state="clock"
   panel("",.56)
   rect(menu,393,168,494,372,Color("101c20f7"))
   rect(menu,393,168,494,3,GOLD)
   textlabel(menu,t("ساعة الاستقبال","RECEPTION   /   WALL CLOCK"),398,196,484,52,18,GOLD)
   textlabel(menu,night_clock(),408,235,464,134,73,Color("eee5cc"))
   textlabel(menu,t("توقفت لحظة انقطاع التيار","Stopped when the power failed") if story.has("bell") and not story.has("power") else t("توقيت المستشفى","Hospital time"),412,376,456,54,18,COLD)
   btn(t("ابتعد","Step back"),504,455,272,55,func():prev="play";resume())
  "generator":
   if story.has("generator"):info("الضغط مستقر.","Pressure steady.")
   elif not story.has("insert"):info("المصهر تالف.","A blown fuse.")
   elif not story.has("vent"):info("مؤشّر الضغط أحمر.","Pressure is in the red.")
   else:
    story.generator=true
    audio("Gate_Open",-11,false,.62)
    audio("Evil_Machine_Loop",-21,false,1.05,V(-1.09,-3.21,-29.01))
    info("اشتغل. بقي القاطع الرئيسي.","It’s running. Now the main switch.")
    save()
  "terminal":info("آخر نقل     •     ٨٦١     •     ٠٣:١٧","Last transfer     •     861     •     03:17")
  _:return false
 return true

func toggle_bulb(id):
 story["off"+id]=not story.get("off"+id,false)
 audio("click",-18,false,1.23)
 refresh_case()

var patrol=0
var actor_target=Vector3.ZERO
var dark_beat=0.
var echo_seen=false

func refresh_power():
 var outage=surge<0 and (story.has("blackout") or (story.has("bell") and not story.has("power")))
 for unit in floor_lamps:
  var off=outage or (story.has("power") and unit[0].position.x in [-7.,-14.6] and unit[0].position.z in [-22.,-16.])
  unit[0].light_energy=0. if off else unit[1]
  for diffuser in unit[2]:diffuser.emission_enabled=not off
 for l in emergency:l.light_energy=2.3 if outage else .22

func ambience_tick(dt):
 if state=="intro":second_hand.rotation.z=-5.85-floor(timer)*TAU/60
 for i in lower_lights.size():lower_lights[i].light_energy=.87*reveal
 if state in ["door","play"] and not story.has("sealed"):
  for chair3 in gallery:
   chair3.rotation.y=lerp_angle(chair3.rotation.y,atan2(cam.position.x-chair3.position.x,cam.position.z-chair3.position.z),minf(1,dt*.63*reveal))
  for ch in curtains:
   ch[0].position.y=ch[1]+.085*sin(time*.61+ch[1])
   ch[0].rotation.y+=dt*.019
 var loud=state in ["menu","ending","credits","done"]
 score.stream_paused=not opt.music
 score.volume_db=-80. if not opt.music else move_toward(score.volume_db,linear_to_db(opt.music*.01)+(-24 if loud else -80)-(9 if voice.playing else 0),dt*39.)
 if state!="play" or closeup:return
 air_time-=dt
 if air_time<0 and not voice.playing:
  air_time=rng.randf_range(24.,49.)
  var place3=cam.position+V(rng.randf_range(-4,4),-.71,rng.randf_range(-5,5))
  var id=["Blood_Drip","open","step5","Breath_Scared","step1"][rng.randi_range(0,4)]
  var effect=audio(id,-21,false,rng.randf_range(.77,.94),place3)
  effect.set_meta("amb",true)
  effect.volume_db=-21.+linear_to_db(opt.amb*.01)

func systems(dt):
 phone_tick(dt)
 flight.stream_paused=state!="play" or not opt.music
 flight.volume_db=linear_to_db(opt.music*.01)+(-4 if stalk=="chase" else -11) if opt.music else -80.
 if state=="play" and story.has("power") and not story.has("blackout") and not voice.playing and not closeup and stalk=="":
  for room in [V(-7,4,-22),V(-14.6,8,-16)]:
   var key="outage"+str(room.x)
   if not story.has(key) and player.position.distance_squared_to(room)<4.:
    story[key]=true
    line_voice("outage")
    info("الضوء لا يعمل هنا.","The light’s out in here.",3.)
 if not bag_press.is_empty() and state!=bag_press.mode:bag_press.clear()
 if state=="reel":reel_tick(dt)
 if state=="play":bell_tick(dt)
 time_tick(dt)
 performance_tick(dt)
 update_belt()
 meter_tick(dt)
 saved_mark.visible=state=="play" and time<mark_until and not voice.playing
 if state=="play" and kick_age<0:
  save_age+=dt
  if save_age>20 and player.is_on_floor() and danger<.25 and not closeup and pry_id=="" and runner_time<0:save()

func stride_actor(obj,dest,speed,dt,collide=false):
 var dir=dest-obj.position
 dir.y=0
 var dist=dir.length()
 if dist<.035:
  pose(obj,"Rest",fmod(time,2.78))
  return true
 dir/=dist
 var step_size=minf(dist,dt*speed)
 if collide and not visible_to(obj.position+Vector3.UP*.82,obj.position+Vector3.UP*.82+dir*(step_size+.45),[player.get_rid()]):
  pose(obj,"Rest",fmod(time,2.78))
  return false
 obj.rotation.y=lerp_angle(obj.rotation.y,atan2(dir.x,dir.z),1.-exp(-dt*11.))
 obj.position+=dir*step_size
 var old=walk_cycles.get(obj,0.)
 var phase=old+step_size/1.29
 walk_cycles[obj]=fmod(phase,1.16)
 pose(obj,"Walk",walk_cycles[obj])
 var skeleton=obj.find_children("*","Skeleton3D",true,false)[0]
 var idx=skeleton.find_bone("hip")
 if idx>=0:
  var h=skeleton.get_bone_pose_position(idx)
  h.z=0
  skeleton.set_bone_pose_position(idx,h)
 if floori(phase/.58)>floori(old/.58):step(obj.position)
 return false

func in_sight(pos):
 var to=pos-cam.position
 return to.normalized().dot(-cam.basis.z)>.17 and visible_to(cam.position,pos,[player.get_rid()])

func encounters(dt):
 var p=player.position
 recovery=maxf(0.,recovery-dt)
 if not gaze and hold_alert<=0. and player.is_on_floor() and (p.y<6 or p.distance_to(double_actor.position)>3.2):
  safe_eye=p
 if runner_time>=0:
  runner_time+=dt
  var route=[V(.36,-4,-21.03),V(.29,-4,-20.22),V(1.33,-4,-19.2),V(4.01,-4,-18.95),V(5.29,-4,-18.98),V(5.29,-4,-16.85),V(3.29,-4,-16.85)]
  var n=int(events.get("runpos",0))
  if n in [0,1] and absf(p.x-.32)<.56:route[n].x=-.31 if p.x>=0 else .44
  if runner_time>.39 and n<route.size():
   if glide(runner,route[n],3.89,dt):events.runpos=n+1
  if n>=route.size():
   if not in_sight(runner.position+Vector3.UP*1.41):
    runner.visible=false
    runner_time=-1
    story.passed=true
   else:glide(runner,V(3.08,-4,-16.36),3.64,dt)
 noise=move_toward(noise,0.,dt*1.12)
 danger=move_toward(danger,0.,dt*.4)
 hold_alert=maxf(0,hold_alert-dt)
 if stage>0 and story.has("power") and p.y>2.3 and p.y<5.8:
  doctor.visible=true
  var points=[V(2,4,-12),V(-1,4,-15),V(-.61,4,-21.8),V(3.69,4,-20),V(3.9,4,-13.75)]
  var audible=(opt.mic and heard_db> -opt.threshold) or noise>.63
  loud_time=clampf(loud_time+dt*(1. if audible else -2.),0,.47)
  if loud_time>.165 and hold_alert<=0. and p.x<6. and p.z> -24. and p.z< -10.:
   hold_alert=5.
   actor_target=V(clampf(p.x,-3.37,5.51),4,p.z)
   loud_time=0.
   if not story.has("heard"):story.heard=true;say(82)
  if hold_alert<=0.:actor_target=points[patrol]
  if stride_actor(doctor,actor_target,1.81 if hold_alert>0. else .71,dt,true) and not hold_alert:patrol=(patrol+1)%points.size()
  if doctor.position.distance_to(p)<1.22 and hold_alert>0 and recovery<=0 and not gaze and visible_to(p+Vector3.UP,doctor.position+Vector3.UP,[player.get_rid()]):
   capture_scene("ward")
   return
 else:doctor.visible=false
 if story.has("warned") and p.y>6:
  var head=double_actor.position+V(0,1.46,0)
  var direction=head-cam.position
  var seen=in_sight(head)
  var lit=((flashlight and held_id()!="uv") or (held_id()=="uv" and uv_on)) and direction.normalized().dot(-cam.basis.z)>.88 and seen
  double_actor.visible=true
  var d=double_actor.position.distance_to(p)
  if p.z< -21 and not lit and recovery<=0. and d<=1.23 and not gaze and visible_to(p+Vector3.UP,head,[player.get_rid()]):
   capture_scene("theatre")
   return
  if p.z< -21 and not lit and d>1.17 and not gaze and recovery<=0.:
   stride_actor(double_actor,p,1.15,dt,true)
  else:
   pose(double_actor,"Rest",fmod(time,2.78))
   double_actor.rotation.y=lerp_angle(double_actor.rotation.y,atan2(-direction.x,-direction.z),1.-exp(-dt*5.))
  if d<2.1 and not lit and seen:
   danger=maxf(.61,danger)
   if danger_clock<=0:
    audio("Breath_Scared",-15,false,.82,head)
    danger_clock=9.
    info("سلّط المصباح على وجهه ليقف.","Keep the beam on his face to stop him.")
  danger_clock=maxf(0,danger_clock-dt)
  # A figure glimpsed in the observation room stays until hidden by the wall.
  if not story.has("ghost") and p.z< -24. and not vision_seen:
   hall_ghost.visible=true
   hall_ghost.position.y=8.14+.047*sin(time*1.77)
   if ghost_visible(hall_ghost.position):
    echo_seen=true
    seize_gaze()
    hallucination=move_toward(hallucination,1.,dt*6.4)
   elif echo_seen:
    hall_ghost.visible=false
    echo_seen=false
    gaze=vision_seen
    story.ghost=true
    say(29)
 else:
  double_actor.visible=false
  hall_ghost.visible=false
 if story.has("band") and not story.has("echo") and p.y>3.9 and p.y<4.2 and p.x> -3 and walking:
  story.echo=true
  say(96)
  audio("step4",-11,false,.96,p+cam.basis.z*2.)
  dark_beat=.68
 if dark_beat>0:
  dark_beat-=dt
  if dark_beat<=0:audio("step2",-12,false,.98,p+cam.basis.z*2.7)

var blade
var safe_eye=Vector3.INF
var recovery=0.
var capture_type=""
var checkpoint={}
var prior_eye
var prior_lens
var abductor
var assailant_rig
var intercept

func capture_scene(kind):
 checkpoint=snapshot().duplicate(true)
 if safe_eye.is_finite() and absf(safe_eye.y-player.position.y)<.5 and safe_eye.distance_squared_to(player.position)<36.:
  checkpoint.x=safe_eye.x
  checkpoint.y=safe_eye.y
  checkpoint.z=safe_eye.z
 capture_type=kind
 state="caught_scene"
 if touch_mode:pad.cancel()
 silence()
 clear_visions()
 hall_ghost.visible=false
 focus=""
 player.velocity=Vector3.ZERO
 timer=0.
 events.clear()
 prior_eye=cam.transform
 prior_lens=cam.fov
 abductor=doctor if kind=="ward" else double_actor
 abductor.visible=true
 intercept=abductor.position
 assailant_rig=abductor.find_children("*","Skeleton3D",true,false)[0]
 audio("Breath_Scared",-6,false,.87)

func caught_tick():
 var t3=timer
 var rig=assailant_rig
 if t3<.68:
  var eye=prior_eye.origin
  abductor.rotation.y=atan2(eye.x-intercept.x,eye.z-intercept.z)
  pose(abductor,"Rest",t3)
  var u=smoothstep(0.,.42,t3)
  cam.transform=prior_eye.interpolate_with(prior_eye.looking_at(intercept+Vector3.UP*1.55),u)
  cam.fov=lerpf(prior_lens,56.,u)
  for side in ["l-","r-"]:reach_point(rig,side,eye+cam.basis.x*(.11 if side=="r-" else -.11),u)
  veil.color=Color(0,0,0,smoothstep(.39,.66,t3))
  return
 var s=t3-.68
 var ward=capture_type=="ward"
 var duration=3.12 if ward else 5.32
 veil.color=Color(0,0,0,maxf(1.-smoothstep(.04,.44,s),smoothstep(duration-1.11,duration-.47,s)))
 pose(abductor,"Rest",fmod(s,2.62))
 if ward:
  var smash=smoothstep(1.14,1.65,s)
  var spin=smoothstep(.8,1.38,s)
  var base=ward_window.position
  var eye=base+V(.34-.11*spin,-.44-.13*sin(spin*PI),-1.24+1.084*smash)
  doctor.position=base+V(.32,-2.041,-2.02+1.056*smash)
  doctor.rotation.y=.17
  shot(eye,eye+V(-sin(spin*PI+.08),-.038-.076*spin,-cos(spin*PI+.08)),66.+11.*spin)
  cam.rotate_object_local(Vector3.FORWARD,-.24*spin)
  reach_point(rig,"r-",eye+V(-.12,.08,-.14),1.)
  reach_point(rig,"l-",eye+V(.12,.06,-.12),1.)
  if once("impact",2.176):
   var glass=ShaderMaterial.new()
   glass.shader=preload("res://art/crack.gdshader")
   glass.set_shader_parameter("strike",Vector2(.555,.73))
   ward_window.material_override=glass
   audio("glass",-2)
  if smash>.96:
   cam.position.z-=.36*smoothstep(1.6,2.,s)
   cam.rotation.x-=.93*smoothstep(1.61,2.25,s)
 else:
  var couch=V(-3.18,8.,-28.87)
  var cut=smoothstep(2.24,2.66,s)
  var eye=couch+V(-.51,1.243+.025*sin(4*s),-.013)
  double_actor.position=couch+V(-.083,0.,-.686)
  double_actor.rotation.y=-.32
  bend(rig,"spine",V(.16,0,0))
  shot(eye,couch+V(-.066+.21*cut,1.557-.29*cut,-.44+.24*cut),73.)
  cam.rotate_object_local(Vector3.FORWARD,.11*sin(1.9*s)-cut*.14)
  var goal=couch+V(.014+.21*smoothstep(2.67,3.74,s),1.79-.626*cut,-.11+.17*cut)
  reach_point(rig,"l-",goal,smoothstep(.16,1.84,s))
  reach_point(rig,"r-",couch+V(-.25,1.27,-.11),smoothstep(.32,1.32,s))
  blade.visible=true
  blade.global_position=rig.to_global(rig.get_bone_global_pose(rig.find_bone("l-hand")).origin)
  blade.rotation=V(.65,-.28,1.16-2.57*cut)
  for digit in ["index","middle","ring","pinky"]:
   for part in ["1","2","3"]:bend(rig,"l-"+digit+part,V(.0,.0,.76))
  if once("laugh",.89):audio("theatre_laugh",-4,false,.94)
  if once("steel",3.09):audio("steel",-6)
 if s>=duration:
  abductor.visible=false
  start_run(checkpoint)
  recovery=5.
  veil.color=Color.BLACK
  last_fright=7.
  checkpoint={}

func mission_tick(dt):
 if closeup:
  paper_view.scale=Vector3.ONE*page_scale*tan(deg_to_rad(cam.fov*.5))/.727
  return
 move_parts(dt)
 seal_entrance()
 if stalk_tick(dt):return
 visions_tick(dt)
 if not stage and owns_light() and player.position.z< -4.11:
  state="door"
  events.clear()
  timer=0.
  door_from=cam.quaternion
  return
 encounters(dt)
 if gaze or state=="caught_scene":return
 scare=maxf(danger,move_toward(scare,0.,dt*.6))
 find_target()

var signed_copy

func finish_start(branch=1):
 if not story.has("hunt"):save("before")
 clear_action()
 events.clear()
 ending_id=branch
 state="ending"
 timer=0.
 silence()
 stop_mic()
 door_from=cam.quaternion
 return_pos=cam.position

func another_shift(s):
 var u=smoothstep(.04,1.52,s)
 table_lights[1].light_energy=1.84*(1.-u)
 if once("clasp",1.17):audio("shut",-10,false,.69)
 if s<1.78:
  cam.position=return_pos.lerp(V(-3.18,9.61,-28.48),u)
  var gaze=Basis.looking_at((moving.memory.position-cam.position).normalized()).get_rotation_quaternion()
  cam.quaternion=door_from.slerp(gaze,u)
  cam.fov=lerpf(opt.fov,34.,u)
  veil.color=Color(0,0,0,smoothstep(1.34,1.77,s))
 else:
  if once("still",1.78):sequence_voice([106,107,108])
  reveal=.23
  var h=1.61-.48*smoothstep(2.,4.7,s)
  shot(V(0,h,4.14-.36*minf(4.,s-1.78)),V(0,1.36,-9),55)
  stranger.visible=true
  stranger.position=V(0,0,-7.35+minf(8.43,maxf(0.,s-2.)*1.41))
  stranger.rotation.y=0
  pose(stranger,"Walk",(s-2.)*1.09)
  cam.fov=lerpf(55.,31.,smoothstep(3.,7.1,s))
  veil.color=Color(0,0,0,maxf(1.-smoothstep(1.78,2.39,s),smoothstep(6.41,7.36,s)))
  if s>7.38 and not voice.playing and queue.is_empty():events.get_or_add("fade",s)

func certified_copy(s):
 if s<4.2:
  var u=smoothstep(0.,2.2,s)
  cam.position=return_pos.lerp(V(2.42,1.42,-23.71),u)
  var aim=Basis.looking_at((V(2.5,1.24,-24.38)-cam.position).normalized()).get_rotation_quaternion()
  cam.quaternion=door_from.slerp(aim,u)
  cam.fov=lerpf(opt.fov,35.,u)
  if once("line",.54):audio("keeper",-18,false,.72)
  if once("names",.87):sequence_voice([99,100])
 elif s<8.5:
  shot(V(-8.57-.12*(s-4.2),5.58,-14.48),V(-10.34,4.82,-18.31),44)
 elif s<12.5:
  shot(V(-1.73+.06*(s-8.5),1.25,HOME+1.53),V(-1.79,1.1,HOME+.84),32)
  if once("home",8.6):say(101)
 else:
  home_door.rotation.y=1.15
  dawn.light_energy=1.22*smoothstep(12.5,15.,s)
  sleeper.visible=false
  son.visible=true
  mom.visible=true
  son.position=V(-.41,0,HOME+2.25)
  son.rotation=V(0,1.72,0)
  mom.position=V(.84,0,HOME+1.92)
  mom.rotation=V(0,-1.34,0)
  for who in [mom,son]:pose(who,"Rest",fmod(s*.61,2.8))
  expression(mom,s,[103,104],-.052,.061)
  expression(son,s,[102,105],.157,.041)
  if once("evidence",12.53):sequence_voice([102,103,104,105])
  if s<17.5:shot(V(-1.78+.038*(s-12.5),1.64,HOME+3.99),V(.23,1.48,HOME+2.),38.)
  elif s<22.6:shot(V(-.34,1.57,HOME+1.16+.039*(s-17.5)),V(.83,1.52,HOME+1.94),28.)
  else:
   signed_copy.visible=true
   shot(V(-1.43,1.48-.015*minf(6,s-22.6),HOME+1.36),signed_copy.position,39)
 for cut in [4.2,8.5,12.5,22.6]:
  if absf(s-cut)<.45:
   veil.color=Color(0,0,0,1.-smoothstep(0.,.44,absf(s-cut)))
   return
 if s>=27. and not voice.playing and queue.is_empty():events.get_or_add("fade",s)
 veil.color=Color(0,0,0,smoothstep(0.,1.61,s-events.get("fade",s)))

func ending():
 var s=timer
 if ending_id==0:another_shift(s)
 elif ending_id==2:certified_copy(s)
 else:hall_light(s)
 if events.has("fade") and s-events.fade>1.85:roll_credits()

func hall_light(s):
 if s<4.6:
  var open=smoothstep(.04,1.32,s)
  for j in 2:city_exit[j].position.x=(j*2-1)*(.631+open*1.28)
  farewell.visible=true
  farewell.position=V(-1.29,0,-36.18)
  farewell.rotation.y=.42
  pose(farewell.get_child(0),"Rest",fmod(s*.75,2.8))
  var rig=farewell.get_child(0).find_children("*","Skeleton3D",true,false)[0]
  bend(rig,"head",V(.16*(1.-smoothstep(.61,2.47,s)),.19*sin(.85*s),-.09))
  bend(rig,"r-elbow",V(-.49*smoothstep(1.43,3.42,s),0,.04))
  if once("roller",.08):audio("Gate_Open",-17,false,.92,V(0,1.44,-33.))
  var goal=V(-1.26,1.43,-36.18)
  cam.position=return_pos.lerp(V(-.37,1.608,-34.49),smoothstep(.48,3.8,s))
  cam.quaternion=door_from.slerp(Basis.looking_at((goal-cam.position).normalized()).get_rotation_quaternion(),smoothstep(0,1.18,s))
  cam.fov=lerpf(opt.fov,42.,smoothstep(.42,3.8,s))
  if once("foot",.73):audio("step2",-12,false,.84,V(-.32,0,-28.76))
  if once("other",1.24):audio("step4",-11,false,.91,V(.32,0,-30.01))
  veil.color=Color(.012,.017,.021,smoothstep(3.21,4.5,s))
 else:
  farewell.visible=false
  dawn.light_energy=1.38*smoothstep(4.6,6.14,s)
  son.visible=false
  mom.visible=true
  mom.position=V(-.075,0,HOME-3.13)
  mom.rotation=V(0,-2.26,0)
  home_door.rotation.y=.72
  sleeper.visible=true
  pose(sleeper,"Rest",fmod(s*.46,2.8))
  pose(mom,"Rest",fmod(s*.57,2.8))
  expression(mom,s,[103,104,109,112],.236,.05)
  linen_mesh.scale=Vector3.ONE
  linen_mesh.position=V(-1.4,.001,HOME-4.316)
  if s<7.86:
   shot(V(-.43,1.72,HOME-4.39-.023*(s-4.6)),V(-1.4,.99,HOME-4.53),41)
  elif s<14.1:
   shot(V(-2.28+.024*(s-7.86),1.47,HOME-4.72),V(-.081,1.51,HOME-3.14),32)
  else:shot(V(1.18-.029*(s-14.1),1.63,HOME-1.11),V(-1.18,1.2,HOME-3.78),45)
  if once("morning",5.91):sequence_voice([109,110,111,112])
  if s>16.5 and not voice.playing and queue.is_empty():events.get_or_add("fade",s)
  veil.color=Color(0,0,0,maxf(1.-smoothstep(4.7,6.14,s),smoothstep(0.,1.61,s-events.get("fade",s))))

func roll_credits():
  state="done"
  var unlocked=readfile("endings")
  unlocked[str(ending_id)]=true
  writefile("endings",unlocked)
  panel("",.91)
  var ink3=[Color("90c7bc"),Color("e9be78"),Color("abbfd9")][ending_id]
  var name3=[t("مناوبة أخرى","Another shift"),t("آخر سيارة إسعاف","The last ambulance"),t("الصورة الغائبة","The missing frame")][ending_id]
  var passage=[t("في سجلّ الغد، كُتب اسمك بجانب موعد الحضور. خانة المغادرة فارغة.","On tomorrow’s rota your name is already signed in. No one signed you out."),t("أنت في البيت. في جيبك تذكرة نقل لشخص واحد، على ظهرها اسم نادر.","You made it home. In your pocket, a ticket for one. Nadir’s name is on the back."),t("احتفظت أمّك بالصورة الوحيدة التي يظهر فيها اسماكما معًا.","Mum kept the only frame with both your names.")][ending_id]
  textlabel(menu,"L A S T A W A K E     /     I I",220,60,840,40,18,ink3,1,true)
  for i in 3:rect(menu,553+i*61,124,52,3,ink3 if unlocked.has(str(i)) else Color("374041"))
  textlabel(menu,["I","II","III"][ending_id],220,152,840,49,32,ink3,1,true)
  textlabel(menu,name3,90,201,1100,96,55,Color("f6edde"),1,true)
  textlabel(menu,passage,40,306,1200,66,21,Color("e0d9ce"))
  textlabel(menu,t("النهايات المكتشفة","Endings found")+"     %d  /  3"%unlocked.size(),300,384,680,43,18,ink3)
  if readfile("before").size():btn(t("جرّب طريقًا آخر","Try another path"),417,470,446,59,func():load_run(readfile("before")),true)
  btn(t("صنّاع اللعبة","Credits"),417,540,217,54,credits)
  btn(t("القائمة الرئيسية","Main menu"),646,540,217,54,main_menu)

func stock_shelf(at,s,kind):
 var z=at.z
 for k in 4:
  var y=at.y+[1.16,6.26,11.38,16.4][k]*s
  var x=at.x
  var stock=[1,2,1,2] if at.y>=8 else ([5,2,5,0] if at.y>=4 else [0,6,5,0])
  match stock[(kind+k)%4]:
   0:furnishing("plastic_container",V(x-.071,y,z),-.024,3.04*s,self,false)
   1:
    for j in 3:furnishing("medicoscopia_bottle2",V(x+.18*j-.25,y,z+.078),.5*j,.25-.02*j,self,false)
   2:furnishing("medicoscopia_box" if at.y>=4 else "plastic_container",V(x,y,z),0,1.51*s,self,false)
   3:furnishing("metal_toolbox",V(x,y,z),0,2.4*s,self,false)
   5:furnishing("cardboard_box_01",V(x+.12,y,z),0,3.01*s,self,false)
   6:furnishing("wicker_basket_01",V(x-.06,y,z),.014,1.56*s,self,false)

func corridor_details():
 # Each landing borrows equipment from the department it serves.
 furnishing("industrial_storage_cart",V(3.66,-4,-20.33),.03,1.18)
 furnishing("trashbag",V(5.31,-4,-20.48),-.5,.73)
 furnishing("painted_wooden_bench",V(4.53,4,-10.54),PI,1.)
 furnishing("vintage_suitcase",V(3.27,4,-10.53),-.52,.46)
 furnishing("wheelchair_01",V(4.35,8,-13.93),-2.26,1.08)
 furnishing("metal_trash_can",V(-1.75,8,-13.65),-.09,.69)
 furnishing("hospital-table-on-wheels",V(-8.66,4,-13.71),-.35,.938)
 furnishing("binder_notebook",V(-8.72,4.94,-13.69),-.29,.058,self,false)
 furnishing("vintage_suitcase",V(-16.99,8,-19.58),.14,.55)
 furnishing("book_encyclopedia_set_01",V(-14.67,9.029,-19.64),-.06,.24,self,false)
 furnishing("penbox",V(-8.52,5.024,-23.42),.2,.117,self,false)
 furnishing("hand_truck",V(5.31,4,-32.28),-.58,1.28)
 furnishing("plastic_container",V(13.13,8,-21.89),.05,.44)
 furnishing("industrial_storage_cart",V(16.99,8,-33.95),PI/2,1.36)
 furnishing("wicker_basket_01",V(13.33,9.027,-34),.096,.172,self,false)
 furnishing("medicoscopia_bottle2",V(13.94,9.029,-34.11),-.261,.216,self,false)
 furnishing("metal_trash_can",V(-4.84,0,-24.39),0,.81)
 furnishing("folded_clothes",V(-12.2,-4,-22.19),.38,.26,self,false)
 furnishing("steel_frame_shelves_01",V(-11.92,-4,-30.51),0,2.18)
 stock_shelf(V(-11.92,-4,-30.51),2.18/21.405,1)
 for point in [V(4.53,4,-10.54),V(4.35,8,-13.93),V(16.99,8,-33.95),V(-8.66,4,-13.71),V(-12.72,-4,-23.53)]:contact(point,2.04,1.53)

func building_detail():
 corridor_details()
 for i in 2:
  var left=V(-14.,11.472,-22.02-i*.27)
  pipe_run(self,left,left+V(24.,0,0),.074,brushed)
  for x in range(-13,10,3):pipe_run(self,V(x,11.47,left.z),V(x,11.62,left.z),.052,steel3)

 # Visitor seating along the lobby wall, admission tray and stationery.
 for j in 3:
  var pos=V(-5.3,0,-10.65-j*1.16)
  model("dining_chair_02",pos,PI/2)
  solid(self,V(.59,.9,.58),pos+V(0,.45,0))
 var desk=V(-4.14,1.023,-19.13)
 for i in 2:
  var p=desk+V(0,i*.063,0)
  piece("tray",self,p+V(0,.031,0),V(.402,.062,.296),steel3)

 model("binder_notebook",V(-.791,1.023,-19.046),.3)
 model("wheelchair_01",V(4.782,0,-22.76),-.9)
 solid(self,V(.87,.86,.92),V(4.782,.43,-22.76))
 model("wall_clock",V(1.97,2.27,-9.173),PI,1.48)
 for j in 4:
  model("cardboard_box_01",V(4.56+(j%2)*.73,-3.976,-28.3+.64*floori(j/2.)),.24*j)
 solid(self,V(1.52,.62,1.58),V(4.9,-3.69,-28.02))
 for p in [V(-9.24,4,-25.5),V(4.84,4,-31.23),V(-12.72,8,-35.28),V(8.97,8,-24.76)]:
  model("steel_frame_shelves_01",p,0,.108)
  stock_shelf(p,.108,absi(roundi(p.x)))
  solid(self,V(1.2,1.74,.56),p+Vector3.UP*.87)
  for k in 2:model("cardboard_box_01",p+V(k*.49-.24,.024,.52),.06*k,.76)
 var stand=V(-7.23,-2.36,-20.56)
 model("security_light",V(-7.23,-1.96,-20.86),0,.68)
 light(stand+V(0,.4,.34),WARM,.91,2.64)
 furnishing("medicoscopia_box",V(-9.24,5.025,-12.24),.32,.154,self,false)
 furnishing("tubular_chair",V(-9.92,4,-12.12),2.56,.84)
 furnishing("clothes-basket",V(-13.49,4,-18.68),.3,.57)
 # Transfer trolley parked against the north wall. Bank fronts are flush with the casing.
 piece("plating",self,V(-3.32,10.392,-36.792),V(7.31,.246,2.21),steel3)
 piece("plating",self,V(-3.32,10.616,-35.918),V(3.21,.43,.207),brushed)
 for j in 2:
  var x=-6.93+7.204*j
  piece("plating",self,V(x,9.254,-36.78),V(.144,2.45,2.2),steel3)
 furnishing("adjustable-hospital-bed",V(-10.23,8,-36.31),1.41,.93)
 spill(self,V(-4.52,8.008,-35.13),1,Vector2(1.23,1.51))

 # The figure exits into the dogleg of a service corridor, never fading out in view.
 partition(-4,-17.82,2.35,4.52,tile)
 partition(-4,2.35,-17.82,-15.86,tile,null,true)

var strike
var kick_age=-1.
var kick_origin
var strike_anim
var latch_age=0.
var caught=""
var snapped
var splinters=[]

func install_strike():
 strike=model("strike",Vector3.ZERO)
 strike_anim=strike.find_child("AnimationPlayer",true,false)
 strike_anim.play("Strike")
 strike_anim.pause()
 strike.visible=false
 for m in strike.find_children("*","MeshInstance3D",true,false):
  m.layers=1024
  m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  m.custom_aabb=AABB(V(-1,-2,-2),V(2,3,4))
 snapped=mobile(add(self,Node3D.new(),V(-2.87,8,-17.54)))
 piece("knob",snapped,V(.283,.044,-.016),V(.242,.082,.112),brushed).rotation.x=.94

 for n in 8:
  var shard=mobile(piece("splinter",self,V(-3,9,-17.55),V(.024,.033,.03+.016*n),desk_wood))
  shard.layers=128
  splinters.append(shard)
  shard.visible=false

func lock_response(id):
 if latch_age>0.:return
 caught=id
 latch_age=.46
 var point=doors[id].leaf.to_global(V(1.307,1.09,.084))
 audio("latch",-8,false,.92,point)
 info("الباب مقفل","Door locked",1.56)

func latch_tick(dt):
 if latch_age<=0.:return
 latch_age=maxf(0.,latch_age-dt)
 var u=1.-latch_age/.46
 var leaf=doors[caught].leaf
 pull_handle(leaf,.48*absf(sin(u*TAU))*(1.-u*.69))
 if not latch_age:pull_handle(leaf,0.)

func begin_strike():
 kick_origin=cam.global_transform
 kick_age=0.
 strike.position=V(-2.127,8.943,-17.445)
 strike.rotation.y=PI/2
 strike.visible=true
 player.velocity=Vector3.ZERO
 audio("step3",-11)
 focus=""
 prompt.text=""

func strike_tick(dt):
 var pre=kick_age
 kick_age+=dt
 var s=kick_age
 var c=smoothstep(.0,.32,s)*(1.-smoothstep(1.47,1.92,s))
 var force=smoothstep(.71,.91,s)*(1.-smoothstep(.93,1.24,s))
 var dip=smoothstep(.24,.83,s)*(1.-smoothstep(1.05,1.55,s))
 var target=V(-2.078-dip*.132-force*.034,9.575-.132*dip,-17.342)
 var aim=Basis.from_euler(V(-.175-.404*dip,PI/2,-.073*dip))
 cam.position=kick_origin.origin.lerp(target,c)
 cam.basis=kick_origin.basis.slerp(aim,c)
 cam.fov=lerpf(opt.fov,78.,c)
 var motion=clampf((s-.347)*.985-.071*smoothstep(.907,1.04,s),0.,1.012)
 strike_anim.seek(motion,true)
 strike_anim.advance(0.)
 if pre<.91 and s>=.91:
  story.kicked=true
  audio("breach",-5,false,.94,V(-3,9,-17))
  audio("heavy_close",-11,false,.74,V(-3,9,-17))
  scare=.32
  doors.observe.swing=1.
  doors.observe.goal=1.
  doors.observe.turn=0.
 if s>=.91:
  var v=s-.91
  var b=doors.observe
  b.phase=1.-pow(1.-clampf(v/.235,0.,1.),3.)
  b.leaf.rotation.y=b.phase*1.52-.122*sin(maxf(0.,v-.235)*16.)*exp(-v*4.)
  for i in splinters.size():
   var shard=splinters[i]
   shard.visible=v<.77
   shard.position=V(-3-v*(.81+.24*i),maxf(8.025,9.11+v*sin(i)*1.8-4.9*v*v),-17.554+v*cos(i)*.985)
   shard.rotation=V(v*i*4.,v*9.,v*1.2)
 if s>1.92:
  kick_age=-1.
  strike.visible=false
  doors.observe.leaf.rotation.y=1.52
  save()

func seal_entrance(manual=false):
 if not story.has("entered") or story.has("sealed") or absf(player.position.y)>1.:return
 if player.position.z>(-9.49 if manual else -10.97):return
 if "torch" in drops and drops.torch.position.z> -9.49:
  drops.torch.position=V(1.13,.052,-9.88)
  story.drops.torch=[1.13,.052,-9.88]
  scheduler.index_targets(targets)
 story.sealed=true
 var d=doors.start
 if d.goal>0:
  d.goal=0.
  d.turn=.94
 audio("latch",-14,false,.87,V(0,1.27,-9))
 save()

var valve_mount
var pressure_needle
var safe_front
var combination=[]
var erased_chart
var stain
var uv_on=true
var ink_caption
var ink_canvas
var uv_beam
var plate_light
var pressed
var farewell
var city_exit=[]
var street_car
var apparition
var visions=[]
var last_fright=0.
var vision_id=-1
var vision_seen=false
var hallucination=0.

func new_rooms():
 # The linen room shares a wall with Security and connects through Power.
 slab(-14,-6,-31,-21,-4,tile)
 partition(-4,-31,-14,-6,tile)
 partition(-4,-14,-31,-21,rail,null,true)
 door("linen",V(-6,-4,-27),PI/2,"المغسلة","Laundry")
 lamp_at(V(-10,-4,-27),true)
 counter_top(V(-9.53,-4,-28.3),3.22)
 field_item("handle",V(-9.46,-2.951,-28.24),"عجلة صمام","Valve wheel")
 furnishing("folded_clothes",V(-10.64,-2.974,-28.3),.15,.202,self,false)
 furnishing("wicker_basket_01",V(-8.79,-2.973,-28.33),.2,.194,self,false)
 for j in 3:
  var washer=furnishing("dryer_machine" if j==2 else "clothes_washing_machine",V(-13.23,-4,-29.65+1.24*j),PI/2,1.52)
  register("wash"+str(j),washer,V(0,.69,.575),"جرّب النشّافة" if j==2 else "جرّب الغسالة","Try dryer" if j==2 else "Try washer")
 furnishing("clothes-horse",V(-13.19,-4,-25.58),PI/2,1.01)
 furnishing("clothes-rack",V(-7.09,-4,-30.42),0.,1.69)
 furnishing("step-ladder-metal",V(-6.64,-4,-29.17),-.51,1.37)
 furnishing("penbox",V(-7.93,1.023,-23.47),-.2,.132,self,false)
 furnishing("water_cooler",V(-6.53,0,-12.49),-PI/2,1.29)
 furnishing("foldedNewspaper",V(-10.63,1.023,-15.08),.2,.027,self,false)
 furnishing("newspapersPile",V(-5.52,5.024,-25.99),-.15,.17,self,false)
 furnishing("inkjet_and_scanner_printer",V(-10.83,1.021,-23.28),0.,.31,self,false)
 furnishing("office_chair",V(-2.27,0,-20.4),2.85,1.05)
 furnishing("intercom_with_screen",V(-4.74,.96,-24.76),0.,.46,self,false)
 furnishing("basic_camera",V(6.94,9.023,-35.62),.56,.128,self,false)
 furnishing("open-cardboard-box",V(-8.04,4,-31.97),.13,.53)
 furnishing("desk_lamp1",V(-8.73,5.025,-12.16),2.31,.45,self,false)
 model("bleach_bottle",V(-8.26,-2.981,-28.26),-.32)
 model("bleach_bottle",V(-8.171,-2.981,-28.61),.54,.87)
 furnishing("medicoscopia_bottle",V(-8.711,5.027,-23.07),1.12,.19,self,false)
 furnishing("electricWheelchair",V(1.94,0,-30.89),-1.06,1.14)
 furnishing("coffee_machine",V(-5.57,5.027,-23.46),0,.4,self,false)
 furnishing("industrial_storage_cart",V(-12.72,-4,-23.53),.29,1.46)
 furnishing("hand_truck",V(-6.82,-4,-24.34),-PI/2,1.49)
 stock_shelf(V(-8.02,-4,-21.49),2.54/21.405,1)
 furnishing("steel_frame_shelves_01",V(-8.02,-4,-21.49),PI,2.54)
 furnishing("plastic_container",V(-9.57,-4,-21.84),-.12,.49)
 furnishing("trashbag",V(-10.43,-4,-21.88),0,.62)
 var at=V(4.81,-2.55,-30.46)
 valve_mount=add(self,Node3D.new(),at)
 piece("stem",valve_mount,V(0,0,.028),V(.197,.211,.374),brass3)

 var face=at+V(0,.581,-.044)
 piece("gauge",self,face,V(.496,.496,.082),brushed)
 for j in 9:
  var angle=(j-4)*.46
  mark(self,face+V(.173*sin(angle),.173*cos(angle),.064),str(j),str(j),.00079,Color("5af4ac") if j==4 else Color("ffffff")).shaded=false

 pressure_needle=mobile(add(self,Node3D.new(),face+V(0,0,.077)))
 piece("needle",pressure_needle,V(0,.078,0),V(.014,.179,.008),ink)
 # Clue in the plaster, beside the admissions safe. It dries out on use.
 stain=mobile(add(self,Node3D.new(),V(-8.68,2.19,-24.86)))
 var digits=mark(stain,V(0,0,.005),"4  1  7","4  1  7",.0067,Color("78201a"))
 digits.font=preload("res://art/Amiri.ttf")
 digits.rotation.z=.079
 spill(stain,V(-.32,-.189,.002),1,Vector2(.13,.185),false)

 # No menu at the combination lock. Turn the separate wheels on the safe.
 var safe=add(self,Node3D.new(),V(-7.205,1.23,-24.39))
 piece("counter",safe,V(0,-.881,0),V(1.38,.694,.807),rail,true)
 var casing=matte3("545e5d",.6,.47)
 var ratio=V(.029,.05,.02)
 imported_part(safe,"shell",V(0,-.034,0),ratio,casing)
 for side in [-1,1]:
  solid(safe,V(.065,1.,.75),V(.606*side,-.034,0))
  solid(safe,V(1.19,.086,.74),V(0,-.034+.45*side,0))
 safe_front=mobile(add(safe,Node3D.new(),V(.564,-.034,.374)))
 imported_part(safe_front,"vault",V(-.564,0,-.374),ratio,matte3("485253",.54,.39))
 solid(safe_front,V(1.1,.752,.038),V(-.56,0,-.024))
 for i in 3:
  var center=V(-.78+i*.252,.047,.045)
  var disc=mobile(add(safe_front,Node3D.new(),center))
  imported_part(disc,"wheel",V(.0489*4.1,0,-3.406),V(.041,.041,.18),ink)
  for n in 10:
   var a=TAU*n/10.
   var digit=mark(disc,V(-sin(a)*.075,cos(a)*.075,.037),str(n),str(n),.00073)
   digit.rotation.z=a
   digit.shaded=false
  mark(safe_front,center+V(0,.135,.006),"▼","▼",.00081,GOLD).shaded=false
  combination.append(disc)
  register("wheel"+str(i),safe_front,center+V(0,0,.053),"أدر القرص","Turn dial")
 piece("pull",safe_front,V(-.995,.01,.071),V(.34,.058,.157),brass3).rotation.z=PI/2
 register("safe",safe_front,V(-.995,0,.134),"اسحب المزلاج","Try latch")
 field_item("uv",V(0,-.385,.201),"مصباح بنفسجي","UV lamp",safe)
 # A chart whose original writing only fluoresces in violet light.
 piece("lightbox",self,V(-8.03,5.86,-23.84),V(2.42,.88,.062),ivory3)
 ink_canvas=add(self,SubViewport.new())
 ink_canvas.size=Vector2i(1152,256)
 ink_canvas.transparent_bg=true
 ink_canvas.render_target_update_mode=SubViewport.UPDATE_ONCE
 ink_caption=textlabel(ink_canvas,"12    →    14",0,0,1152,256,158,Color.WHITE)
 ink_caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 ink_caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 erased_chart=film_plane(self,V(-8.03,5.86,-23.802),Vector2(1.86,.42))
 var fluorescence=ShaderMaterial.new()
 fluorescence.shader=preload("res://art/shift/uv.gdshader")
 fluorescence.set_shader_parameter("chart",ink_canvas.get_texture())
 erased_chart.material_override=fluorescence
 erased_chart.visible=false
 register("chart",self,V(-8.03,5.86,-23.78),"افحص الحبر","Inspect ink",2.5)
 uv_beam=add(cam,SpotLight3D.new())
 uv_beam.light_color=Color("7115ff")
 uv_beam.spot_range=7.6
 uv_beam.spot_angle=24
 uv_beam.light_energy=13.8
 uv_beam.light_cull_mask=130|4096
 uv_beam.layers=255
 uv_beam.position=V(.04,-.042,-.13)
 uv_beam.spot_attenuation=.72
 uv_beam.visible=false
 # The mortuary's support rooms have separate functions and footprints.
 slab(10,18,-30,-21,8,tile)
 partition(8,18,-30,-21,rail,-25.5,true,true)
 partition(8,-21,10,18,plaster)
 door("lab",V(10,8,-25.57),-PI/2,"التحميض","Darkroom")
 partition(8,-30,10,18,bone,15.46)
 door("clean",V(15.46,8,-30),0,"التعقيم","Sterile")
 slab(10,18,-38,-30,8,bone)
 partition(8,18,-38,-30,rail,null,true)
 partition(8,-38,10,18,bone)
 lamp_at(V(14,8,-25),true,1.83)
 lamp_at(V(14,8,-34))
 counter_top(V(12.54,8,-29.24),3.83)
 field_item("slide",V(11.225,9.026,-29.06),"لوح الأشعة","Negative")
 for j in 3:
  var pos=V(11.975+j*.818,9.069,-29.26)
  piece("tray",self,pos,V(.741,.099,.612),brushed)
  var tray3=mobile(piece("slide",self,pos+V(0,.052,0),V(.666,.017,.527),[maroon,rail,dark3][j]))
  trays.append(tray3)
  var label=[["المثبّت","Fixer"],["المُظهِّر","Developer"],["ماء","Water"]][j]
  plaque(pos+V(0,.348,-.603),0,label[0],label[1],.718)
  register("bath"+str(j),self,pos+V(0,.083,0),label[0],label[1])
 plaque(V(12.77,9.958,-29.857),0,"١  مُظهّر     ٢  ماء     ٣  مثبّت","1 Developer    2 Water    3 Fixer",3.42)
 model("security_light",V(12.81,10.52,-29.14),PI,.76)
 light(V(12.81,10.42,-29.35),RED,1.27,2.52)
 var desk=V(16.942,8,-28.954)
 tray("labdrawer",desk+V(0,.861,0),1.12,.693,.288,"861")
 piece("counter",self,desk+V(0,.343,-.34),V(1.12,.686,.695),desk_wood,true)
 piece("worktop",self,desk+V(0,1.049,-.34),V(1.16,.064,.754),brushed)
 field_item("seal",V(.264,-.082,-.303),"ختم الطبيب","Seal",drawers.labdrawer.n)
 model("desk_lamp_arm_01",desk+V(0,1.09,-.285),-.6)
 for j in 3:
  var p=V(11.476+2.35*j,8,-36.95)
  model("steel_frame_shelves_01",p,0,.123)
  stock_shelf(p,.123,j+2)
  solid(self,V(1.5,1.92,.56),p+Vector3.UP*.96)
  for n in 3:model("cardboard_box_01",p+V((n-1)*.52,.012,.51),.21*n,.74)
 cart(add(self,Node3D.new(),V(11.29,8,-32.72)),0)
 counter_top(V(14.03,8,-34),2.88)
 model("metal_toolbox",V(14.51,9.042,-34),.6,.94)
 register("autoclave",self,V(14.52,9.18,-33.95),"صندوق الأدوات","Open instrument case")
 plate_light=mobile(add(self,Node3D.new(),V(6.56,9.948,-37.608)))
 mark(plate_light,Vector3.ZERO,"861   /   14","861   /   14",.00218,Color("ffcc80")).shaded=false
 # Quiet room to the west of Viewing.
 slab(-18,-11,-21,-13,8,desk_wood)
 door("quiet",V(-11,8,-16.29),PI/2,"غرفة العائلة","Family")
 partition(8,-18,-21,-13,plaster,-17,true,true)
 partition(8,-13,-18,-11,plaster)
 partition(8,-21,-18,-14,plaster)
 lamp_at(V(-14.6,8,-16),true,1.41)
 for i in 3:
  var p=V(-16.57+i*1.53,8,-13.93)
  model("modern_arm_chair_01",p,PI)
  solid(self,V(1.02,1.,.88),p+Vector3.UP*.5)
 counter_top(V(-15.27,8,-19.64),2.71)
 model("antique_ceramic_vase_01",V(-15.8,9.029,-19.68),.44)
 model("vintage_suitcase",V(-12.72,8,-19.44),-.7)
 register("flowers",self,V(-15.81,9.22,-19.68),"افحص المزهرية","Inspect vase")
 pressed=mobile(add(self,Node3D.new(),V(5.96,9.131,-35.46)))
 mark(pressed,Vector3.ZERO,"تمّ","FILED",.00053,Color("93130c")).rotation.x=-PI/2
 install_strike()
 make_exit()
 build_visions()

func one_audio(key,clips):
 if story.has("heard_"+key):return
 story["heard_"+key]=true
 if key=="projection" or key.begins_with("paper") or key in ["names","backwards"]:recorded(clips)
 else:sequence_voice(clips)

func recorded(clips):
 for number in clips:queue.append(number+1000)

func line_voice(key):
 silence()
 voice.stream=load("res://sound/"+key+".ogg")
 voice.play()

func update_ink():
 erased_chart.visible=uv_beam.visible and cam.position.distance_squared_to(erased_chart.position)<81.
 if not erased_chart.visible:return
 var names=story.has("pair")
 var caption=t("سامر  •  زائر     نادر  •  مريض","SAMIR  /  VISITOR     NADIR  /  PATIENT") if names else "12    →    14"
 if ink_caption.text!=caption:
  ink_caption.text=caption
  ink_caption.add_theme_font_size_override("font_size",49 if names else 158)
  ink_canvas.render_target_update_mode=SubViewport.UPDATE_ONCE
 var sh=erased_chart.material_override
 sh.set_shader_parameter("origin",uv_beam.global_position)
 sh.set_shader_parameter("axis",-uv_beam.global_basis.z)
 var ray=erased_chart.position-uv_beam.global_position
 if state!="play" or ray.length()>2.57 or ray.normalized().dot(-uv_beam.global_basis.z)<.96:return
 if not visible_to(cam.position,erased_chart.position,[player.get_rid()]):return
 if current_lead()=="violet":
  additional_action("chart")
 elif current_lead()=="proof":path_action("chart")

func sync_rooms():
 if not is_instance_valid(safe_front):return
 for i in 3:combination[i].rotation.z=-TAU*int(story.get("wheel"+str(i),0))/10.
 safe_front.rotation.y=1.5 if story.has("cipher") else 0.
 stain.visible=not story.has("cipher")
 valve_wheel.visible=story.has("fitted")
 pressure_needle.rotation.z=-.66*(2.-int(story.get("turns",0)))
 valve_wheel.rotation.z=PI*.5*int(story.get("turns",0))
 plate_light.visible=story.has("examined")
 pressed.visible=story.has("certified")
 erased_chart.visible=false
 for j in trays.size():trays[j].position.y=9.121+(.017 if int(story.get("bath",0))>0 and [1,2,0][int(story.bath)-1]==j else 0.)
 for i in call_points.size():call_points[i].visible=not story.has("answer"+str(i))
 if story.has("sealed"):
  doors.start.goal=0.
  if doors.start.turn<=0:
   doors.start.phase=0.
   doors.start.leaf.rotation.y=0.

func fixtures(i):
 var k="answer"+str(i)
 audio("click",-16,false,.84)
 match i:
  0:
   if not story.has(k):
    recorded([41,11])
    info("صوت الحارس يأتي من قناتين. في الثانية أسمع نفسي أجيبه.","Two channels carry the guard. On the second I hear myself answer.",6)
  1:
   if not story.has("fitted"):
    if held_id()!="handle":info("المحور بلا عجلة.","The spindle is bare.");return
    story.fitted=true
    bag.erase("handle")
    equip("torch")
    sync_rooms()
    save()
    return
   var prior=valve_wheel.rotation.z
   story.turns=mini(2,int(story.get("turns",0))+1)
   if int(story.turns)==2:
    story.vent=true
    one_audio("knocks",[89,90])
   sync_rooms()
   create_tween().tween_property(valve_wheel,"rotation:z",valve_wheel.rotation.z,.29).from(prior)
   audio("Gate_Open",-18,false,.6,valve_wheel.position)
   if not story.has("vent"):save();return
  2:audio("tick",-12,false,.52);one_audio("backwards",[108])
  3:one_audio("names",[47,48,49])
  4:audio("Blood_Drip",-16,false,1.6);info("البخار يكشف أثر كتابة على اللوح.","Steam outlines erased writing on the chart.")
  5:audio("Gate_Open",-23,false,1.7);one_audio("shirt",[40,50])
  6:toggle_bulb("records");one_audio("pencil",[51,64])
  7:
   audio("step2",-17,false,.88,cam.position+cam.basis.z*1.1)
   info("صدر صوت مزلاج من المختبر.","A latch clicked in the lab.")
  8:toggle_bulb("lamp1")
 story[k]=true
 call_points[i].visible=false
 save()

func additional_action(id):
 if id.begins_with("echo"):
  fixtures(int(id.trim_prefix("echo")))
 elif id.begins_with("wheel"):
  story[id]=(int(story.get(id,0))+1)%10
  var wheel3=combination[int(id.right(1))]
  var angle=-TAU*story[id]/10.
  wheel3.rotation.z=angle+TAU/10.
  create_tween().tween_property(wheel3,"rotation:z",angle,.136).set_trans(Tween.TRANS_SINE)
  audio("click",-12,false,1.48)
 elif id=="safe":
  if [int(story.get("wheel0",0)),int(story.get("wheel1",0)),int(story.get("wheel2",0))]!=[4,1,7]:
   audio("latch",-14)
   return true
  story.cipher=true
  stain.visible=false
  create_tween().tween_property(safe_front,"rotation:y",1.5,.49).set_trans(Tween.TRANS_SINE)
  audio("open",-16)
 elif id=="chart":
  if held_id()!="uv" or not uv_on:
   info("سُحبت الورقة. بقي أثر الحبر.","Only a trace of ink remains.")
   return true
  story.violet=true
  audio("click",-16)
 elif id.begins_with("bath"):
  if held_id()!="slide":info("الحوض جاهز للّوح.","The tray is ready for a plate.");return true
  if story.has("developed"):return true
  var j=int(id.right(1))
  var step=int(story.get("bath",0))
  story.bath=step+1 if j==[1,2,0][step] else int(j==1)
  audio("Blood_Drip",-11,false,1.55)
  var tray3=trays[j]
  var motion=create_tween()
  motion.tween_property(tray3,"position:y",9.15,.163)
  motion.tween_property(tray3,"position:y",9.121,.21)
  if story.bath==3:
   story.developed=true
   info("ظهرت ضلوع طفل. الرقم في الهامش ٨٦١.","A child’s ribs appear. The margin reads 861.")
  elif not story.bath:info("تعكّرت الصورة. ابدأ بمحلول الإظهار.","The image clouded. Start again with developer.")
 elif id=="xray" and story.has("developed") and held_id()=="slide":
  story.examined=true
  plate_light.visible=true
  audio("click",-12)
  info("ملف ٨٦١. نقل إلى البراد ١٤. المهنة في السجل تخصّ الزائر.","Chart 861. Transferred to cold drawer 14. They copied the visitor’s details.",6)
 elif id=="register" and story.has("matched") and not story.has("certified") and not story.has("previous"):
  if held_id()!="seal":info("الطلب بلا ختم.","The petition is unsigned.");return true
  story.certified=true
  pressed.visible=true
  audio("slam",-18,false,1.54)
 elif id=="labdrawer" and not story.has("answer7"):
  audio("latch",-12)
  info("قفل كهربائي.","Electric lock.")
 elif id=="release":
  if required_key("exit")!="":return true
  finish_start()
 elif id.begins_with("wash"):
  audio("Gate_Open",-19,false,1.4)
  if id=="wash1":info("ورقة مبلّلة داخل الزجاج. «أعيدوا ملابسه لأمّه».","A wet label behind the glass. “Return his clothes to his mother.”")
  else:info("الأسطوانة فارغة.","The drum is empty.")
 elif id=="flowers":
  info("الماء دافئ. ترك أحدهم في القاع خاتمًا ومعه خصلة شعر.","The water is warm. A ring and a lock of hair lie at the bottom.",5)
  one_audio("family",[27])
 elif id=="autoclave":
  audio("click",-19)
  info("مقصّ ولفافة شاش. هناك فراغ على شكل مفتاح.","Scissors and gauze. An empty recess shaped like a key.")
 else:return false
 save()
 return true

func build_visions():
 # Each memory plays only after its physical trigger. It cannot despawn while
 # still in the cone of sight. It never blocks a passage or a target.
 apparition=mobile(add(self,Node3D.new()))
 var phantom=actor("mother",Vector3.ZERO,0)
 phantom.reparent(apparition)
 var brother=actor("samir",Vector3.ZERO,0)
 brother.reparent(apparition)
 for body in [brother,phantom,hall_ghost]:
  for part in body.find_children("*","MeshInstance3D",true,false):
   var vapor=ShaderMaterial.new()
   vapor.shader=preload("res://art/apparition.gdshader")
   part.material_override=vapor
   part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 model("wheelchair_01",Vector3.ZERO,0,1.,apparition)
 model("Rockingchair_01",Vector3.ZERO,0,1.,apparition)
 for n in apparition.get_children():n.visible=false
 apparition.visible=false
 visions=[
  ["bell",V(2.94,0,-12.07),0],["footage",V(-2.51,-4,-14.45),2],
  ["handle",V(-8.18,-4,-29.53),1],["vent",V(1.48,-4,-23.02),3],
  ["power",V(-4.42,-4,-19.94),1],["call",V(-1.26,0,-11.78),0],
  ["cipher",V(-10.22,0,-21.4),3],["uv",V(3.62,0,-19.64),2],
  ["band",V(-6.07,4,-13.93),0],["violet",V(-5.41,4,-21.56),1],
  ["cord",V(1.2,4,-11.89),2],["file",V(-2.14,4,-26.85),1],
  ["sync",V(12.5,4,-28.3),0],["kicked",V(-8.48,8,-15.31),1],
  ["witness",V(4.21,8,-14.71),3],["slide",V(16.66,8,-22.39),2],
  ["developed",V(12.84,8,-32.46),0],["key",V(1.05,8,-30.79),1],
  ["certified",V(-8.31,8,-25.87),2],["named",V(2.43,0,-20.4),0]]

func clear_visions():
 gaze=false
 echo_seen=false
 vision_id=-1
 vision_seen=false
 hallucination=0.
 last_fright=0.
 apparition.visible=false

func seize_gaze():
 if gaze:return
 gaze=true
 player.velocity=Vector3.ZERO
 walking=false
 audio("apparition",-.6,false,.92)
 if not story.has("lookaway"):
  story.lookaway=true
  line_voice("lookaway")

func ghost_visible(base):
 for h in [.66,1.22,1.63]:
  var pos=base+Vector3.UP*h
  if cam.is_position_in_frustum(pos) and visible_to(cam.position,pos,[player.get_rid()]):return true
 return false

func visions_tick(dt):
 if not gaze:hallucination=move_toward(hallucination,0.,dt*3.8)
 last_fright=maxf(0.,last_fright-dt)
 if not stage or not story.has("entered"):return
 if vision_id<0:
  if last_fright>0 or echo_seen:return
  for i in visions.size():
   var beat=visions[i]
   if not story.has(beat[0]) or story.has("vision"+str(i)):continue
   var p=beat[1]
   if absf(p.y-player.position.y)>1. or p.distance_to(player.position)>13. or p.distance_to(player.position)<2.86:continue
   if in_sight(p+Vector3.UP):continue
   vision_id=i
   apparition.position=p
   apparition.visible=true
   apparition.rotation.y=atan2(player.position.x-p.x,player.position.z-p.z)
   for j in apparition.get_child_count():apparition.get_child(j).visible=j==beat[2]
   audio("step2",-19,false,.79,p)
   break
  return
 var p=apparition.position
 if apparition.get_child(0).visible or apparition.get_child(1).visible:
  var body=apparition.get_child(0 if apparition.get_child(0).visible else 1)
  body.position.y=.17+.048*sin(time*1.76)
  body.scale=Vector3.ONE*(1.+.14*hallucination+.035*sin(time*2.2))
  body.rotation.z=.084+.04*sin(time*1.17)
  pose(body,"Rest",fmod(time,2.78))
 for index in [2,3]:
  var prop=apparition.get_child(index)
  if prop.visible:
   prop.rotation.z=.084*sin(time*1.2)
   prop.position.y=.036+.034*cos(time*1.2)
 var seen=ghost_visible(p)
 if seen:hallucination=move_toward(hallucination,1.,dt*6.4)
 if seen and not vision_seen:
  vision_seen=true
  hallucination=.12
  seize_gaze()
 if vision_seen and not seen or player.position.distance_to(p)>15. or absf(player.position.y-p.y)>2.12:
  if vision_seen:story["vision"+str(vision_id)]=true
  apparition.visible=false
  vision_id=-1
  vision_seen=false
  gaze=echo_seen
  last_fright=3.
var gaze_warning
var gaze=false
var surge=-1.
var bell_base
var bell_detail
func bell_model(id):
 var n=add(bell,load("res://art/supply/"+id+".glb").instantiate(),V(0,.089,0))
 n.scale=Vector3.ONE*.28
 for mesh in n.find_children("*","MeshInstance3D",true,false):
  mesh.layers=128
  var base=str(mesh.name).begins_with("body0")
  var metal=matte3("282729" if base else "ffda14",.20 if base else .39,.39 if base else .234)
  if not base:
   metal.emission_enabled=true
   metal.emission=Color("f6dc12")
   metal.emission_energy_multiplier=.19
  mesh.material_override=metal
 return n

func ring_bell():
 audio("counterbell",-6,false,randf_range(.976,1.021),bell.position)
 for n in [bell_base,bell_detail]:
  if not n:continue
  for key in n.find_children("plunger*","Node3D",true,false):
   var rest=key.get_meta("home",key.position.y)
   key.set_meta("home",rest)
   var tr=create_tween()
   tr.tween_property(key,"position:y",rest-.047,.055)
   tr.tween_property(key,"position:y",rest,.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func bell_tick(dt):
 var near=opt.detail>0 and not (modest_device or touch_mode) and cam.position.distance_squared_to(bell.position)<3.25
 if near and not bell_detail:bell_detail=bell_model("service_near")
 if bell_detail:bell_detail.visible=near
 bell_base.visible=not near
 if surge<0:return
 var prev_time=surge
 surge+=dt
 if prev_time<1.12 and surge>=1.12:audio("counterbell",-16,false,.87,V(-5,-3,-18))
 if prev_time<2.1 and surge>=2.1:audio("switch151",-6,false,.78,V(1,2,-18))
 if surge>=2.1:
  var spark=0.07 if surge<2.32 or (surge>2.65 and surge<2.86) else .83
  for unit in floor_lamps:
   unit[0].light_energy=unit[1]*spark
   for diffuser in unit[2]:diffuser.emission_enabled=spark>.5
 if surge>=3.26:
  surge=-1.
  audio("slam",-16,false,.67,V(0,-3,-22))
  refresh_power()
  info("ردّ الجرس من القبو. ماذا كتبوا في سجل المناوبة؟","A second bell, downstairs. What did the night shift write?",4.)

func utility(id,p,place3,size,surface):
 var node=add(p,MeshInstance3D.new(),place3)
 node.mesh=load("res://art/supply/"+id+".obj")
 node.scale=size
 node.material_override=surface
 node.set_meta("module",id)
 return node

# Deform a subdivided Poly Haven wire in its own frame. Keep an identical
# centre line at every LOD so connector positions never move with the camera.
var tails=[]
func flex(a,b,c,d,radius=.006,shade="242429"):
 var shader=ShaderMaterial.new()
 shader.shader=preload("res://art/shift/loom.gdshader")
 for pair in [["rubber","Diffuse"],["relief","nor_gl"],["wear","Rough"]]:
  shader.set_shader_parameter(pair[0],load("res://art/shift/flex_"+pair[1]+".jpg"))
 var direction=(d-a).normalized()
 var guide_axis=Vector3.RIGHT if absf(direction.x)<.49 else Vector3.FORWARD
 shader.set_shader_parameter("guide",guide_axis)
 shader.set_shader_parameter("first",b-a)
 shader.set_shader_parameter("second",c-a)
 shader.set_shader_parameter("end_point",d-a)
 shader.set_shader_parameter("dye",Color(shade))
 shader.set_shader_parameter("radius",radius)
 var shape=AABB(Vector3.ZERO,Vector3.ZERO).expand(b-a).expand(c-a).expand(d-a).grow(radius*2)
 var cable=imported_part(self,"flex_far",a,Vector3.ONE,shader)
 cable.custom_aabb=shape
 cable.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 tails.append([cable,a+shape.get_center(),a,d])

func cable_detail(center):
 var near=preload("res://art/shift/flex.obj")
 var far=preload("res://art/shift/flex_far.obj")
 for line in tails:
  var close=(1.68 if touch_mode or modest_device else 3.8)+(.38 if line[0].mesh==near else 0.)
  var wanted=near if line[1].distance_squared_to(center)<close*close else far
  if line[0].mesh!=wanted:line[0].mesh=wanted

var bakelite
var socket_trim
func socket(at,device,yaw=0.,floor_box=false):
 var dock=add(self,Node3D.new(),at)
 dock.rotation=V(-PI/2 if floor_box else 0.,yaw,0)
 imported_part(dock,"recess",Vector3.ZERO,Vector3.ONE,socket_trim)
 imported_part(dock,"europlug",V(0,0,.001),Vector3.ONE,bakelite)
 var plug=dock.to_global(V(0,0,.059))
 var forward=dock.global_basis.z
 var tip=plug+forward*.074
 var bend=device-forward*minf(.136,plug.distance_to(device)*.24)
 if not floor_box:
  bend.y-=minf(.19,plug.distance_to(device)*.32)
  bend.x+=.049*cos(yaw)
 else:
  bend=plug.lerp(device,.76)+V(.037,-.138,.061)
 flex(plug,tip,bend,device,.0057)

func install_mains():
 bakelite=matte3("302e2a",.06,.43)
 socket_trim=matte3("c4bca7",.06,.51)
 var j=V(.23,-3.19,-30.809)
 utility("junction",self,j,V(.29,.29,.154),steel3)
 # Generator tails share the gland. Each insulated conductor has its own ferrule.
 for i in 6:
  var stripe=["262323","232528","393637","201f21","15161a","2d2824"][i]
  var a=V(-.88+.034*i,-3.24,-29.95)
  var d=j+V(-.12,.025*(i-2.5),.03)
  flex(a,a+V(-.21,-.49,-.46),d+V(-.51,-.42-.058*i,.03*i),d,.013,stripe)
  var pin=utility("mount",self,d,V(.046,.06,.044),steel3)
  pin.rotation.z=PI/2
 for bank in 2:
  var base=1.73 if bank==0 else 3.43
  for i in 6:
   var col=["a68c44","415982","9b4134","40594a","252528","1f2125"][i]
   var start=j+V(.117,.024*(i-2.5),bank*.05-.024)
   var end=V(base+.056*(i-2.5),-2.88,-30.736)
   var anchor=V(base-.452,-3.46-.032*i-.23*bank,-30.781+.028*bank)
   flex(start,start+V(.43,-.29-.05*i,.082),anchor+V(-.36,-.09,.009),anchor,.0104,col)
   flex(anchor,anchor+V(.29,0,.026),end+V(.02,-.48,.018*i),end,.0104,col)
   utility("mount",self,end+V(0,-.047,0),V(.04,.071,.04),steel3)
 for i in 3:
  var x=-10.72+i*.97
  socket(V(x,-2.22,-20.873),V(x,-2.57,-20.38))
  var z=-29.65+i*1.24
  socket(V(-13.873,-2.17,z),V(-13.57,-2.68,z),PI/2)
  pipe_run(self,V(-13.81,-2.28,z+.21),V(-13.81,-4,z+.21),.028,brushed)
  pipe_run(self,V(-13.81,-2.72,z+.21),V(-13.51,-2.72,z+.21),.028,brushed)
 for pair in [[V(-12.1,-2.53,-20.873),V(-12.1,-2.91,-20.14)],[V(2.5,1.44,-24.873),V(2.5,1.08,-24.47)],[V(-5.57,5.35,-23.873),V(-5.57,5.09,-23.46)],[V(-8.,5.35,-23.873),V(-8.,5.07,-23.37)],[V(6.56,9.27,-37.873),V(6.56,9.68,-37.71)]]:
  socket(pair[0],pair[1])
 socket(V(-6.127,.53,-12.49),V(-6.35,.27,-12.49),-PI/2)
 for point in [V(-8.73,5.069,-12.16),V(-3.23,1.068,-19.05),V(9.56,5.12,-28.58),V(-10.89,1.08,-23.32),V(-8.48,1.068,-23.51),V(2.19,5.07,-30.61),V(7.49,9.07,-35.65)]:
  var foot=V(point.x+.1,floorf(point.y)-.98,point.z-.43)
  socket(foot,point,0.,true)

const CARRY={
 "torch":Vector3(0.,-.012,.03),"uv":Vector3(-.013,.008,-.15),
 "badge":Vector3(-.053,.055,.52),"slide":Vector3(-.032,.034,.64),
 "band":Vector3(-.042,.035,.61),"recording":Vector3(-.02,.04,.57),
 "key":Vector3(-.056,.036,.41),"pliers":Vector3(-.03,.026,.29),
 "screwdriver":Vector3(-.014,.016,-.28),"fuse":Vector3(-.055,.046,.18),
 "seal":Vector3(-.063,.041,.19),"cup":Vector3(-.043,.032,.38),
 "handle":Vector3(-.051,.025,.17),"reel":Vector3(-.041,.039,.41),
 "crowbar":Vector3(-.032,.019,-.17)}

var bag_buttons={}
var belt_offset=-1
var bag_press={}
var drops={}
var native_targets={}
func bag_input(event):
 var touch=event is InputEventScreenTouch or event is InputEventScreenDrag
 var mouse=not touch_mode and state=="inventory" and (event is InputEventMouseMotion or event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT)
 if not touch and not mouse:return false
 if stalk!="" or state not in ["play","inventory"] or closeup or kick_age>=0 or pry_id!="":return false
 var motion=event is InputEventMouseMotion or event is InputEventScreenDrag
 var p=event.position
 var idx=event.index if touch else -1
 if not motion and event.pressed:
  if not bag_press.is_empty():return false
  var name3=""
  if state=="inventory":
   for id in bag_buttons:
    if bag_buttons[id].get_global_rect().has_point(p):name3=id
  elif bag_ui.visible:
   for tile in belt:
    if tile[0].visible and tile[0].get_global_rect().has_point(p):name3=tile[0].get_meta("item")
  if name3=="":return false
  var offset=clampi(bag.find(held_id())-1,0,maxi(0,bag.size()-3)) if belt_offset<0 else belt_offset
  bag_press={"pointer":idx,"mode":state,"id":name3,"at":p,"start":offset,"swipe":false,"time":Time.get_ticks_msec()}
  return true
 if bag_press.is_empty() or bag_press.pointer!=idx:return false
 var delta=p-bag_press.at
 if delta.length()>13.:bag_press.swipe=true
 if bag_press.swipe and state=="play":
  belt_offset=clampi(bag_press.start-roundi(delta.x/59.),0,maxi(0,bag.size()-3))
  update_belt()
 if motion:return true
 var contact=bag_press
 bag_press={}
 if contact.swipe or event.canceled or not contact.id in bag:return true
 if Time.get_ticks_msec()-contact.time>=550:
  drop_object(contact.id)
  if state=="inventory":back()
 elif state=="inventory":inspect_item(contact.id)
 else:equip(contact.id)
 return true

func restore_drops():
 for id in drops:
  drops[id].queue_free()
  targets[id]=native_targets[id]
 drops.clear()
 if native_targets.is_empty():native_targets=targets.duplicate()
 if not story.has("drops"):story.drops={}
 for id in story.drops:
  var xyz=story.drops[id]
  place_drop(id,V(xyz[0],xyz[1],xyz[2]))

func place_drop(id,position3):
 var root=mobile(add(self,Node3D.new(),position3))
 if id=="torch":torch_body(root)
 else:item_shape(root,id)
 if id in ["pliers","screwdriver","reel"]:root.rotation.x=PI/2
 if id=="recording":root.rotation.x=0.
 var bottom=0.
 for mesh in root.find_children("*","VisualInstance3D",true,false):
  mesh.layers=130
  if mesh is MeshInstance3D:
   var box=mesh.global_transform*mesh.get_aabb()
   bottom=minf(bottom,box.position.y-position3.y)
 root.position.y-=bottom
 drops[id]=root
 register(id,root,Vector3.ZERO,"استعد "+catalog[id][0],"Pick up "+catalog[id][1],2.65)

func drop_object(id):
 if not id in bag or state not in ["inventory","play"] or kick_age>=0 or closeup or stalk!="":return
 var pos=player.position
 var direction=Vector3.FORWARD.rotated(Vector3.UP,facing)
 var space=get_world_3d().direct_space_state
 var target=null
 for length in [1.13,.83,.57,.32]:
  var point=pos+direction*length
  var origin=point+Vector3.UP*.54
  var q=PhysicsRayQueryParameters3D.create(origin,point-Vector3.UP*.48,1,[player.get_rid()])
  var hit=space.intersect_ray(q)
  if hit.is_empty() or hit.normal.y<.96 or absf(hit.position.y-pos.y)>.15:continue
  var landing=hit.position+Vector3.UP*.008
  if not visible_to(pos+Vector3.UP*.71,landing+Vector3.UP*.075,[player.get_rid()]):continue
  var clear=true
  for other in drops.values():
   if other.position.distance_to(landing)<.25:clear=false
  if not clear:continue
  target=landing
  break
 if target==null:
  info("احتاج مساحة على أرض مستوية.","I need a clear patch of level floor.")
  return
 var old_id=held_id()
 belt_offset=-1
 bag.erase(id)
 if old_id==id and not bag.is_empty():equip(bag[0])
 if id=="torch":flashlight=false
 place_drop(id,target)
 story.drops[id]=[target.x,target.y,target.z]
 var end=drops[id].position
 drops[id].create_tween().tween_property(drops[id],"position",end,.33).from(pos+Vector3.UP*.86+direction*.29).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
 audio("click",-16,false,.69,target)
 scheduler.index_targets(targets)
 refresh_items()
 save()

var reel_start
var reel_age=0.
var reel_return=false
var reel_finger=-2
var reel_last=0.
var reel_delta=0.
var reel_reference
var reel_readout
var reel_start_fov=0.
const REEL_PITCH=TAU/14.
func open_reel(rewind):
 state="reel"
 reel_return=rewind
 reel_finger=-2
 reel_delta=0.
 reel_start=cam.transform
 reel_start_fov=cam.fov
 reel_age=0.
 film_clock=0.
 if touch_mode:pad.cancel()
 menu.visible=false
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 update_reel()

func update_reel():
 spool.rotation.z=-int(story.get("dial",0))*REEL_PITCH
 refresh_case()

func reel_tick(dt):
 reel_age+=dt
 var dest=Transform3D(Basis.IDENTITY,spool.position+V(-.037,-.008,.52))
 var u=smoothstep(.0,.68,reel_age)
 cam.transform=reel_start.interpolate_with(dest,u)
 cam.fov=lerpf(reel_start_fov,36.,u)


func reel_input(e):
 if e is InputEventKey and e.pressed and not e.echo:
  match e.physical_keycode:
   KEY_ESCAPE:close_reel()
   KEY_E,KEY_ENTER:confirm_reel()
   KEY_LEFT:turn_reel(-1)
   KEY_RIGHT:turn_reel(1)
  return true
 if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
  turn_reel(1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -1)
  return true
 var touch=e is InputEventScreenTouch or e is InputEventScreenDrag
 if touch_mode and not touch:return false
 if not touch and not (e is InputEventMouseMotion or e is InputEventMouseButton):return false
 var idx=e.index if touch else -1
 if reel_age<.45:return true
 var center3=cam.unproject_position(spool.global_position+V(0,0,.021))
 var radius=center3.distance_to(cam.unproject_position(spool.global_position+V(.126,0,.021)))
 var rel=e.position-center3
 if e is InputEventScreenTouch or e is InputEventMouseButton:
  if not e.pressed:
   if reel_finger!=idx:return false
   reel_finger=-2
   update_reel()
   confirm_reel()
   return true
  if rel.length()>radius*1.17:
   close_reel()
   return true
  reel_finger=idx
  reel_last=rel.angle()
  reel_delta=0.
  return true
 if reel_finger!=idx:return false
 if rel.length()<17.:return true
 reel_delta+=angle_difference(reel_last,rel.angle())
 reel_last=rel.angle()
 while absf(reel_delta)>=REEL_PITCH:
  var dir=signi(roundi(reel_delta*100.))
  turn_reel(dir)
  reel_delta-=dir*REEL_PITCH
 spool.rotation.z=-int(story.get("dial",0))*REEL_PITCH-reel_delta
 return true

func turn_reel(dir):
 var m=int(story.get("dial",0))
 story.dial=clampi(m+dir,0,9)
 if m==story.dial:return
 audio("switch151",-11,false,1.31)
 update_reel()

func confirm_reel():
 if int(story.get("dial",0))!=(3 if reel_return else 7):
  return
 if reel_return:story.rewind=true
 else:
  story.sync=true
  film_clock=7.
  sequence_voice([87,88,89,90])
  create_tween().tween_property(spool,"rotation:z",spool.rotation.z+TAU*3,5.)
 close_reel()

func close_reel():
 reel_finger=-2
 cam.transform=reel_start
 cam.fov=reel_start_fov
 menu.modulate.a=1.
 prev="play"
 resume()
 refresh_case()
 save()

var stalk=""
var pursuer
var blind
var stalk_age=0.
var track_time=0.
var last_safe={}
var hide_id=""
var escape_angle=0.
var destination3=Vector3.ZERO
func shadow_actor():
 var root=mobile(add(self,Node3D.new()))
 var shadow=add(root,preload("res://art/supply/shade.glb").instantiate(),V(0,1.17,0))
 shadow.scale=V(.013,.015,.010)
 var shade=ShaderMaterial.new()
 shade.shader=preload("res://art/shadow.gdshader")
 for m in shadow.find_children("*","MeshInstance3D",true,false):
  m.material_override=shade
  m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  m.extra_cull_margin=2.
 root.visible=false
 animate_shadow(root,false)
 return root

func animate_shadow(root,on):
 var clips=root.find_children("*","AnimationPlayer",true,false)
 if clips.is_empty():return
 var clip=clips[0]
 if not on:clip.stop();return
 var id=clip.get_animation_list()[0]
 clip.get_animation(id).loop_mode=Animation.LOOP_LINEAR
 clip.speed_scale=1.37
 clip.play(id)

func glide(actor3,dest,speed,dt):
 var delta=dest-actor3.position
 delta.y=0.
 if delta.length()<.04:return true
 actor3.rotation.y=lerp_angle(actor3.rotation.y,atan2(delta.x,delta.z),1.-exp(-dt*12.))
 actor3.position=actor3.position.move_toward(actor3.position+delta,speed*dt)
 return false

func nearest_locker():
 return "hide0"

func hide_inside(id):
 stalk="inside"
 stalk_age=0.
 hide_id=id
 escape_angle=facing
 focus=""
 player.velocity=Vector3.ZERO
 if touch_mode:pad.cancel()
 if not is_instance_valid(blind):
  blind=add(ui,Control.new())
  blind.mouse_filter=Control.MOUSE_FILTER_IGNORE
  var size=get_viewport().get_visible_rect().size
  rect(blind,0,0,size.x*.46,size.y,Color("030507f9"))
  rect(blind,size.x*.54,0,size.x*.46,size.y,Color("030507f9"))
 closet_hinge.rotation.y=-.082
 blind.visible=true
 blind.move_to_front()
 notice.move_to_front()
 prompt.move_to_front()
 objective.move_to_front()
 if touch_mode:pad.move_to_front()
 audio("ward_hinge",-11,false,1.34)
 audio("breath",-16)
 guide.task=""

func exit_wardrobe():
 stalk=""
 blind.visible=false
 closet_hinge.rotation.y=-.43
 story.escaped=true
 audio("open",-15)
 facing=escape_angle
 pitch=0.
 focus=""
 prompt.text=""
 last_fright=9.
 save()

func descend(dt):
 if chase_path.is_empty():return false
 var next=chase_path[0]
 var delta=next-pursuer.position
 pursuer.rotation.y=lerp_angle(pursuer.rotation.y,atan2(delta.x,delta.z),1.-exp(-dt*12.))
 pursuer.position=pursuer.position.move_toward(next,3.86*dt)
 if pursuer.position.is_equal_approx(next):chase_path.pop_front()
 return true

func stalk_tick(dt):
 var p=player.position
 if stalk=="":
  if not story.has("sync") or story.has("escaped") or story.has("hunt"):return false
  if absf(p.y-4.)>.51 or p.z< -23.73 or p.z> -21.76 or absf(p.x-1.)>1.55:return false
  save()
  last_safe=readfile("auto")
  stalk="chase"
  stalk_age=0.
  track_time=0.
  doctor.visible=false
  clear_visions()
  pursuer.position=V(7.21,8.,-19.)
  chase_path=[V(8,8,-19),V(12,6,-19),V(12.99,6,-19),V(12.99,6,-15),V(12,6,-15),V(8,4,-15),V(6.7,4,-15)]
  chase_end=false
  flight.volume_db=linear_to_db(opt.music*.01)-4. if opt.music else -80.
  flight.play()
  pursuer.rotation.y=PI
  pursuer.visible=true
  animate_shadow(pursuer,true)
  audio("dread",-6)
  line_voice("wardrobe")
  info("الخزانة يسار باب الأرشيف. عليّ الاختباء.","The wardrobe left of Records. I have to hide.",4.)
  guide.task="escape"
  guide.age=0.
 stalk_age+=dt
 if stalk=="chase":
  track_time-=dt
  if track_time<=0 and chase_path.is_empty():
   track_time=.17
   var nav=guide.grid(4)
   var a=guide.nearest(nav,pursuer.position)
   var b=guide.nearest(nav,p)
   destination3=V(p.x,4,p.z)
   if a!=null and b!=null:
    var points=nav.get_id_path(a,b)
    if points.size()>2:
     var k=points[mini(3,points.size()-1)]
     destination3=V(k.x*.34,4,k.y*.34)
  var dist=pursuer.position.distance_to(p)
  if stalk_age>.53:
   if not descend(dt):glide(pursuer,destination3,3.83,dt)
  if dist<.94:
   flight.stop()
   stalk="caught"
   stalk_age=0.
   audio("shock",-11)
  else:find_target()
 elif stalk=="caught":
  veil.color=Color(0,0,0,smoothstep(.04,.64,stalk_age))
  if stalk_age>.84:
   start_run(last_safe)
   info("الخزانة يسار باب الأرشيف.","The wardrobe is left of the Records door.",3.)
 elif stalk in ["inside","gone"]:
  var at=targets[hide_id][0].position
  cam.position=at+V(-.037,1.42,.357)
  cam.rotation=V(-.14,PI,0.)
  if stalk=="inside":
   if not descend(dt):
    if not chase_end:
     chase_end=glide(pursuer,at+V(0,0,1.52),3.76,dt)
    elif glide(pursuer,V(5.3,4,-17.5),4.15,dt):
     animate_shadow(pursuer,false)
     pursuer.visible=false
     stalk="gone"
     flight.stop()
     line_voice("gone")
     info("أظن أنه رحل…","I think he’s gone…",2.5)
  if stalk=="gone":
   focus=hide_id
   prompt.text=t("اخرج","Step out") if touch_mode else t("E    اخرج","E    Step out")
 return true
