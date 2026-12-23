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
var opt={"lang":0,"res":2,"screen":0,"scale":100,"shadow":2,"aa":1,"fog":1,"grain":1,"bright":100,"fov":72,"sway":60,"sens":45,"invert":0,"fx":85,"voice":90,"amb":70,"sub":1,"limit":1,"vsync":1,"dust":1,"normal":1,"smart":0,"target":1,"draw":1,"floor":65,"mic":0,"threshold":39,"music":65,"haze":1,"shake":1,"meter":0}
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
var meter_dial
var palm_fill
var loose_torch
var flash_glow
var body_voice=JSON.parse_string(FileAccess.get_file_as_string("res://roles.json"))
var world_items=[]
var vis_age=0.0
var scene_origin=Vector3(999,999,999)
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

func box(p,pos,size,mat,collision=false):
 var b=add(p,MeshInstance3D.new(),pos)
 b.mesh=BoxMesh.new()
 b.mesh.size=size
 b.material_override=mat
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
 obj.rotation.y=angle
 obj.scale=Vector3.ONE*s
 if n=="painted_wooden_chair_01":
  for mesh in obj.find_children("*","MeshInstance3D",true,false):
   var finish=mesh.get_active_material(0).duplicate()
   finish.albedo_color=Color("908372")
   mesh.set_surface_override_material(0,finish)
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
 box(self,V(0,-.12,center),V(width,.24,depth),flooring,true)
 box(self,V(0,height+.1,center),V(width,.2,depth),material("grey_plaster",Color("75736f"),4))
 var wainscot=material("old_wood_floor",Color("696662"))
 for side in [-1,1]:
  var x=side*width*.5
  box(self,V(x,height*.5,center),V(.24,height,depth),wall,true)
  for y in [.11,1.15,height-.14]:
   box(self,V(x-side*.16,y,center),V(.12,.14,depth),wainscot)
  box(self,V(x-side*.12,.58,center),V(.08,1.14,depth),wainscot)
 for z in range(int(center-depth*.5)+1,int(center+depth*.5),4):
  box(self,V(0,height-.15,z),V(width,.3,.15),wainscot)
  if center==-30.5 and (abs(z+26.5)<1.9 or abs(z+32.5)<1.9):continue
  for x in [-width*.5+.2,width*.5-.2]:
   box(self,V(x,height/2,z),V(.24,height,.21),wainscot)

func doorway(z,width,height,home=false):
 var wall=material("white_plaster_rough_01" if home else "decrepit_wallpaper",Color("d3c7b3") if home else Color("8c948d"),3.2)
 var wood=material("brown_planks_03" if home else "old_wood_floor",Color("976948") if home else Color("6b4d40"),1.8)
 var brass=material("rusty_metal_02",Color("b89159"),.45)
 for side in [-1,1]:
  box(self,V(side*(width+1.6)/4,height*.5,z),V((width-1.6)*.5,height,.26),wall,true)
  box(self,V(side*.8,1.32,z),V(.17,2.64,.42),wood)
  box(self,V(side*.9,1.35,z+.13),V(.06,2.7,.1),brass)
 box(self,V(0,(height+2.55)/2,z),V(1.6,height-2.55,.26),wall,true)
 box(self,V(0,2.62,z),V(1.86,.19,.4),wood)
 var pivot=add(self,Node3D.new(),V(-.72,0,z))
 box(pivot,V(.72,1.26,0),V(1.44,2.52,.092),wood)
 for dir in [-1,1]:
  for y in [.61,1.83]:
   for x in [.386,1.055]:
    box(pivot,V(x,y,dir*.055),V(.55,1.03,.024),brass)
    box(pivot,V(x,y,dir*.077),V(.49,.97,.04),wood)
  box(pivot,V(1.305,1.09,dir*.11),V(.085,.29,.06),brass)
  lever(pivot,1.305,dir,brass)
 if home:
  home_door=pivot
  pivot.rotation.y=1.68
 else:
  portals.append(pivot)
  blocks.append(solid(self,V(1.6,2.6,.33),V(0,1.3,z)))
  model("industrial_wall_lamp",V(0,2.98,z+.18))
  box(self,V(0,2.92,z+.27),V(.15,.16,.07),material("",WARM,1,2))
  light(V(0,2.84,z+.56),WARM,2.45,5.6,true)

func actor(who,pos,angle,scale_factor=1.0):
 var obj=model(who,pos,angle,scale_factor)
 if who!="doctor":
  var head=obj.find_children("*","MeshInstance3D",true,false)[0]
  var face=ShaderMaterial.new()
  face.shader=load("res://art/skin.gdshader")
  face.set_shader_parameter("portrait",load("res://art/cast.png"))
  face.set_shader_parameter("skin",load("res://art/"+("mother" if who=="mother" else "samir")+"skin.jpg"))
  face.set_shader_parameter("center",409. if who=="mother" else 1171.)
  head.set_surface_override_material(0,face)
  var ocular=ShaderMaterial.new()
  ocular.shader=load("res://art/eyes.gdshader")
  head.set_surface_override_material(6,ocular)
 var cloth=obj.find_children("*","MeshInstance3D",true,false)[0]
 var textile=ShaderMaterial.new()
 textile.shader=preload("res://art/workwear.gdshader")
 var fabric="res://art/"+("mother" if who=="mother" else "samir")+"suit"
 textile.set_shader_parameter("seams",load(fabric+"normal.jpg"))
 textile.set_shader_parameter("folds",load(fabric+"ao.jpg"))
 textile.set_shader_parameter("fabric",preload("res://art/denim_fabric_Diffuse.jpg"))
 textile.set_shader_parameter("weave",preload("res://art/denim_fabric_nor_gl.jpg"))
 if who=="doctor":textile.set_shader_parameter("tailoring",0.)
 cloth.set_surface_override_material(1,textile)
 pose(obj,"Rest",0)
 return obj

func pose(obj,clip,sec):
 var a=obj.find_child("AnimationPlayer",true,false)
 if a.assigned_animation!=clip:a.play(clip)
 a.seek(clampf(sec,0,a.get_animation(clip).length),true)
 a.pause()

func home():
 architecture(7,HOME,12,3.3,material("white_plaster_rough_01",Color("9d9076"),3.25),material("herringbone_parquet",Color("a5856a"),2.8))
 doorway(HOME,7,3.3,true)
 for i in [-1,1]:
  box(self,V(0,1.65,HOME+6*i),V(7,3.3,.25),material("white_plaster_rough_01",Color("908269")))
 model("wooden_bookshelf_worn",V(-3,0,HOME+1.5),PI/2)
 model("modern_arm_chair_01",V(-2.2,0,HOME+4),2.3)
 model("vintage_cabinet_01",V(2.98,.342,HOME+2.2),-PI/2)
 model("old_bed_frame",V(-1.4,0,HOME-3.8),0,1.27)
 model("side_table_01",V(-.35,0,HOME-4.45))
 model("alarm_clock_01",V(-.34,.555,HOME-4.46),-2.27,1.5)
 clocklight=light(V(-.04,.94,HOME-3.98),WARM,.115,1.07)
 model("drawer_cabinet",V(2.91,0,HOME-2.5),-PI/2)
 model("Rockingchair_01",V(1.94,-.1,HOME-4.18),-.84)
 box(self,V(-1.4,.62,HOME-3.8),V(1.1,.24,2.41),material("denim_fabric",Color("f3ebe2")))
 var linen=material("denim_fabric",Color("839290"),1.2)
 drape(linen)
 box(self,V(-1.4,.805,HOME-4.7),V(.86,.14,.4),material("grey_plaster",Color.WHITE))
 var glass=material("",COLD,1,1.1)
 for i in 3:
  box(self,V(-3.36,1.98,HOME-3.45+i*.58),V(.05,1.61,.54),glass)
 for i in 2:
  box(self,V(-3.27,1.68,HOME-4.0+i*2.15),V(.18,2.66,.59),linen)
 light(V(.68,2.73,HOME-.61),Color("8abdd3"),1.39,4.87,true)
 light(V(1.4,2.82,HOME+4.4),Color("ffac60"),.52,5.35,true)
 light(V(-2.82,2.23,HOME-3),COLD,.39,5.2,true)
 dawn=light(V(-1,2.4,HOME-3.5),Color("ffdfa3"),0,8)
 son=actor("samir",V(0,0,HOME+2.07),1.85,1.06)
 mom=actor("mother",V(1.47,0,HOME+1.57),-1.16,.975)
 sleeper=actor("sleep",V(-1.4,.884,HOME-3.037),0)
 sleeper.rotation.x=-PI/2
 sleeper.visible=false
 furnish()
 dial()

func drape(mat):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var cols=61
 for i in 86:
  for k in cols:
   var x=(k-30)*.022
   var z=i*.024
   var y=.756+.301*exp(-pow(abs(x)/.338,3.1))*(1.-.22*smoothstep(.45,1.66,z))-.38*smoothstep(.52,.67,abs(x))
   y+=.061*exp(-pow((z-1.295)/.185,2.))*exp(-pow(x/.29,2.))
   y+=.013*sin(30*x+z*4)+.007*cos(44*x-7*z)+.011*sin(z*17+x*6)
   if i<4:y+=.022*sin(i*.88)
   var drop=smoothstep(1.44,1.80,z)
   y=lerpf(y,.757-.33*smoothstep(.52,.67,abs(x)),drop)
   z-=.355*smoothstep(1.22,2.1,z)
   st.set_uv(Vector2(x,z))
   st.add_vertex(V(x,y,z+.016*cos(x*9)))
   if k and i:
    var j=i*cols+k
    for v in [j-cols-1,j-cols,j,j-cols-1,j,j-1]:st.add_index(v)
 st.generate_normals()
 var blanket=add(self,MeshInstance3D.new(),V(-1.4,0,HOME-4.316))
 linen_mesh=blanket
 blanket.mesh=st.commit()
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 blanket.material_override=mat

func waiting_room():
 extras()
 var steel=material("rusty_metal_02",Color("756d63"),1)
 var wall=material("decrepit_wallpaper",Color("a8a398"),3.4)
 architecture(19,2.5,23,6,wall,material("concrete_floor_damaged_01",Color("98948a"),4))
 box(self,V(0,3,14),V(19,6,.25),wall,true)
 doorway(-9,19,6)
 stage_lamp=light(V(0,3.25,-10),Color("ffddad"),5,5)
 stranger=actor("samir",V(0,0,-7.35),PI,1.07)
 stranger.visible=false
 # The three chairs and a missing fourth.
 for i in 3:
  var pos=[V(-3,0,-2),V(3,0,-2),V(0,0,1)][i]
  var seat=add(self,Node3D.new(),pos)
  seats.append(seat)
  model("painted_wooden_chair_01",Vector3.ZERO,0,1.25,seat)
  solid(self,V(.68,1.17,.68),pos+Vector3.UP*.585)
  var bulb=light(pos+Vector3.UP*1.73,WARM,0,3.6)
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
   solid(self,V(.56,1,.6),pos+Vector3.UP*.5)
   if rng.randf()<.52:
    var floating=model("dining_chair_02",pos+Vector3.UP*rng.randf_range(3.55,5.07),-a)
    curtains.append([floating,floating.position.y])
    floating.rotation.z=rng.randf_range(-2.7,2.7)
   if r==0 or r==7:
    for floor_id in range(1,4):
     model("dining_chair_02",pos+Vector3.UP*floor_id*.98,a+floor_id*.12)
 for q in 13:
  model("dining_chair_02",V(rng.randf_range(-3.7,3.7),5.78,rng.randf_range(-6,11)),q*1.75).rotation.x=PI
 for z in [-5,3,10]:
  for x in [-4,4]:
   model("hanging_industrial_lamp",V(x,5.97,z))
   var l=light(V(x,4.37,z),COLD,0,8.5,x==-4)
   bulbs.append(l)

 for x in [-8.78,8.78]:
  for h in [4.1,4.35,4.67]:
   box(self,V(x,h,2.43),V(.15,.14,22.9),steel)

var touch_mode=OS.get_name()=="Android" or "--touch-test" in OS.get_cmdline_user_args()
var pad

func _ready():
 rng.seed=317
 if touch_mode:
  opt.merge({"scale":75,"smart":1,"floor":55,"target":0,"limit":0,"shadow":1,"aa":0,"dust":0,"grain":0,"draw":0,"sens":50},true)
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
    child.layers=layer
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
  d.mesh=BoxMesh.new()
  d.mesh.size=V(.009,.009,.009)
  d.material_override=material("",Color("bdad86"),1,.14)
  d.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  dust.append(d)
 build_ui()
 build_hospital()
 if touch_mode:
  pad=add(ui,preload("res://touch.gd").new())
  pad.attach(self)
  saved_mark.position=Vector2(45,146)
  performance.position=Vector2(270,43)
  dot.add_theme_font_size_override("font_size",24)
  objective.add_theme_font_size_override("font_size",21)
  prompt.add_theme_font_size_override("font_size",23)
 rainfall=audio("rain",-19,true)

 air=audio("breath",-20,true)

 voice=add(self,AudioStreamPlayer.new())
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
  voice.stream=load("res://speech/"+t("ar","en")+str(sub_id)+".ogg")
  voice.play()
  sub_len=voice.stream.get_length()+.085
 var by=""
 if sub_id>=0 and sub_id<body_voice.size():
  if body_voice[sub_id]=="consultant":by=t("الطبيب    /    ","Doctor    /    ")
  if body_voice[sub_id]=="nurse":by=t("الممرّضة    /    ","Nurse    /    ")
 subtitles.text=by+lines[sub_id][opt.lang] if sub_len>0 and opt.sub else ""

func silence():
 voice.stop()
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
 float l=dot(c,vec3(.2126,.7152,.0722));
 vec3 shadows=mix(vec3(.74,1.015,1.08),vec3(.85,.96,1.09),interior);
 vec3 highs=mix(vec3(1.05,1.01,.92),vec3(1.05,1.01,.93),interior);
 c*=mix(shadows,highs,smoothstep(.01,.5,l));
 c=(c*.92+vec3(l)*.08)*(1.-edge*.72)+vec3(.005,.009,.011);
 if(vision>0.001) {
  vec2 shift=vec2(d.x*.019,0.)*vision;
  c=mix(c,texture(scene,SCREEN_UV+shift).rgb*.72,vision*.29);
  c.b=mix(c.b,texture(scene,SCREEN_UV-shift).b,vision*.66);
  c=mix(c,vec3(l)*vec3(.81,1.,.96),vision*.49);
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
 subtitles.add_theme_constant_override("outline_size",6)
 prompt.add_theme_constant_override("outline_size",5)
 add(ui,menu)
 get_viewport().size_changed.connect(layout)
 layout()

func layout():
 var dims=get_viewport().get_visible_rect().size
 var offset=(dims-Vector2(1280,720))*.5
 if is_instance_valid(version_stamp):version_stamp.position=Vector2(26.,dims.y-46.)-offset
 for n in [menu,hud,prompt,dot,objective,notice,subtitles]:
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
 version_stamp=textlabel(menu,"v"+str(ProjectSettings.get_setting("application/config/version")),0,0,180,31,16,Color("c3cecb"),0)
 version_stamp.text_direction=Control.TEXT_DIRECTION_LTR
 layout()

var version_stamp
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
  [t("القصة وتصميم الألغاز","STORY  •  PUZZLE DESIGN"),"Ram Suleiman   /   Codex"],
  [t("البرمجة وتصميم المراحل","GAMEPLAY  •  LEVEL DESIGN"),"Codex"],
  [t("هندسة نسختي الكمبيوتر والجوال","WINDOWS  •  ANDROID"),"Godot Engine   /   Codex"],
  [t("الشخصيات والأزياء","CAST AND COSTUMES"),"MakeHuman Community"],
  [t("التقاط الحركة","MOTION CAPTURE"),"Carnegie Mellon Graphics Lab"],
  [t("المستشفى والمدينة","HOSPITAL  •  CITY"),"Poly Haven   /   Scopia   /   Space Mushrooms"],
  [t("الموسيقى والأجواء","MUSIC AND AMBIENCE"),"Lisboa   /   Vinrax   /   Alexander Holm"],
  [t("المؤثرات الصوتية","SOUND EFFECTS"),"qubodup   /   Till Behrend   /   Kenney"],
  [t("الأداء الصوتي المركّب","SYNTHESIZED VOICES"),"FastPitch   /   HiFi-GAN   /   Kokoro   /   Piper"],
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

func rights():
 state="rights"
 panel(t("المصادر والتراخيص","Assets and licences"),.92)

 var scroll=add(menu,ScrollContainer.new())
 place(scroll,180,158,920,392)
 var copy=textlabel(scroll,"",0,0,877,390,16,Color("dcd6c8"),0)
 copy.custom_minimum_size.x=877
 copy.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 for file in ["ATTRIBUTION","ARABIC-VOICE","GODOT","GODOT-COPYRIGHT","CMU","OFL","AMIRI","CINZEL"]:
  copy.text+=FileAccess.get_file_as_string("res://licenses/"+file+".txt")+"\n"
 btn(t("عودة","Back"),480,591,320,51,credits)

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
 if prev=="play":btn(t("حفظ","Save"),445,248,390,50,func():save();resume())
 btn(t("تحميل","Load"),445,312,390,50,func():slots(false))
 btn(t("الإعدادات","Settings"),445,376,390,50,func():settings(0))
 btn(t("القائمة الرئيسية","Main menu"),445,440,390,50,main_menu)
 textlabel(menu,t("يسار للحركة     •     يمين للنظر     •     المس غرضًا لحمله     •     ثبّت زر التفاعل لنزع المسمار","Left to move     •     Right to look     •     Tap an item to equip     •     Hold Use to pry") if touch_mode else t("حركة  WASD     •     ركض  Shift     •     تفاعل  E     •     مصباح  F     •     تلميح  H","WASD   Move     •     Shift   Run     •     E   Interact     •     F   Light     •     H   Hint"),40,579,1200,56,19,GOLD)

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
 "smart":t("يخفّض دقّة المشهد عند هبوط الإطارات ثم يعيدها تدريجياً. اتركه مغلقاً لدقّة ثابتة.","Lowers scene resolution during slowdowns, then restores it. Off preserves a fixed scale."),
 "target":t("معدّل الإطارات الذي تحاول الدقّة الديناميكية الحفاظ عليه.","The frame rate adaptive resolution tries to maintain."),
 "floor":t("أقل نسبة يُسمح للدقّة الديناميكية بالوصول إليها.","Lowest permitted percentage for adaptive resolution."),
 "draw":t("مدى رسم التفاصيل والأغراض البعيدة بالأمتار.","Distance at which distant objects and details are drawn, in metres."),
 "haze":t("يغيّر كثافة الضباب عند تشغيله من تبويب الرسوم.","Controls mist density when fog is enabled under Graphics."),
 "meter":t("يعرض عدد الإطارات ودقّة المشهد ومدى الرؤية أثناء اللعب.","Displays frame rate, render scale and view distance during play."),
 "mic":t("إذن اختياري. يقيس مستوى الصوت محلياً فقط ولا يسجّل أو يرسل شيئاً.","Opt in to measure local loudness. No recording or transmission."),
 "threshold":t("رقم أكبر يعني أن الطبيب ينتبه لصوت أخف. الخط الذهبي هو العتبة.","A higher number detects quieter sounds. The gold marker is your threshold."),
 "sway":t("خفّضه إذا سبّبت حركة الرأس عند المشي دواراً.","Reduce this to limit head motion when walking."),
 "invert":t("يعكس اتجاه النظر لأعلى وأسفل عند تحريك الفأرة.","Reverses the vertical mouse direction."),
 "fov":t("الزاوية التي تراها الكاميرا بالدرجات. القيمة الأكبر توسّع الرؤية.","Camera viewing angle in degrees. Higher values widen the view."),
 "shake":t("يخفّف نبضات الشاشة الحمراء أثناء الهلوسة والمطاردة عند إيقافه.","Disable to reduce red screen pulses during hallucinations and pursuit."),
 "lang":t("يتغيّر النص والحوار الصوتي معاً عند تبديل اللغة.","Switches spoken dialogue and text together.")}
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
 [["lang",t("اللغة والصوت","Language & voice"),["العربية","English"]],["sens",t("حساسية الفأرة","Mouse sensitivity"),5,100,5],["fov",t("مجال الرؤية","Field of view"),55,95,5],["sway",t("اهتزاز الكاميرا","Camera motion"),0,100,10],["invert",t("عكس المحور الرأسي","Invert Y")],["shake",t("نبضات الهلوسة","Pulse effects")]],
 [["smart",t("دقّة ديناميكية","Adaptive resolution")],["target",t("الإطارات المستهدفة","Target FPS"),["30","45","60","90"]],["floor",t("أدنى دقة ديناميكية","Minimum scale"),50,90,5],["draw",t("مدى الرؤية","View distance"),["24 m","40 m","65 m"]],["meter",t("عداد الأداء","Performance HUD")],["haze",t("كثافة الضباب","Mist density"),[t("خفيف","Thin"),t("متوسط","Medium"),t("كثيف","Dense")]]],
 [["mic",t("السماح بسماع الميكروفون","Allow microphone")],["threshold",t("الحساسية بالديسيبل تحت الصفر","Sensitivity below 0 dB"),20,60,1]]
 ][tab]
 if touch_mode and tab==0:rows=rows.slice(2,5)
 if touch_mode and tab==3:rows[1][1]=t("حساسية اللمس","Touch sensitivity")
 for i in rows.size():
  var row=rows[i]
  var y=189+i*57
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
 if state!="play" or closeup or kick_age>=0 or pry_id!="" or loader.active:return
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
 if stage==0 and not owns_light():player.position.z=maxf(-5.3,player.position.z)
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

func cylinder(p,pos,r,length,mat,rot=Vector3.ZERO,segments=24):
 var node=add(p,MeshInstance3D.new(),pos)
 node.mesh=CylinderMesh.new()
 node.mesh.top_radius=r
 node.mesh.bottom_radius=r
 node.mesh.height=length
 node.mesh.radial_segments=segments
 node.material_override=mat
 node.rotation=rot
 return node

func tube(p,a,b,r,mat):
 var n=cylinder(p,(a+b)*.5,r,a.distance_to(b),mat,Vector3.ZERO,12)
 n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
 return n

func ring(p,pos,r,thick,mat):
 var node=add(p,MeshInstance3D.new(),pos)
 node.mesh=TorusMesh.new()
 node.mesh.inner_radius=r-thick
 node.mesh.outer_radius=r+thick
 node.mesh.rings=32
 node.mesh.ring_segments=10
 node.material_override=mat
 node.rotation.x=PI/2
 return node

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
 var m=add(parent,MeshInstance3D.new(),pos+Vector3.UP*.011)
 m.mesh=PlaneMesh.new()
 m.mesh.size=Vector2(w,d)
 m.material_override=shade_mat
 m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return m

func photo_frame(pos,rot,s=1.0,with_photo=true):
 var n=add(self,Node3D.new(),pos)
 n.rotation=rot
 n.scale=Vector3.ONE*s
 var edge=material("brown_planks_03",Color("674023"),.46)
 var brass=material("rusty_metal_02",Color("e4b46f"),.26)
 box(n,Vector3.ZERO,V(.43,.31,.024),edge)
 box(n,V(0,0,.013),V(.402,.278,.006),brass)
 box(n,V(0,0,.018),V(.394,.271,.006),material("grey_plaster",Color("e8dac0"),.4))
 if with_photo:
  var card=add(n,MeshInstance3D.new(),V(0,0,.022))
  card.mesh=QuadMesh.new()
  card.mesh.size=Vector2(.366,.244)
  var mat=StandardMaterial3D.new()
  mat.albedo_texture=preload("res://art/memory.png")
  mat.emission_enabled=true
  mat.emission_texture=mat.albedo_texture
  mat.emission=Color("fce2bc")
  mat.emission_energy_multiplier=.18
  mat.roughness=.38
  mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
  card.material_override=mat
 else:box(n,V(0,0,.022),V(.366,.244,.004),material("brown_leather",Color("4f3f32")))
 return n

func casing(p,x,y,z,w,h,mat):
 for i in [-1,1]:
  box(p,V(x+i*w*.5,y,z),V(.026,h+.025,.029),mat)
  box(p,V(x,y+i*h*.5,z),V(w,.026,.029),mat)

func lantern(p,pos):
 var metal=material("rusty_metal_02",Color("a17954"),.43)
 var linen=material("grey_plaster",Color("efae69"),.78,.42)
 cylinder(p,pos+V(0,.026,0),.13,.052,metal)
 cylinder(p,pos+V(0,.23,0),.022,.45,metal)
 cylinder(p,pos+V(0,.105,0),.075,.13,material("brown_leather",Color("95664a")))
 var cone=cylinder(p,pos+V(0,.49,0),.195,.272,linen,Vector3.ZERO,48)
 cone.mesh.top_radius=.132
 cone.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for y in [.355,.625]:
  var r=ring(p,pos+Vector3.UP*y,.195 if y<.5 else .132,.005,metal)
  r.rotation.x=0
 var l=light(pos+Vector3.UP*.43,Color("ffb365"),1.08,4.55,true,p)
 return l

func furnish():
 var walnut=material("brown_planks_03",Color("775745"),1.5)
 var trim=material("wood_floor",Color("aa8769"),1.1)
 var metal=material("rusty_metal_02",Color("d4b377"),.6)
 for i in [-1,1]:
  for y in [.092,.97,1.02,3.12]:
   box(self,V(i*2.15,y,HOME+.164),V(2.46,.064,.089),trim)
  box(self,V(i*2.15,.502,HOME+.134),V(2.47,.94,.045),walnut)
  for x in [1.32,2.14,2.96]:casing(self,i*x,.52,HOME+.17,.715,.703,trim)
  for y in [.09,1.0,3.14]:
   box(self,V(i*3.23,y,HOME+2.99),V(.12,.078,5.92),trim)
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
 box(self,V(-.25,.007,HOME+3.57),V(3.43,.012,2.36),material("dirty_carpet",Color("986552"),1.72))
 for i in [-1,1]:
  box(self,V(-.25+1.65*i,.016,HOME+3.57),V(.029,.006,2.28),metal)
 box(self,V(-1.3,.012,HOME-1.25),V(2.35,.018,1.45),material("dirty_carpet",Color("7a6852"),2.35))
 model("vintage_video_camera",V(-.46,.55,HOME-4.29),.9,.87)
 model("vintage_wooden_drawer_01",V(1.25,0,HOME-5.31),0,1)
 model("vintage_electric_kettle",V(1.8,1.1,HOME-5.36))
 model("book_encyclopedia_set_01",V(.68,1.1,HOME-5.25),0)
 for i in 12:
  box(self,V(-3.25,1.26+i*.131,HOME-2.85),V(.1,.037,1.89),walnut).rotation.z=.34
 var shaft=add(self,SpotLight3D.new(),V(-3.17,2.69,HOME-2.98))
 shaft.light_color=Color("acc8e0")
 shaft.light_energy=.73
 shaft.spot_range=6
 shaft.spot_angle=41
 shaft.look_at(V(-1.2,.72,HOME-4.34))
 lights.append(shaft)
 for i in 14:
  var y=1.27+.127*i
  for x in [-2.08,2.08]:
   if i%2==0 and x<0:continue
   box(self,V(x,y,HOME-5.831),V(1.52,.012,.007),walnut)
 contact(V(-1.43,0,HOME-3.85),2.7,4.1)
 contact(V(-1.77,0,HOME+.71),3,1.6)
 contact(V(1.47,0,HOME+1.57),1.34,.83)
 contact(V(0,0,HOME+2.07),1.26,.84)
 # Front plate, cylinder, keyway and trim around the latch.
 for d in [1,-1]:
  cylinder(home_door,V(1.301,1.123,d*.147),.048,.09,metal,V(PI/2,0,0))
  ring(home_door,V(1.302,1.02,d*.151),.021,.003,metal)
  box(home_door,V(1.303,1.013,d*.151),V(.009,.028,.008),walnut)
  for x in [.388,1.051]:
   for y in [.61,1.83]:casing(home_door,x,y,d*.092,.48,.96,trim)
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
  var clip=mouth.get(t("ar","en")+str(sub_id),[])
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
 var rig=face_refs[son][1]
 var shoulder=rig.find_bone("l-shoulder")
 var elbow=rig.find_bone("l-elbow")
 var wrist=rig.find_bone("l-hand")
 if min(shoulder,elbow,wrist)<0:return
 var target=rig.to_local(home_door.to_global(V(1.205,1.139,-.223)))
 var root=rig.get_bone_global_pose(shoulder).origin
 var hand_now=rig.get_bone_global_pose(wrist).origin
 var elbow_now=rig.get_bone_global_pose(elbow).origin
 var u=root.distance_to(elbow_now)
 var v=hand_now.distance_to(elbow_now)
 var blend=smoothstep(2.3,3.04,clock_t)*(1-smoothstep(4.31,4.83,clock_t))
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
 cam.fov=opt.fov
 lag=lag.lerp(Vector2.ZERO,min(1,dt*9))
 spot.rotation=V(lag.y*.0011,lag.x*.0011,0)
 veil.color=Color(0,0,0,move_toward(veil.color.a,0,dt*.56))
 mission_tick(dt)

func _process(dt):
 if not is_instance_valid(voice):return
 time+=dt
 systems(dt)
 var active=state in ["play","door","intro","ending"]
 post.material.set_shader_parameter("defocus",.88 if state in ["menu","hint","credits","rights","settings","slots"] else 0.)
 var title=state in ["menu","credits","rights"] or (state in ["slots","settings"] and settings_origin=="menu")
 voice.stream_paused=not active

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
 if title:
  shot(V(-1.17+.08*sin(time*.27),1.37,3.78),V(1.28,1.34,-3.72),51)
  pose(stranger,"Rest",0)
 var in_house=cam.position.z>25
 post.material.set_shader_parameter("interior",1.0 if in_house else 0.0)
 post.material.set_shader_parameter("lens",1.0 if opt.shadow>=2 else 0.0)
 rainfall.volume_db=linear_to_db(opt.amb*.01)+(-17 if in_house else -80)

 var fps=state in ["play","door","hint"]
 city_tick(dt,not title and not in_house and cam.position.z< -8.97)
 var active_mask=1 if in_house else 0
 if not in_house:active_mask=2 if title else (130|512|(256 if city_on else 0))
 cam.cull_mask=active_mask | (1024 if state=="play" else 0)
 spot.light_cull_mask=active_mask
 fill.light_cull_mask=active_mask
 for d in dust:
  d.visible=bool(opt.dust) and (d.position-cam.position).length()<20 and not in_house
  d.emitting=d.visible
 visibility_update(dt)
 var dark=(1.-reveal)*.37 if not in_house else 0.
 if not owns_light() and not title and not in_house:dark=.41
 env.ambient_light_energy=.185 if in_house else lerpf(.213,.046,dark)
 env.fog_enabled=opt.fog==1 or dark>.1
 env.fog_density=.006 if in_house else ([.006,.012,.020][opt.haze] if not title else .023)+dark*.083
 env.fog_sky_affect=.55
 env.fog_light_energy=.22 if in_house else .32-dark*.284
 stage_lamp.light_energy=5 if state=="door" or title else 1.5
 for i in bulbs.size():
  var b=bulbs[i]
  var on=i==0
  b.light_energy=reveal*(1.12 if i<3 else 2.35)
  if i<3:b.light_color=COLD if on else WARM
  if i==4 and fmod(time,9.2)>8.62:b.light_energy*=.25+.75*abs(sin(time*35))
 uv_beam.visible=fps and held_id()=="uv"
 spot.visible=fps and flashlight and owns_light() and not uv_beam.visible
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
 subtitles.visible=active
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
 opt.scale=100 if high else 75
 opt.draw=1 if high else 0
 opt.smart=0 if high else 1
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
 var metal=material("rusty_metal_02",Color("b1a184"),.12)
 var ceramic=material("grey_plaster",Color("eae2ca"),.145,.096)
 var ink=material("",Color("1c2123"))
 cylinder(mount,V(0,0,.082),.098,.009,ceramic,V(PI/2,0,0),58)
 ring(mount,V(0,0,.089),.098,.0035,metal)
 for i in 12:
  var q=TAU*i/12
  var marker=box(mount,V(sin(q)*.084,cos(q)*.084,.088),V(.002,.012,.002),ink)
  marker.rotation.z=-q
 for i in 3:
  var node=add(mount,Node3D.new(),V(0,0,.09+i*.0012))
  var len_hand=[.051,.075,.079][i]
  var w=[.0041,.0027,.001][i]
  box(node,V(0,len_hand*.438,0),V(w,len_hand,.0008),ink if i<2 else material("",RED))
  node.rotation.z=[-1.719,-1.78,-5.7][i]
  if i==2:second_hand=node
 cylinder(mount,V(0,0,.094),.005,.004,metal,V(PI/2,0,0),12)

func waiting_detail():
 var m=material("rusty_metal_02",Color("50453c"),.75)
 for dir in [-1,1]:
  for i in 4:
   var x=(2.76+i*1.58)*dir
   model("hanging_picture_frame_01",V(x,2.67,-8.818),0,1.28)
   box(self,V(x,2.67,-8.773),V(.657,1.0,.019),material("brown_leather",Color("43413d"),.87))
   var plate=str(17+i+int(dir<0)*4)
   sign3(V(x,2.72,-8.75),plate,plate,0,.0054,Color("9d998e"))
  for x in [4.1,7.88]:
   tube(self,V(dir*x,0,-8.41),V(dir*x,5.78,-8.41),.069,m)
   for y in [1.32,3.8]:cylinder(self,V(dir*x,y,-8.41),.108,.164,m)
  if dir==-1:model("security_camera_01",V(dir*1.63,3.25,-8.64),-dir*.8)
  for z in [-6,-1,5,11]:
   model("industrial_wall_lamp",V(dir*9.29,1.98,z),-dir*PI/2)
   lower_lights.append(light(V(dir*8.59,2.09,z),Color("ffb57d"),.74,4.96))
 for i in 3:
  var pos=seats[i].position
  contact(Vector3.ZERO,1.48,1.5,seats[i])
  for dir in [-1,1]:
   box(seats[i],V(dir*.245,.46,-.21),V(.034,.12,.038),m)
 for i in 6:
  var p=V((1 if i%2 else -1)*(2.1+.14*i),0,4.2+1.31*i)
  var seat=model("dining_chair_02",p,PI-.39+i*.18)
  solid(self,V(.47,.95,.56),p+Vector3.UP*.5)
  gallery.append(seat)
 for i in 4:
  model("cardboard_box_01",V(7.99,.017,-7.55+i*.57),i*.25)
 for i in 3:
  var p=V(2.42,3.16+i*.68,-8.62)
  tube(self,p,p+V(5.5,0,0),.041,m)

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
 var span=11.94 if opt.lang==0 else 8.91
 var u=s-span
 var beat0=2.71 if opt.lang==0 else 2.42
 var beat1=5.56 if opt.lang==0 else 4.52
 var beat2=7.51 if opt.lang==0 else 5.56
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
 son.scale=Vector3.ONE*1.06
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
 box(parent,at,V(length,.027,.037),brushed)
 for j in [-1,1]:box(parent,at+V(length*.46*j,0,-.041),V(.032,.032,.088),steel3)

func radiograph(obj,at):
 box(obj,at,V(1.22,1.088,.123),steel3)
 for side in [-1,1]:
  var center=at+V(.287*side,0,.079)
  box(obj,center,V(.534,.927,.035),material("",Color("497589"),1,1.56))
  box(obj,center+V(0,0,.021),V(.478,.862,.015),material("",Color("172e45"),1,.55))
  box(obj,center+V(0,.023,.032),V(.027,.718,.006),cyan3)
  for j in 10:
   var arc=ring(obj,center+V(0,.256-j*.052,.033),.179-.002*abs(j-5),.008,material("",Color("7eabb9"),1,.87))
   arc.scale.y=.39

# The source libraries use both metres and centimetres and have different pivots.
# Fit the collision footprint to the imported bounds in floor coordinates.
func furnishing(id,p,yaw,h,parent=self,collide=true):
 var path="res://art/supply/"+id+".glb"
 if not ResourceLoader.exists(path):path="res://art/"+id+"/"+id+".gltf"
 if not packed_models.has(path):packed_models[path]=load(path)
 var pivot=add(parent,Node3D.new(),p)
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
  box(self,V(x,1.74,-32.93),V(1.63,3.54,.18),steel3,true)
  box(self,V(s*1.319,1.5,-32.87),V(.11,3.01,.196),brushed)
  var panel3=mobile(add(self,Node3D.new(),V(s*.631,1.41,-32.9)))
  city_exit.append(panel3)
  for side in [-1,1]:
   box(panel3,V(side*.602,0,0),V(.05,2.77,.079),brushed)
   box(panel3,V(0,side*1.329,0),V(1.23,.115,.09),steel3)
  box(panel3,V(0,-.327,.105),V(1.18,.107,.116),brass3)
  box(panel3,V(0,-1.167,.04),V(1.204,.246,.086),brushed)
  var glass=add(panel3,MeshInstance3D.new())
  glass.mesh=QuadMesh.new()
  glass.mesh.size=Vector2(1.204,2.68)
  glass.material_override=pane
  glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 box(self,V(0,3.23,-32.91),V(2.84,.858,.211),steel3,true)
 plaque(V(0,3.046,-32.773),0,"رصيف الإسعاف","Ambulance bay",1.77)
 solid(self,V(2.8,2.92,.133),V(0,1.468,-32.91))
 register("release",self,V(0,1.121,-32.745),"ادفع شريط الخروج","Push exit bar",2.63)
 for j in 3:
  var p=V(2.35,0,-27.51-j*1.18)
  model("modern_arm_chair_01",p,-PI/2)
  solid(self,V(.89,.88,1.),p+Vector3.UP*.44)
 model("wheelchair_01",V(-1.75,0,-31.25),.67)
 solid(self,V(1.,.92,1.04),V(-1.75,.46,-31.25))
 model("vintage_suitcase",V(-1.37,.018,-30.36),.37)
 farewell=mobile(add(self,Node3D.new(),V(-1.91,0,-28.3)))
 var figure=actor("mother",Vector3.ZERO,0)
 figure.reparent(farewell)
 figure.position=Vector3.ZERO
 farewell.rotation.y=1.27
 farewell.visible=false
 glazing.append([V(0,1.45,-32.75),V(2.34,0,0)])
 for j in 2:
  tube(self,V(-2.87,.036,-30.+j*.18),V(-2.87,3.42,-30.+j*.18),.044,brass3)
 box(self,V(0,.01,-31.23),V(2.63,.02,1.06),dark3)

func night_site():
 exterior=add(self,Node3D.new())
 panorama=add(exterior,MeshInstance3D.new())
 panorama.mesh=SphereMesh.new()
 panorama.mesh.radius=93.
 panorama.mesh.height=186.
 panorama.mesh.radial_segments=40
 panorama.mesh.rings=18
 panorama.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 panorama.material_override=ShaderMaterial.new()
 panorama.material_override.shader=preload("res://art/skyline.gdshader")
 panorama.material_override.set_shader_parameter("city",preload("res://art/city.jpg"))
 # Riverfront loading bay. The street stops at the building foundation so it
 # cannot cross the stair shaft, service rooms or the bedroom set.
 var road=material("worn_asphalt",Color("748399"),5.4,.039)
 var walk=material("concrete_pavement_02",Color("738393"),2.8,.051)
 for s in [-1,1]:
  box(exterior,V(s*48,-.41,-6),V(59.6,.30,64),road)
  box(exterior,V(s*21.2,-.18,-6),V(6,.36,64),walk)
  box(exterior,V(s*34,-.18,-6),V(4,.36,64),walk)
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
 box(exterior,V(0,-.41,-55),V(156,.3,34),road)
 box(exterior,V(0,-.18,-40.86),V(48.4,.36,5.72),walk)
 box(exterior,V(0,-.18,-55),V(87,.36,4.),walk)
 box(exterior,V(0,-.045,-35.50),V(36.4,.09,5.00),walk)
 box(exterior,V(0,-.055,-29.03),V(36.4,.09,7.94),walk)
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
 if allowed:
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
  if cam.position.z< -31.4 and absf(cam.position.x)<3. and state=="ending":city_on=true
 if not city_on and not streaming:
  exterior.visible=false
  return
 exterior.visible=true
 panorama.position=cam.position
 city_time+=dt
 for i in vehicles.size():
  var p=fmod(city_time*(6.4+.42*i)+i*17.65,88.)-44.
  var car=vehicles[i]
  car.rotation.y=[PI/2,-PI/2,0.,PI][i]
  car.position=[V(p,-.261,-48),V(-p,-.261,-51.12),V(28.42,-.261,p*.78-11),V(-28.36,-.261,-p*.78-11)][i]

func conceal_orderly(obj):
 var mesh=obj.find_children("*","MeshInstance3D",true,false)[0]
 for i in mesh.mesh.get_surface_count():
  var clone=mesh.get_active_material(i).duplicate()
  if i==0:clone.vertex_color_use_as_albedo=false
  if i==1:clone.set_shader_parameter("dye",Color("788e87"))
  else:clone.albedo_color=Color("8c9487")
  mesh.set_surface_override_material(i,clone)
 var rig=obj.find_children("*","Skeleton3D",true,false)[0]
 var brow=add(rig,BoneAttachment3D.new())
 brow.bone_name="head"
 var cotton=material("denim_fabric",Color("cdc8b4"),.26)
 for k in 5:
  var strip=cylinder(brow,V(0,.163+.010*k,.051),.105,.018,cotton,V(0,0,(k-2)*.064),40)
  strip.scale.z=1.27
 var clip=box(brow,V(.078,.185,.146),V(.022,.017,.007),steel3)
 clip.rotation.y=.72
 var chest=add(rig,BoneAttachment3D.new())
 chest.bone_name="chest"
 for sign3d in [-1,1]:
  tube(chest,V(.076*sign3d,.37,.056),V(.024,.18,.148),.005,brass3)
 box(chest,V(.024,.142,.149),V(.062,.089,.009),ivory3)
 for row in 3:box(chest,V(.022,.14-row*.012,.155),V(.045,.004,.002),dark3)

func matte3(hex,metallic,rough):
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(hex)
 m.metallic=metallic
 m.roughness=rough
 return m

func make_grip():
 add(cam,hand)
 var aluminum=matte3("6c706f",.59,.34)
 var anodized=matte3("242c2f",.46,.39)
 var rubber=matte3("1e1918",.07,.6)
 var ivory=matte3("c5ae89",.1,.28)
 var skin=matte3("cfac97",.02,.58)
 skin.albedo_texture=load("res://art/samirskin.jpg")
 skin.cull_mode=BaseMaterial3D.CULL_DISABLED
 var finger=add(hand,MeshInstance3D.new())
 finger.mesh=load("res://art/palm.obj")
 finger.material_override=skin
 var sleeve=material("denim_fabric",Color("3c4651"),.125)
 var cuff=V(.082,-.016,0)
 var end=V(.238,-.111,.16)
 var shaft=tube(hand,cuff,end,.047,sleeve)
 shaft.mesh.top_radius=.069
 tube(hand,cuff,V(.13,-.028,.002),.044,rubber)
 for i in 8:
  tube(hand,cuff.lerp(end,.025*i),cuff.lerp(end,.025*i+.016),.046+i*.0004,anodized)
 var stitch=tube(hand,cuff+V(0,.046,0),end+V(.004,.064,0),.0025,aluminum)
 for k in 3:
  var h=add(hand,Node3D.new())
  handles.append(h)
  var body=matte3(["2c3131","383349","493f2a"][k],.37,.32)
  cylinder(h,V(0,0,-.021),.02,.188,body,V(PI/2,0,0),32)
  for z in [.067,.056,.046,-.063,-.069,-.096]:
   ring(h,V(0,0,z),.0208,.0018,aluminum if z==.067 else rubber)
  for j in 17:
   var theta=float(j)/17*TAU
   tube(h,V(cos(theta)*.02,sin(theta)*.02,-.06),V(cos(theta)*.02,sin(theta)*.02,.04),.00084,rubber)
  cylinder(h,V(0,0,.076),.022,.013,anodized,V(PI/2,0,0))
  cylinder(h,V(0,0,.084),.013,.005,rubber,V(PI/2,0,0))
  if k<2:
   var flare=cylinder(h,V(0,0,-.129),.021,.061,body,V(PI/2,0,0),36)
   flare.mesh.bottom_radius=.039
   for j in 7:
    ring(h,V(0,0,-.104-.0082*j),.025+.00233*j,.0026,anodized)
   cylinder(h,V(0,0,-.181),.039,.044,anodized,V(PI/2,0,0),36)
   for z in [-.159,-.166,-.184,-.198,-.206]:ring(h,V(0,0,z),.039,.0022,aluminum if z==-.206 else rubber)
   cylinder(h,V(0,.021,-.082),.009,.008,rubber)
   box(h,V(0,.024,-.083),V(.005,.003,.008),material("",Color("7ccd99") if k==0 else Color("ad94ff"),1,1.3))
   if k==1:
    ring(h,V(0,0,-.193),.0394,.0029,material("",Color("8674ff"),1,2.4))
  else:
   box(h,V(0,.034,-.113),V(.092,.119,.052),body)
   box(h,V(0,.056,-.085),V(.078,.039,.005),rubber)
   box(h,V(0,.056,-.081),V(.066,.026,.004),material("",Color("cb955f"),1,1.56))
   for j in 13:box(h,V(-.029+j*.0048,.061,-.078),V(.0012,.006 if j%3 else .011,.002),anodized)
   for j in 5:box(h,V(0,.022-.005*j,-.085),V(.069,.0022,.005),rubber)
   meter_dial=box(h,V(.003,.052,-.076),V(.0017,.018,.002),material("",RED,1,1.2))
   cylinder(h,V(.026,.109,-.12),.009,.03,anodized)
   tube(h,V(-.028,.091,-.122),V(-.028,.225,-.122),.003,aluminum)
   cylinder(h,V(-.028,.225,-.122),.004,.012,rubber)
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
 hud_item=textlabel(hud,"",40,628,487,55,17,Color("d4bd9e"),0)
 performance=textlabel(hud,"",35,22,413,37,16,COLD,0)
 status_bar=textlabel(hud,"",273,545,734,60,17,GOLD)

func extras():
 var wood=material("brown_planks_03",Color("8f725b"),.46)
 var p=V(1.02,.108,8.71)
 var wreck=model("painted_wooden_chair_01",p+V(.913,.256,-.815),.75,1.05)
 wreck.rotation.z=1.48
 for i in 7:
  var slat=box(self,p+V(.39*sin(i*1.831),-.078+i*.009,-.39+.22*cos(i*2.7)),V(.436+i*.029,.035,.086),wood)
  slat.rotation.y=i*1.01
 loose_torch=add(self,Node3D.new(),p)
 var device=loose_torch
 var metal=matte3("596160",.65,.42)
 cylinder(device,Vector3.ZERO,.053,.426,metal,V(0,0,PI/2))
 cylinder(device,V(-.213,0,0),.089,.128,metal,V(0,0,PI/2))
 cylinder(device,V(-.282,0,0),.078,.016,material("",Color("ffe5a1"),1,2.4),V(0,0,PI/2))
 for n in 9:cylinder(device,V(-.123+.038*n,0,0),.057,.012,wood,V(0,0,PI/2))
 device.rotation.y=-.52
 flash_glow=light(p+V(-.44,.15,-.17),WARM,1.86,2.31)

func hand_tick(dt):
 var live=state=="play"
 hand.visible=live and not bag.is_empty()
 hud_item.visible=false
 status_bar.visible=live and status_bar.text!=""
 palm_fill.visible=hand.visible
 performance.visible=live and opt.meter
 if not live:return
 tool_timer=move_toward(tool_timer,0,dt)
 if tool_timer<.236:show_gear=gear
 for i in handles.size():handles[i].visible=i==show_gear
 var drop=sin(PI*tool_timer/.45)
 var w=float(opt.sway)*.01
 var d=clampf(tan(deg_to_rad(cam.fov*.5))/.727,.72,1.34)
 var pos=V(.222*d,-.176*d,-.354)
 if show_gear==2:pos+=V(.016,-.016,-.053)
 hand.position=pos+V(.006*sin(gait)*w-lag.x*.00035,-.246*drop+w*(.004*cos(gait*2)+.003*sin(time*1.95)+lag.y*.00051),.052*drop)
 hand.rotation=V(-.01-drop*.68+.013*cos(gait)*w+lag.y*.002,.24+.018*sin(time*1.54)+lag.x*.002,-.34+.03*sin(gait)*w)
 if show_gear==2:hand.rotation.z=-.09
 spot.light_color=light_color
 spot.spot_angle=31
 palm_fill.light_energy=1.39 if flashlight else .77
 meter_dial.position.x=.018*sin(time*2.7)+.005*sin(time*22)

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
    if n.get_child_count()!=0 or not n.material_override or not n.mesh is PrimitiveMesh or n.material_override==pane:continue
    if n.mesh is PlaneMesh or n.material_override is ShaderMaterial:continue
    var bounds=n.get_aabb().size
    if bounds.length()>11.:continue
    var pt=n.global_position
    var bin3=Vector3i(floori(pt.x/8.0),roundi(pt.y/7.0),floori(pt.z/8.0))
    var tiny=bounds.length()<.58 or (minf(bounds.x,minf(bounds.z,bounds.y))<.035 and bounds.length()<2.1)
    if tiny:n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var key=[bin3,n.material_override,n.cast_shadow]
    if not batches.has(key):batches[key]=[]
    batches[key].append(n)
   elif n.get_class()=="Node3D" and n.scene_file_path=="":todo.append_array(n.get_children())
 for key in batches:
  var nodes=batches[key]
  if nodes.size()<3:continue
  var origin=Vector3(key[0])*V(8,7,8)+V(4,0,4)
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
var cctv_lights=[]
var sights=[V(-1,.4,-18),V(-3,8.4,-31),V(-9,4.72,-18)]
func build_monitors():
 feeds=[V(4.79,3.18,-10.33),V(8.82,11.28,-22.87),V(-5.27,7.19,-10.53)]
 var i=0
 for v in feeds:
  model("security_camera_01",v,1.02)
  var ir=light(v.lerp(sights[i],.52)+V(0,.35,0),COLD,0.,10.4)
  cctv_lights.append(ir)
  var p=V(-10.56+i*.97,-2.615,-20.11)
  box(self,p,V(.923,.725,.448),ink)
  box(self,p+V(0,.026,.228),V(.841,.581,.031),brushed)
  for n in 9:box(self,p+V(-.32+n*.04,-.311,.226),V(.016,.039,.011),dark3)
  var knob=mobile(cylinder(self,p+V(.34,-.305,.247),.038,.052,brass3,V(PI/2,0,0)))
  register("tv"+str(i),knob,Vector3.ZERO,"تبديل القناة","Change channel",2.45)
  var viewport=add(self,SubViewport.new())
  viewport.size=Vector2i(384,256)
  viewport.world_3d=get_viewport().world_3d
  viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
  var eye=add(viewport,Camera3D.new(),v)
  eye.fov=53
  eye.cull_mask=128|2|256
  eye.current=true
  var screen=add(self,MeshInstance3D.new(),p+V(0,.028,.246))
  screen.mesh=QuadMesh.new()
  screen.mesh.size=Vector2(.802,.539)
  screen.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  screen.material_override=ShaderMaterial.new()
  screen.material_override.shader=preload("res://art/crt.gdshader")
  screen.material_override.set_shader_parameter("video",viewport.get_texture())
  var stamp=mark(screen,V(0,.211,.005),"","",.00081)
  var caption=mark(screen,V(0,-.213,.005),"","",.00082)
  for line in [caption,stamp]:
   line.shaded=false
   line.outline_size=8
   line.modulate=Color("d4ffdd")
  monitors.append({"view":viewport,"eye":eye,"screen":screen,"stamp":stamp,"caption":caption,"knob":knob})
  i+=1

func signal_for(index):
 return int(story.get("crt"+str(index),[0,1,3][index]))

func tune(i):
 var channel=(signal_for(i)+1)%4
 story["crt"+str(i)]=channel
 var knob=monitors[i].knob
 knob.position.z=-19.886
 create_tween().tween_property(knob,"position:z",-19.863,.17)
 audio("click",-12,false,1.42,knob.position)
 if channel==2 and not story.has("footage"):
  story.footage=true
  audio("key",-21,false,.71,knob.position)
 refresh_tv(i)
 save()

func refresh_tv(i):
 var tv=monitors[i]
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
 for ir in cctv_lights:ir.light_energy=0.
 streaming=false
 scene_origin=V(999,999,999)

func cctv_tick(dt):
 var p=player.position
 if state!="play" or p.y> -2 or p.x> -3.8 or p.z< -21.4:
  if streaming:close_feed()
  return
 if not streaming:
  streaming=true
  scene_origin=V(999,999,999)
  for ir in cctv_lights:ir.light_energy=3.12
  for i in monitors.size():refresh_tv(i)
 cctv_elapsed+=dt
 if cctv_elapsed<.06:return
 cctv_elapsed=0.
 refresh_tv(cctv_next)
 cctv_next=(cctv_next+1)%3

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
 if vis_age<.26 and center.distance_to(scene_origin)<2.35:return
 vis_age=0.
 scene_origin=center
 var budget=[0,0,3,5][opt.shadow]
 var dist=[24.,40.,65.][opt.draw]
 var ranked=[]
 for light3 in local_lights:
  var d=light3.global_position.distance_to(center)
  var on=d<minf(dist,26.) and (abs(light3.global_position.y-center.y)<4.0 or light3.global_position.x>7) and (light3.position.z>25)==(center.z>25)
  light3.visible=(on and (not light3.has_meta("street") or city_on)) or (streaming and light3 in cctv_lights)
  if on and budget and light3 in lights and d<16:ranked.append([d,light3])
 ranked.sort_custom(func(a,b):return a[0]<b[0])
 var selected=[]
 for i in mini(budget,ranked.size()):selected.append(ranked[i][1])
 for light3 in lights:light3.shadow_enabled=light3 in selected
 for item in world_items:
  var delta=item.position.distance_squared_to(center)
  var show=delta<dist*dist and (absf(item.position.y-center.y)<5.3 or streaming)
  if item.visible!=show:item.visible=show

func performance_tick(dt):
 frame_count+=1
 if state!="play" or replay_test:
  frame_count=0;ratio_time=0
  return
 ratio_time+=dt
 if ratio_time<1.25:return
 var target=[30,45,60,90][opt.target]
 if opt.limit!=5:target=mini(target,[30,60,90,120,144][opt.limit])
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
 performance.text="%d FPS      %d%%      %d m"%[roundi(fps),int(auto_scale),[24,40,65][opt.draw]]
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
 var joint=add(root,Node3D.new(),V(x,1.12,dir*.157))
 joint.add_to_group("levers")
 cylinder(joint,Vector3.ZERO,.036,.091,mat,V(PI/2,0,0))
 tube(joint,V(0,0,dir*.035),V(-.219,0,dir*.035),.023,mat)
 cylinder(joint,V(-.219,0,dir*.035),.025,.034,mat,V(0,0,PI/2))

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
 box(p,Vector3.ZERO,V(w,.247,.043),brushed)
 box(p,V(0,0,.023),V(w-.023,.221,.012),placard)
 box(p,V(-w*.5+.05,0,.031),V(.037,.214,.006),brass3)
 var label=mark(p,V(.019,0,.034),ar,en,minf(.00202,(w-.136)/(maxi(ar.length(),en.length())*35.)),Color("e5dfc8"))
 label.shaded=false
 for s in [-1,1]:cylinder(p,V(s*(w*.5-.05),.072,.035),.009,.008,brushed,V(PI/2,0,0))
 return p

func register(id,node,offset,ar,en,r=2.25):
 targets[id]=[node,offset,ar,en,r]

func door(id,p,yaw,ar,en):
 var root=mobile(add(self,Node3D.new(),p))
 root.rotation.y=yaw
 var leaf=add(root,Node3D.new(),V(-.73,0,0))
 var mat=material("worn_plaster_wall",Color("3b6669") if p.y>0 else Color("624f40"),2)
 for side in [-1,1]:
  box(root,V(.787*side,1.31,0),V(.096,2.62,.31),steel3)
  box(leaf,V(1.307,1.084,side*.084),V(.132,.34,.028),brushed)
  if id=="observe":
   cylinder(leaf,V(1.307,1.12,.126*side),.042,.059,steel3,V(PI/2,0,0))
   box(leaf,V(1.307,1.12,.167*side),V(.034,.031,.048),brass3).rotation.z=.34
  else:lever(leaf,1.307,side,brushed)
  box(leaf,V(.73,.204,.063*side),V(1.36,.338,.022),brushed)
  box(leaf,V(.73,1.826,.063*side),V(.507,.75,.03),brushed)
  box(leaf,V(.73,1.826,.081*side),V(.451,.69,.012),ink)
  for k in [-1,0,1]:box(leaf,V(.73+.11*k,1.826,.089*side),V(.008,.684,.007),steel3)
 box(root,V(0,2.607,0),V(1.67,.126,.31),steel3)
 box(leaf,V(.73,1.279,0),V(1.45,2.54,.114),mat)
 for y in [.34,1.24,2.28]:cylinder(leaf,V(0,y,0),.035,.152,brass3)
 connect_door(id,leaf)
 plaque(p+V(0,2.82,0)+V(0,0,.131).rotated(Vector3.UP,yaw),yaw,ar,en,1.23)

func connect_door(id,leaf):
 var hit=solid(leaf,V(1.455,2.49,.128),V(.73,1.267,0))
 doors[id]={"leaf":leaf,"phase":0.,"goal":0.,"hit":hit,"swing":1.,"turn":0.}
 register(id,leaf,V(.99,1.26,.0),"فتح الباب","Open door",2.5)

func slab(x1,x2,z1,z2,y,m,ceiling=true):
 box(self,V((x1+x2)*.5,y-.1,(z1+z2)*.5),V(x2-x1,.2,z2-z1),m,true)
 if ceiling:box(self,V((x1+x2)*.5,y+3.68,(z1+z2)*.5),V(x2-x1,.21,z2-z1),plaster,true)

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
  box(self,mid+V(0,1.82,0),edge_size(norm,length,3.64,.204),c,true)
  for part in [[.1,.195,.241,steel3],[.954,.096,.244,rail],[1.028,.018,.249,brushed],[3.47,.09,.241,ivory3]]:
   box(self,mid+Vector3.UP*part[0],edge_size(norm,length,part[1],part[2]),part[3])
 if hole==null:return
 var center=origin+dir*hole
 if not window:
  box(self,center+V(0,3.103,0),edge_size(norm,1.62,1.06,.213),c,true)
  return
 for k in [[.54,1.08],[3.31,.66]]:
  box(self,center+V(0,k[0],0),edge_size(norm,w*2,k[1],.21),c,true)
 solid(self,edge_size(norm,w*2,2,.079),center+V(0,2,0))
 for j in range(-2,3):
  box(self,center+dir*j*(w*.5)+V(0,2,0),edge_size(norm,.076,2,.182),steel3)
 for h in [1.06,2.62,2.98]:
  box(self,center+V(0,h,0),edge_size(norm,4.42,.065,.38 if h<1.3 else .184),brushed)
 var glass=add(self,MeshInstance3D.new(),center+V(0,2.01,0))
 glass.mesh=QuadMesh.new()
 glass.mesh.size=Vector2(4.35,1.95)
 glass.rotation.y=PI/2 if side else 0
 glass.material_override=pane
 if not (y==8 and axis==-21):glazing.append([glass.position,dir*2.18])
 if y==0 and side and axis==14:
  var fracture=ShaderMaterial.new()
  fracture.shader=preload("res://art/crack.gdshader")
  glass.material_override=fracture
 glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for side_x in [-1,1]:
  for i in 6:
   box(self,center+dir*side_x*(2.14-i*.066)+V(0,.098,0),edge_size(norm,.084,2.19,.234+.085*sin(i*1.76)),material("denim_fabric",Color("696b60"),.69)).position.y+=1.84

func lamp_at(p,warm=false,power=2.55):
 var color=Color("f7c788") if warm else Color("acdaeb")
 var top=p+V(0,3.474,0)
 box(self,top,V(1.53,.125,.435),steel3)
 var tubes=mobile(add(self,Node3D.new(),top))
 for k in [-1,1]:cylinder(tubes,V(0,-.077,k*.099),.039,1.38,material("",color,1,1.9),V(0,0,PI/2))
 var l=light(p+V(0,3.012,0),color,power,8.52,true)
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
  for z in [-21,-13]:box(self,V(10,y+3.82,z),V(8,.36,.204),plaster,true)
  box(self,V(14,y+3.82,-17),V(.204,.36,8),plaster,true)
  var captions=[["الأمن","Security"],["الاستقبال","Reception"],["العنبر","Ward"],["المشرحة","Mortuary"]]
  var post=V(8.,y+1.66,-17)
  box(self,post,V(.126,3.32,1.18),rail,true)
  for d in [-1,0,1]:
   if j+d< -1 or j+d>2:continue
   var c=captions[j+d+1]
   var way=["B","G","1","2"][j+d+1]+"   "
   var q=plaque(post+V(-.088,d*.315,0),-PI/2,way+c[0],way+c[1],1.12)
   if d:
    for side in [-1,1]:box(q,V(.447*d,.024*side,.043),V(.082,.017,.007),cyan3).rotation.z=-.66*d*side
  light(V(7,y+2.55,-17),WARM,1.82,5.5)
  if j==2:break_stair_top(y)
  else:
   slab(12,14,-21,-13,y+2,tile,false)
   for dir in [1,-1]:
    var z=-17+dir*2
    var y0=y+(0 if dir==1 else 2)
    var ramp=solid(self,V(sqrt(20.)+.07,.096,3.86),V(10,y0+.95,z))
    ramp.rotation.z=atan(.5*dir)
    for k in 12:
     var u=(k+.5)/12.
     var pt=V(10+dir*(u-.5)*4,y0+u*2-.094,z)
     box(self,pt,V(.336,.198,3.86),tile)
     box(self,pt+V(-.14*dir,.101,0),V(.046,.008,3.82),brass3)
    for side in [-1,1]:
     var left=V(10-dir*2,y0+.94,z+1.811*side)
     var right=left+V(dir*4,2,0)
     tube(self,left,right,.046,rail)
     for k in 6:
      var p=left.lerp(right,.20*k)
      tube(self,p,p-Vector3.UP*.994,.022,brushed)
   box(self,V(10,y+2,-17),V(4,4,.162),plaster,true)
   light(V(12.81,y+4.19,-17),COLD,2.6,6.1)
 slab(8,14,-21,-17,-4,tile,false)
 partition(-4,8,-21,-17,plaster,null,true)
 box(self,V(10,11.67,-17),V(8,.21,8),plaster,true)

func break_stair_top(y):
 box(self,V(8,y+.57,-15),V(.104,1.14,4),steel3,true)
 tube(self,V(8,y+1.14,-17),V(8,y+1.14,-13),.052,brass3)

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
 plaster=material("worn_plaster_wall",Color("959a8f"),2.6)
 desk_wood=material("brown_planks_03",Color("8f6242"),1.54)
 tile=material("concrete_floor_damaged_01",Color("8c887f"),2.75)
 rail=material("blue_plaster_weathered",Color("5c817f"),1.12)
 ink=material("",Color("1a2a30"))
 paper=material("white_plaster_rough_01",Color("fff0cb"),.39,.07)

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
  box(self,p,V(.52,.173,.23),material("",RED,1,1.62))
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
 box(self,p+V(0,.468,0),V(w-.2,.936,.76),desk_wood,true)
 box(self,p+V(0,.977,0),V(w,.082,1.04),brushed)
 box(self,p+V(0,.64,.391),V(w-.22,.39,.033),rail)
 contact(p,w*1.35,1.76)

func field_item(id,p,ar,en,parent=self):
 var root=mobile(add(parent,Node3D.new(),p))
 pickup[id]=root
 catalog[id]=[ar,en]
 register(id,root,Vector3.ZERO,"خذ "+ar,"Take "+en)
 item_shape(root,id)
 return root

func page(id,p,title_ar,title_en,ar,en,voices=[],parent=self):
 records[id]=[ar,en,voices]
 var root=field_item(id,p,title_ar,title_en,parent)
 root.rotation.x=-PI/2
 root.rotation.y=.17
 return root

func page_text(root,id):
 box(root,Vector3.ZERO,V(.218,.306,.004),paper)
 box(root,V(0,.104,.0025),V(.186,.0018,.001),maroon)
 box(root,V(0,-.099,.0025),V(.186,.0011,.001),ink)
 mark(root,V(0,.123,.0034),catalog[id][0],catalog[id][1],.000223,Color("621e17"))
 var text=mark(root,V(0,.001,.0035),records[id][0],records[id][1],.000226,Color("152025"))
 text.width=820
 text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 text.line_spacing=6
 mark(root,V(.046,-.122,.0036),"السجل الطبي","FILE  /  0317",.000129,Color("712220"))
 for k in 13:box(root,V(-.091+k*.004,-.122,.003),V(.00086+k%3*.00062,.017,.0007),ink)

func item_shape(p,id):
 if id=="handle":
  ring(p,Vector3.ZERO,.097,.012,maroon).rotation.x=0.
  for i in 4:tube(p,Vector3.ZERO,V(.092*cos(i*PI/2),0,.092*sin(i*PI/2)),.009,brass3)
  cylinder(p,Vector3.ZERO,.027,.059,brass3)
  box(p,V(0,.031,0),V(.022,.002,.022),ink)
 elif id=="uv":
  cylinder(p,Vector3.ZERO,.032,.257,ink,V(0,0,PI/2))
  for j in 3:cylinder(p,V(-.086+.025*j,0,0),.035,.012,brushed,V(0,0,PI/2))
  cylinder(p,V(-.135,0,0),.038,.052,material("",Color("7946ec"),1,1.32),V(0,0,PI/2))
 elif id=="slide":
  box(p,Vector3.ZERO,V(.192,.008,.149),ink)
  for j in [-1,1]:
   box(p,V(j*.046,.005,0),V(.073,.004,.119),material("",Color("718993"),1,.32))
   for k in 6:box(p,V(j*.046,.008,k*.014-.034),V(.059-.004*k,.002,.005),ivory3)
 elif id=="seal":
  box(p,Vector3.ZERO,V(.128,.049,.074),desk_wood)
  box(p,V(0,-.026,0),V(.124,.012,.072),maroon)
  cylinder(p,V(0,.061,0),.026,.091,brass3)
  cylinder(p,V(0,.11,0),.037,.034,maroon)
 elif id=="reel":make_reel(p)
 elif records.has(id):
  page_text(p,id)
 elif id=="crowbar":
  var red=material("rusty_metal_02",Color("a93424"),.19)
  tube(p,V(-.377,0,0),V(.34,0,0),.018,red)
  tube(p,V(-.377,0,0),V(-.426,.037,0),.018,brushed)
  for s in [-1,1]:
   box(p,V(-.461,.047,.013*s),V(.088,.012,.021),brushed).rotation.z=-.22
  tube(p,V(.34,0,0),V(.39,-.017,0),.016,brushed)
 elif id=="fuse":
  cylinder(p,Vector3.ZERO,.036,.204,ivory3,V(0,0,PI/2))
  for s in [-1,1]:cylinder(p,V(.085*s,0,0),.039,.042,brass3,V(0,0,PI/2))
  for k in [-1,1]:cylinder(p,V(.044*k,0,0),.037,.008,maroon,V(0,0,PI/2))
 elif id=="band":
  var b=ring(p,Vector3.ZERO,.074,.012,ivory3)
  b.rotation.x=0
  b.scale.y=1.6
  box(p,V(0,.021,.062),V(.112,.014,.032),paper)
  mark(p,V(0,.029,.062),"14  •  N","14  •  N",.00024,Color.BLACK).rotation.x=-PI/2
 elif id=="key":
  ring(p,V(.064,0,0),.028,.006,brass3).rotation.x=0
  box(p,V(-.024,0,0),V(.131,.009,.014),brass3)
  for k in 4:box(p,V(-.081+k*.012,0,.009),V(.008,.009,.026-.01*(k%2)),brass3)
 elif id=="recording":
  box(p,Vector3.ZERO,V(.094,.042,.192),ink)
  for j in 9:box(p,V(0,.022,-.075+j*.006),V(.069,.003,.002),brushed)
  box(p,V(0,.022,.005),V(.073,.004,.031),cyan3)
  cylinder(p,V(0,.026,.057),.016,.01,maroon)
  mark(p,V(0,.025,.005),"03:17","03:17",.00024,Color.BLACK).rotation.x=-PI/2
 elif id=="cup":
  cylinder(p,Vector3.ZERO,.047,.119,ivory3)
  cylinder(p,V(0,.06,0),.044,.002,dark3)
  ring(p,V(.046,0,0),.033,.007,ivory3)
 else:
  box(p,Vector3.ZERO,V(.098,.007,.155),ivory3)
  box(p,V(0,.004,-.052),V(.098,.002,.032),rail)
  mark(p,V(0,.006,.008),"أمن","STAFF",.00032,Color.BLACK).rotation.x=-PI/2

func tray(id,p,width,depth,high,title,body=false):
 var base=add(self,Node3D.new(),p)
 var frame=brushed if body else desk_wood
 box(base,V(0,0,-depth),V(width,high,.055),ink)
 for s in [-1,1]:
  box(base,V(s*width*.5,0,-depth*.5),V(.04,high+.04,depth),frame)
  box(base,V(0,s*high*.5,-depth*.5),V(width,.032,depth),frame)
 var slide=mobile(add(base,Node3D.new()))
 var bottom=-high*.5+.042
 box(slide,V(0,bottom,-depth*.5),V(width-.064,.038,depth),brushed)
 for s in [-1,1]:box(slide,V(s*(width*.5-.045),bottom+.045,-depth*.5),V(.023,.11,depth),brushed)
 var hinge=add(slide,Node3D.new(),V(0,bottom,0))
 var front=add(hinge,Node3D.new(),V(0,-bottom,0))
 box(front,V(0,0,.007),V(width-.015,high-.018,.05),frame)
 handle_small(front,V(width*.16,.038,.105),width*.35)
 box(front,V(-width*.252,0,.039),V(.211,.112,.014),paper)
 mark(front,V(-width*.252,0,.048),title,title,.00114,Color("42251c"))
 var collision=solid(front,V(width-.05,high-.027,.057),V(0,0,.014))
 solid(slide,V(width-.07,.05,depth),V(0,bottom,-depth*.5))
 var handle=V(.07,.033,.122)
 register(id,front,handle,"اسحب الدرج","Pull drawer",2.5)
 drawers[id]={"n":slide,"hinge":hinge,"tilt":.92 if body else .26,"travel":depth*.84,"want":0.,"v":0.,"f":0.,"w":width,"h":high,"empty":false}
 if body:
  for i in 2:box(slide,V(0,bottom+.033,-.31-i*.89),V(width-.154,.02,.092),dark3)
  if id in ["cold12","cold16","cold18"]:
   for j in 31:
    var stain=cylinder(slide,V(rng.randf_range(-.27,.27),bottom+.021+.00009*j,-rng.randf_range(.15,1.58)),rng.randf_range(.02,.086),.003,maroon,Vector3.ZERO,10)
    stain.scale.z=rng.randf_range(.56,2.)
 elif id=="drawer1":
  box(slide,V(0,bottom+.041,-.26),V(.725,.043,.375),dark3)
  field_item("badge",V(-.151,bottom+.071,-.26),"بطاقة الأمن","staff badge",slide)
  field_item("fuse",V(.147,bottom+.106,-.26),"مصهر احتياطي","spare fuse",slide)
 else:
  for j in 3:cylinder(slide,V(-.192+j*.132,bottom+.065,-.217),.031,.15,ivory3,V(PI/2,0,0))
 if id=="cold14":
  box(slide,V(0,bottom+.134,-.51),V(.805,.211,.52),ivory3)
  field_item("key",V(.12,bottom+.258,-.467),"مفتاح السجل","registry key",slide).scale=Vector3.ONE*1.45
  page("tag",V(-.15,bottom+.25,-.48),"بطاقة نقل","Transfer slip","الدرج ١٤. سوار نادر. سُجّل باسم سامر. نسختان لدى مكتب الطبيب في المشرحة.","Drawer 14. Nadir’s band. Entered as Samir. Two copies at the mortuary desk.",[72,73],slide)
 return slide

func theatre(p):
 var unit=add(self,Node3D.new(),p)
 solid(unit,V(2.42,1.01,1.04),V(0,.505,0))
 box(unit,V(0,.112,0),V(1.43,.2,.77),steel3)
 cylinder(unit,V(0,.535,0),.209,.785,brushed)
 box(unit,V(0,.965,0),V(2.48,.142,1.04),brushed)
 for i in 17:box(unit,V(-1.06+i*.13,1.043,0),V(.014,.019,.89),steel3)
 for s in [-1,1]:box(unit,V(0,1.066,.51*s),V(2.49,.08,.031),brushed)
 tube(unit,V(.58,3.54,.46),V(.58,2.77,.46),.05,brushed)
 tube(unit,V(.58,2.77,.46),V(0,2.56,0),.046,brushed)
 cylinder(unit,V(0,2.49,0),.448,.153,brushed)
 for a in 8:cylinder(unit,V(.279*cos(a*PI/4),2.406,.279*sin(a*PI/4)),.076,.029,cyan3)
 table_lights.append(light(p+V(0,2.16,0),COLD,1.26,3.25))
 # The middle station remains clear for the intercom and specimen labels.
 var station=0 if p.x< -6 else (2 if p.x>0 else 1)
 if station==1:
  furnishing("medicoscopia_bottle2",V(-.88,1.057,-.2),.73,.27,unit,false)
  model("binder_notebook",V(.72,1.06,0),.23,.87,unit)
 else:
  var dir=1 if station==0 else -1
  var patient=model("case_a" if station==0 else "case_b",V(dir*.896,1.159,.032*dir),dir*PI/2,1. if station==0 else 1.032,unit)
  patient.rotate_object_local(Vector3.RIGHT,-PI/2)
  pose(patient,"Rest",.17 if station==0 else 1.39)
  var rig=patient.find_children("*","Skeleton3D",true,false)[0]
  bend(rig,"head",V(.039,dir*.41,-.047))
  bend(rig,"l-shoulder",V(.043,0,.21 if station==0 else .058))
  bend(rig,"r-shoulder",V(.039,0,-.045 if station==0 else -.24))
  var cloth=patient.find_children("*","MeshInstance3D",true,false)[0]
  var skin=cloth.get_active_material(0).duplicate()
  skin.vertex_color_use_as_albedo=false
  skin.albedo_color=Color("958f89")
  cloth.set_surface_override_material(0,skin)
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://art/workwear.gdshader")
  mat.set_shader_parameter("tailoring",0.)
  mat.set_shader_parameter("fabric",preload("res://art/denim_fabric_Diffuse.jpg"))
  mat.set_shader_parameter("weave",preload("res://art/denim_fabric_nor_gl.jpg"))
  cloth.set_surface_override_material(1,mat)
  for k in (14 if station==0 else 23):
   var at=V(-.23*dir+.173*sin(k*2),1.059+k*.0002,(.281 if station==0 else -.15)+.116*cos(k))
   cylinder(unit,at,.049+.034*sin(k),.004,maroon)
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
 cylinder(bell,V(0,.027,0),.132,.053,dark3)
 cylinder(bell,V(0,.082,0),.104,.094,brass3).mesh.top_radius=.042
 cylinder(bell,V(0,.147,0),.031,.047,brushed)
 register("bell",bell,V(0,.1,0),"اضغط جرس الاستقبال","Ring the reception bell")
 light(V(-2.51,1.73,-18.64),WARM,1.62,3.18)
 page("log",V(-2.48,1.03,-18.79),"سجل المناوبة","Shift report","٠٣:١٧. اختفى طلب النقل. راجعوا الكاميرا ٣. مصهر الطوارئ في درج الأمن ٢ في القبو. عجلة الصمام بالمغسلة.","03:17. Transfer request missing. Check camera 03. Spare fuse in Security drawer 2 downstairs. Valve wheel taken to Laundry.",[8])
 model("vintage_telephone_wall_clock",V(2.5,1.38,-24.76),0,1.35)
 register("phone",self,V(2.5,1.44,-24.53),"سماعة الهاتف","Use telephone")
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
 counter_top(V(-9.57,-4,-20.07),3.64)
 build_monitors()
 var cabinet=V(-8.1,-4,-16.)
 for j in 3:tray("drawer"+str(j),cabinet+V(0,.216+j*.342,0),.92,.68,.323,str(j+1))
 solid(self,V(1.,1.117,.68),cabinet+V(0,.556,-.355))
 box(self,cabinet+V(0,1.093,-.328),V(1.014,.06,.765),brushed)
 box(self,V(-8.1,-2.732,-16.46),V(1.04,.335,.12),desk_wood)
 plaque(V(-8.1,-2.732,-16.366),0,"الاحتياطي","SPARES",1.01)
 counter_top(V(-11.92,-4,-20.07),1.)
 model("vintage_radio_transceiver",V(-11.92,-2.965,-20.1),0,.46)
 model("portable_generator",V(-1.09,-4,-29.54),.19,1.38)
 solid(self,V(1.72,1.25,1.05),V(-1.09,-3.39,-29.54))
 for j in 4:
  tube(self,V(5.61,-.87,-21.2-j*.11),V(5.61,-.87,-30.79),.079,brushed)
  tube(self,V(5.63-j*.28,-.85,-30.67),V(5.63-j*.28,-3.98,-30.67),.081,steel3)
 counter_top(V(-.2,-4,-25.9),2.69)
 field_item("crowbar",V(-.26,-2.922,-25.66),"عتلة","pry bar")
 model("metal_toolbox",V(-1,-2.946,-26.11),0,.78)
 var panel3=add(self,Node3D.new(),V(2.97,-2.5,-30.73))
 box(panel3,Vector3.ZERO,V(1.65,1.71,.19),steel3)
 box(panel3,V(0,0,.107),V(1.54,1.54,.066),ink)
 for i in 3:
  var x=-.59+i*.197
  for s in [-1,1]:box(panel3,V(x,.18*s,.179),V(.135,.09,.098),brass3)
  if i!=1:cylinder(panel3,V(x,0,.194),.056,.383,ivory3)
 relay=mobile(cylinder(panel3,V(-.393,0,.194),.056,.383,ivory3))
 register("insert",panel3,V(-.393,0,.247),"ركّب المصهر","Fit the fuse")
 var switch=mobile(add(panel3,Node3D.new(),V(.376,0,.194)))
 moving["switch"]=switch
 for i in [-1,1]:tube(switch,V(i*.136,0,0),V(i*.136,.32,.107),.031,brushed)
 tube(switch,V(-.17,.32,.107),V(.17,.32,.107),.056,maroon)
 register("switch",panel3,V(.376,0,.28),"اسحب القاطع","Pull main switch")
 plaque(V(2.97,-1.36,-30.84),0,"لوحة الطوارئ","Emergency power",1.58)
 # Children's ward. One pair of beds is marked with transposed names.
 for j in 4:
  var p=V(-6.43-1.955*j,4,-18.19)
  if j in [0,3]:
   p.z+=.38 if j==3 else -.21
   furnishing("adjustable-hospital-bed",p,.21 if j==3 else -.047,.986 if j==3 else .91)
   if j==3:furnishing("hand_truck",p+V(-1.16,0,.32),1.2,1.15)
   else:cart(add(self,Node3D.new(),p+V(1.42,0,1.85)),1)
  else:
   model("old_bed_frame",p,0,1.17)
   box(self,p+V(0,.64,0),V(1.07,.22,2.22),ivory3)
   box(self,p+V(.049 if j==1 else 0,.825,-.77),V(.79,.146,.4),ivory3).rotation.y=.22 if j==1 else 0.
   if j==2:box(self,p+V(0,.781,.321),V(1.086,.096,1.53),material("denim_fabric",Color("658387"),1.12))
   else:furnishing("folded_clothes",p+V(.11,.751,.52),.27,.18,self,false)
   solid(self,V(1.13,.822,2.29),p+V(0,.411,0))
  contact(p,1.73,3.22)
  plaque(V(p.x,5.764,-19.857),0,str(12+j),str(12+j),.734)
  if j==2:
   field_item("band",p+V(0,.867,.871),"سوار نادر","Nadir’s wristband")
   light(p+V(0,1.62,.45),WARM,1.02,2.8)
 model("wheelchair_01",V(-13.1,4,-12),1.28)
 solid(self,V(1.,.96,.81),V(-13.1,4.48,-12))
 counter_top(V(-7.65,4,-12.2),2.62)
 field_item("recording",V(-7.2,5.052,-12.09),"مسجّل الممرّضة","nurse recorder")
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
  for k in 7:box(self,V(x,8.006,-27.58+k*.039),V(.53,.011,.021),steel3)
 counter_top(V(6.26,8,-35.67),3.94)
 model("desk_lamp_arm_01",V(7.49,9.02,-35.65))
 radiograph(self,V(6.56,9.94,-37.76))
 var book=add(self,Node3D.new(),V(5.87,9.047,-35.42))
 box(book,Vector3.ZERO,V(.57,.067,.37),dark3)
 box(book,V(0,.04,0),V(.54,.017,.354),paper)
 mark(book,V(0,.05,0),"سجلّ الوفيات   •   ١٤","DEATH REGISTER   /   14",.00054,Color.BLACK).rotation.x=-PI/2
 var lid=mobile(add(book,Node3D.new(),V(-.282,.065,0)))
 box(lid,V(.282,0,0),V(.565,.024,.386),dark3)
 mark(lid,V(.28,.014,0),"سجل الوفيات","Death register",.00071).rotation.x=-PI/2
 box(lid,V(.544,.016,0),V(.051,.013,.082),brass3)
 moving["lid"]=lid
 var comparison=mobile(add(book,Node3D.new(),V(-.176,.074,.077)))
 item_shape(comparison,"band")
 moving["comparison"]=comparison
 register("register",book,Vector3.ZERO,"افتح سجل الوفيات","Unlock the death register")
 light(V(5.7,9.68,-35.73),WARM,1.21,3.15)
 plaque(V(5.68,10.84,-37.84),0,"سجل الوفيات","REGISTRY")
 doctor=actor("doctor",V(2,4,-12),0)
 conceal_orderly(doctor)
 runner=actor("samir",V(0,-4,-23.5),0,1.06)
 double_actor=actor("samir",V(-.1,8,-33.16),0,1.06)
 double_actor.find_children("*","MeshInstance3D",true,false)[0].get_surface_override_material(0).set_shader_parameter("wounded",true)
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

func owns_light():return "torch" in bag

func clear_action():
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
 if kick_age>=0:return
 if slot=="auto":
  save_age=0.
  mark_until=time+1.4
  saved_mark.text=t("تم الحفظ","Saved")
 var x=player.position
 if x.z< -25. and absf(x.x)<3. and absf(x.y)<1. and story.has("named"):x.z=-23.75
 var opened={}
 for id in doors:opened[id]=[doors[id].goal,doors[id].swing]
 var ext={}
 for id in drawers:ext[id]=drawers[id].want
 writefile(slot,{"version":7,"run":active_id,"intro":state=="intro","story":story,"bag":bag,"selected":held_id(),"x":x.x,"y":x.y,"z":x.z,"stage":stage,"facing":facing,"pitch":pitch,"flash":flashlight,"doors":opened,"drawers":ext,"date":Time.get_datetime_string_from_system(false,true)})

func start_run(d={}):
 stranger.rotation.y=PI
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
 bag=d.get("bag",[]).duplicate()
 stage=int(d.get("stage",0))
 facing=d.get("facing",0.)
 pitch=d.get("pitch",0.)
 flashlight=d.get("flash",false)
 gear=equipped.get(d.get("selected","torch"),0)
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
  b.leaf.rotation.y=b.phase*1.52*b.swing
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
 runner.visible=not story.has("passed") and doors.plant.goal==0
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
 if touch_mode:info("اسحب يسار الشاشة للمشي ويمينها للنظر. وجّه النقطة واضغط تفاعل.","Drag left to walk, right to look. Aim the dot and tap Use.",6)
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
 portals[0].rotation.y=1.52*(1.-smoothstep(.43,1.19,s))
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

func make_belt():
 catalog["torch"]=["مصباح","Flashlight"]
 for id in catalog:
  if id=="torch":continue
  var h=add(hand,Node3D.new())
  equipped[id]=handles.size()
  handles.append(h)
  item_shape(h,id)
  h.position=V(-.031,.057,-.096)
  h.rotation=V(1.25,0,.27)
  if records.has(id):h.position=V(-.091,.119,-.143);h.rotation=V(-.13,-.25,.25)
  if id=="reel":h.rotation=V(.25,-.35,.2)
  if id=="crowbar":h.position=V(0,0,-.116);h.rotation=V(0,1.134,.73)
  if id=="cup":h.position=V(-.06,.046,-.057);h.rotation=V(.18,.67,.22)
  if id=="recording":h.rotation=V(1.18,0,.35)
  if id=="key":h.position=V(-.036,.01,-.05);h.rotation=V(1.2,1.47,0)
  for m in h.find_children("*","VisualInstance3D",true,false):
   m.layers=1024
   m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 action_stripe=rect(ui,0,0,4,43,Color("edc14c"))
 objective.add_theme_constant_override("outline_size",5)
 objective.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 bag_ui=add(ui,Control.new())
 for i in 5:
  var slot=item_tile(bag_ui,87.)
  slot[0].position=Vector2(i*93,0)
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
 bag_ui.visible=state=="play" and bag.size()>0 and not closeup and kick_age<0
 if not bag_ui.visible:return
 var center=bag.find(held_id())
 var count=mini(5,bag.size())
 var start=clampi(center-2,0,bag.size()-count)
 bag_ui.position=Vector2((dims.x-count*93)*.5,dims.y-99)
 for i in 5:
  var slot=belt[i]
  slot[0].visible=i<count
  if i<count:set_tile(slot,bag[start+i],start+i==center)

func held_id():
 return equipped.find_key(gear) if bag.size() else ""

func equip(id):
 if not id in bag:return
 gear=equipped[id]
 tool_timer=.45
 audio("click",-22,false,1.42)

func shift_bag(k):
 if bag.size():equip(bag[posmod(bag.find(held_id())+k,bag.size())])

func inventory():
 state="inventory"
 panel(t("المقتنيات","Belongings"))
 if bag.is_empty():textlabel(menu,t("الحقيبة فارغة","Nothing collected yet"),340,265,600,80)
 var cols=8
 for i in bag.size():
  var id=bag[i]
  var col=i%cols
  var row=floori(i/float(cols))
  var offset=64+(cols-mini(cols,bag.size()-cols*row))*72
  var b=btn("",offset+col*144,134+row*143,134,134,inspect_item.bind(id),id==held_id())
  var tile=item_tile(b,128.)
  tile[0].position=Vector2(3,3)
  set_tile(tile,id,id==held_id())
  b.tooltip_text=t(catalog[id][0],catalog[id][1])
 textlabel(menu,t("اختر غرضًا لحمله أو ورقة لقراءتها","Select an item to equip it or a document to read it"),150,562,980,44,18,GOLD)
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
   treatment.albedo_texture=null
   treatment.emission_enabled=false
   if n.mesh.size.y>.2:treatment.albedo_color=Color("cbb893")
   n.material_override=treatment
  if n is Label3D:
   n.shaded=false
   n.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
   n.modulate=Color("140f0b")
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
 sequence_voice([74,75,59,91] if not story.has("sync") else [74,75,92,93,94,95])
 story.listened=true
 save()

func refresh_items():
 loose_torch.visible=not owns_light()
 flash_glow.light_energy=0. if owns_light() else 1.94
 for id in pickup:pickup[id].visible=not story.has(id)
 moving["lid"].rotation.z=PI*.97 if story.has("unsealed") else 0.
 moving["comparison"].visible=story.has("matched")
 relay.visible=story.has("insert")
 moving["switch"].rotation.x=2.68 if story.has("power") else .23

func _input(e):
 if not is_instance_valid(loader) or loader.active or state=="loading":return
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
  elif state=="choice":prev="play";resume()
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
 elif key==KEY_TAB:inventory()
 elif key==KEY_F and owns_light():
  flashlight=not flashlight
  if flashlight:equip("torch")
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
  var plank=mobile(box(self,center,V(2.07,.197,.082),desk_wood))
  plank.rotation.z=.074 if i else -.104
  planks.append(plank)
  for j in 2:
   var p=plank.to_global(V(.772*(2*j-1),0,.087))
   var screw=mobile(add(self,Node3D.new(),p))
   cylinder(screw,V(0,0,-.059),.011,.133,brushed,V(PI/2,0,0))
   cylinder(screw,Vector3.ZERO,.034,.016,brass3,V(PI/2,0,0))
   box(screw,V(0,0,.009),V(.046,.005,.003),ink)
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
 pry_tool.position=n.position-pry_tool.basis*V(-.461,.047,.0)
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
  col.shape.size=source.mesh.size
  box(b,Vector3.ZERO,col.shape.size,desk_wood).layers=128
  b.apply_central_impulse(V(.22,0,1.78))
  b.angular_velocity=V(-2.41,.2,-.48)
  fallers.append(b)
  audio("Gate_Open",-16,false,.97,b.position)
 save()

func required_key(id):
 match id:
  "start":return "" if stage and not story.has("sealed") else "torch"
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
 if id=="torch":return not owns_light()
 if id=="handle" and story.has("fitted"):return false
 if id=="uv" and not story.has("cipher"):return false
 if id=="seal" and drawers.labdrawer.f<.65:return false
 if (id=="safe" or id.begins_with("wheel")) and story.has("cipher"):return false
 if id in ["echo0","echo2","echo3","echo5","echo7"] and story.has("answer"+id.right(1)):return false
 if id=="echo1" and story.has("vent"):return false
 if id=="phone" and story.has("call"):return story.has("amend")
 if id=="release" and (not story.has("named") or story.has("appeal")):return false
 if id=="start" and not stage:return false
 if id.begins_with("nail") or id in pickup:
  if story.has(id):return false
  if id in ["badge","fuse"] and drawers.drawer1.f<.65:return false
  if id in ["tag","key"] and drawers.cold14.f<.65:return false
 if id=="insert" and story.has("insert"):return false
 if id=="switch" and story.has("power"):return false
 return true

func find_target():
 focus=""
 var best=999.
 for id in targets:
  var target=targets[id]
  var at=target[0].to_global(target[1])
  var delta=at-cam.position
  var dist=delta.length()
  if dist>target[4] or not usable(id):continue
  var align=delta.normalized().dot(-cam.basis.z)
  if align<.72:continue
  var diff=delta.cross(cam.basis.z).length()
  var allowed=.29 if id in pickup or id.begins_with("nail") or id in drawers else .57
  if id in doors:allowed=.84
  if id.begins_with("wheel") or id=="safe":allowed=.174
  if id.begins_with("tv"):allowed=.39
  if diff>allowed+maxf(0.,dist-1.6)*.09:continue
  var val=diff+dist*.082+(.23 if id in doors else .0)
  if val>=best or not visible_to(cam.position,at,[player.get_rid()]):continue
  focus=id
  best=val
 prompt.text=""
 dot.modulate=GOLD if focus!="" else Color.WHITE
 if focus=="":return
 var ob=targets[focus]
 var title=t(ob[2],ob[3])
 if focus=="projector" and current_lead()=="print":title=t("افحص النسخة","Inspect carbon")
 if focus=="terminal" and current_lead()=="amend":title=t("أرسل التصحيح","Submit correction")
 if focus=="projector" and not story.has("mount"):title=t("ركّب البكرة","Mount reel")
 if focus=="register" and story.has("unsealed"):
  if story.has("named"):title=t("راجع السجل","Read entry")
  elif not story.has("matched"):title=t("طابق السوار","Compare wristband")
  elif not story.has("certified") and not story.has("previous"):title=t("اختم الطلب","Stamp petition")
  elif not story.has("copy"):title=t("راجع طلب الأم","Review the petition")
  else:title=t("حدّد اسم المريض","Identify the patient")
 if focus in doors:
  if doors[focus].goal>0:title=t("أغلق الباب","Close door")
  elif focus=="observe" and not story.has("kicked"):title=t("اركل الباب","Kick door")
  elif required_key(focus)!="":title=t("الباب مقفل","Door locked")
 if focus in drawers and drawers[focus].want>0:title=t("أغلق الدرج","Close drawer")
 if focus in drawers:title+="   "+(focus.trim_prefix("cold") if focus.begins_with("cold") else str(int(focus.right(1))+1))
 if focus.begins_with("nail"):title=t("اضغط باستمرار لانتزاع المسمار","Hold to pry out this nail")
 prompt.text=title if touch_mode else "[ E ]   "+title

func swing(id):
 var d=doors[id]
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
  runner.visible=true
 if id=="start" and not story.has("entered"):story.entered=true;say(6)
 if id=="mortuary" and not story.has("warned"):story.warned=true;say(10)
 save()

func move_parts(dt):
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
 if kick_age>=0 or id=="" or cooldown>0 or not usable(id) or pry_id!="":return
 cooldown=.27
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
   info("اختر العتلة من الحقيبة أو بعجلة الفأرة ثم انزع كل مسمار.","Equip the pry bar with Tab or the wheel, then pull each nail.")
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
   audio("key",-8,false,1.51,bell.position)
   bell.position.y-=.036
   create_tween().tween_property(bell,"position:y",1.024,.23)
   if not story.has("bell"):
    story.bell=true
    audio("slam",-16,false,.67,V(0,0,-22))
    refresh_power()
    save("turn")
    one_audio("bell",[7])
  "insert":
   if not "fuse" in bag:info("خذ المصهر من الدرج ٢ بمكتب الأمن.","Take the fuse from security drawer 2.");return
   if held_id()!="fuse":info("اختر المصهر بعجلة الفأرة أو من الحقيبة أولاً.","Equip the fuse with Tab or the wheel first.");return
   story.insert=true
   bag.erase("fuse")
   equip("torch")
   relay.visible=true
   audio("click",-10)
  "switch":
   if not story.has("vent") and not story.has("previous"):info("ضغط الأنابيب مرتفع.","Line pressure too high.");return
   if not story.has("insert"):info("ركّب المصهر في الفتحة الفارغة يسار القاطع.","Fit the fuse in the empty holder on the left.");return
   story.power=true
   create_tween().tween_property(moving["switch"],"rotation:x",2.68,.37).set_trans(Tween.TRANS_SINE)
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
   if not "key" in bag:info("المفتاح مع متعلقات نادر في البراد ١٤.","The key is in cold drawer 14 with Nadir’s things.");return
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
   elif not story.has("copy"):choose("copy")
   else:choose("named")
 save()

func choose(id):
 state="choice"
 var rows={
  "call":[["أمّي على الخط","Mum is on the line"],["أصغي إليها","Stay on the line"],["أعد السماعة","Hang up"],["«سامر؟ لا تتركه وحده هذه المرّة.»","“Samir? Please don’t leave him alone this time.”"]],
  "copy":[["طلب تصحيح الاسم","Petition to amend a name"],["خذ النسخة الكربونية","Keep the carbon copy"],["اتركها في الملف","Leave it on file"],["اسم الأم في الأسفل، وفوق توقيعها ختم أحمر واحد. رُفض الطلب.","A single red stamp above your mother’s signature. Request denied."]],
  "named":[["سجلّ الوفيات   /   ١٤","Death register   /   14"],["أصحح الاسم إلى نادر ناصر","Correct it to Nadir Nasser"],["أترك اسم سامر كما هو","Leave Samir’s name"],["رقم الدخول ٨٦١، تاريخ الميلاد ٤ آب. اسم الزائر مكتوب فوق اسم المريض. لمن يعود الملف؟","Admission 861, born 4 August. The visitor’s name covers the patient’s. Whose chart is this?"]]}
 var line=rows[id]
 panel(t(line[0][0],line[0][1]),.78)
 rect(menu,231,173,818,261,Color("d8caab"))
 var txt=textlabel(menu,t(line[3][0],line[3][1]),269,200,742,182,23,Color("232329"))
 txt.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 txt.remove_theme_color_override("font_shadow_color")
 for i in [1,2]:btn(t(line[i][0],line[i][1]),215+437*(i-1),493,415,65,resolve_choice.bind(id,i))

func resolve_choice(id,i):
 if id=="named":save("before")
 story[id]=i
 prev="play"
 resume()
 if id=="call":sequence_voice([13,42,62] if i==1 else [63])
 if id=="copy":
  say(79 if i==1 else 80)
  if i==1:
   bag.append("carbon")
   equip("carbon")
 if id=="named":
  if i==2:
   finish_start(0)
   return
  if story.get("call")==1 and story.get("copy")==1 and "carbon" in bag:
   story.appeal=true
   equip("carbon")
   info("حبر آخر تحت الختم. ضوء جهاز العرض سيكشفه.","Another layer of ink beneath the stamp. The projector will show it.",5.)
  else:sequence_voice([99,100,101])
 save()

const Casebook=preload("res://casebook.gd")
const LEVELS=["B","G","1","2"]

func current_lead():
 if story.get("appeal",false):
  for key in ["print","pair","amend","callback"]:
   if not story.has(key):return key
 if story.has("legacy") and story.has("named"):return "exit"
 if not owns_light():return "torch"
 if not stage:return "door"
 var classic=story.has("legacy")
 for id in ["entered","bell","log","footage"]:
  if classic and id in ["log","footage"]:continue
  if not story.has(id):return id
 if not story.has("badge") or not story.has("fuse"):return "spares"
 for id in ["insert","handle","vent","power","crowbar","call","letter","cipher","index","uv","band","recording","rota","violet"]:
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
 var key=current_lead()
 var row=Casebook.LEADS[key]
 var line=t(row[1],row[2])
 if key=="nails":
  var count=0
  for n in 4:count+=int(story.has("nail"+str(n)))
  line+="   %d / 4"%count
 if key=="developed":line+="   %d / 3"%int(story.get("bath",0))
 if key in ["torch","door","entered"]:return line
 return LEVELS[row[0]+1]+"   ·   "+line


func touch_hint(detail):
 if opt.lang==0:
  return detail.replace("بضغط E","بزر الإعادة").replace(" E،"," زر التفاعل،").replace(" E."," زر التفاعل.").replace(" E "," زر التفاعل ").replace("بعجلة الفأرة","من الحقيبة").replace("بالعجلة","من الحقيبة")
 return detail.replace("Lower it with E.","Tap Lower to put it away.").replace("with Tab","from the bag").replace(" E."," Use.").replace(" E "," Use ").replace("with the wheel","from the bag")

func direction_hint():
 guide.task=current_lead()
 guide.age=0.
 state="hint"
 panel("",.47)
 var row=next_clue()
 var floor_id=row[0]
 var detail=t(row[3],row[4])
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
var projector_header
var film_clock=0.
var spool
var valve_wheel
var desk_lamps={}
var flash_lamp
var terminal

func make_reel(parent):
 cylinder(parent,Vector3.ZERO,.111,.044,dark3,V(PI/2,0,0))
 for side in [-1,1]:
  cylinder(parent,V(0,0,side*.025),.127,.008,brushed,V(PI/2,0,0))
  ring(parent,V(0,0,side*.03),.123,.004,brass3)
  for n in 6:
   cylinder(parent,V(.077*cos(n*TAU/6),.077*sin(n*TAU/6),side*.029),.025,.004,ink,V(PI/2,0,0))
  cylinder(parent,V(0,0,.033*side),.019,.009,steel3,V(PI/2,0,0))

func call_point(p,yaw=0.,scale3=1.):
 var i=call_points.size()
 var root=mobile(add(self,Node3D.new(),p))
 root.rotation.y=yaw
 root.scale=Vector3.ONE*scale3
 box(root,Vector3.ZERO,V(.178,.222,.063),brushed)
 box(root,V(0,0,.034),V(.158,.202,.011),ink)
 for n in 4:box(root,V(-.028,.051-.019*n,.041),V(.072,.009,.006),dark3)
 cylinder(root,V(0,-.045,.055),.031,.037,brass3,V(PI/2,0,0))
 var led=cylinder(root,V(.044,.045,.047),.013,.018,material("",Color("ffb849"),1,3.8),V(PI/2,0,0))
 call_points.append(led)
 var row=Casebook.FIXTURES[i]
 register("echo"+str(i),root,V(0,0,.06),row[0],row[1],2.42)

func case_props():
 # Admissions. The visitor's date of birth and the ward's admission number
 # are independent of bed assignment.
 lamp_at(V(-10,0,-22.55),true)
 counter_top(V(-9.7,0,-23.26),3.37)
 model("binder_notebook",V(-10.52,1.027,-23.22),.14)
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
  for h in 4:box(self,s+V(.27,.204+h*.426,0),V(.29,.32,1.04),dark3 if h%2 else desk_wood)
 # Hand over the call lead physically, at the end of each bed.
 page("rota",V(-7.38,5.035,-23.19),"تسليم المناوبة","Handover","نادر ناصر، ٤ آب، ملف ٨٦١. أرقام الأسرة على اللوح بحبر الفحص. أعيدوا النداء بالترتيب.","Nadir Nasser, 4 August, chart 861. Bed transfers marked in inspection ink on the chart. Test the cords in order.",[39])
 for j in 4:
  var foot=V(-6.43-1.955*j+.48,4,-17.01)
  cylinder(self,foot+V(0,.61,0),.017,1.22,brushed)
  box(self,foot+V(0,1.24,0),V(.188,.165,.086),steel3)
  var bulb=mobile(box(self,foot+V(0,1.246,.049),V(.134,.086,.016),material("",Color("ffb548"),1,2.02)))
  var grip=mobile(add(self,Node3D.new(),foot+V(0,.997,.08)))
  tube(grip,V(0,.265,0),Vector3.ZERO,.009,ivory3)
  ring(grip,Vector3.ZERO,.058,.015,maroon)
  register("pull"+str(j),grip,Vector3.ZERO,"اسحب حبل النداء  "+str(j+12),"Pull cord  "+str(j+12))
  pulls.append([grip,bulb])
 # Film sorting bench and records shelves.
 counter_top(V(-6.46,4,-25.99),2.73)
 field_item("reel",V(-6.58,5.067,-25.92),"بكرة العائلة","Family reel").rotation.x=-PI/2
 model("vintage_video_camera",V(-7.22,5.04,-26),.64,.77)
 for j in 3:
  for side in [-1,1]:
   for k in 4:
    var origin=V(-8.73+j*2.35,4.264+.448*k,-29.39+.474*side)
    for n in 7:
     if (n+j+k)%5==0:continue
     var center=origin+V(.171*(n-3),0,0)
     box(self,center,V(.154,.365,.282),[rail,dark3,maroon,desk_wood][(j+n+k)%4])
     box(self,center+V(0,.084,.144*side),V(.09,.097,.007),ivory3)
     box(self,center+V(0,.087,.15*side),V(.06,.018,.006),ink)
 lamp_at(V(11,4,-27.1),true,1.34)
 counter_top(V(10,4,-28.43),2.45)
 model("filmstrip_projector_8mm",V(9.58,5.029,-28.52),-.31,1.12)
 spool=mobile(add(self,Node3D.new(),V(9.56,5.48,-28.21)))
 make_reel(spool)
 register("projector",self,V(9.59,5.28,-28.26),"جهاز العرض","Use projector")
 var pos=V(10.7,5.13,-28.19)
 box(self,pos,V(.467,.22,.326),ink)
 cylinder(self,pos+V(0,.009,.17),.085,.06,brass3,V(PI/2,0,0))
 mark(self,pos+V(0,.01,.205),"+1","+1",.0014).shaded=false
 register("dial",self,pos+V(0,0,.2),"قدّم الصورة دقيقة","Advance film one minute")
 box(self,V(10,5.97,-32.84),V(4.79,2.21,.096),ink)
 box(self,V(10,5.97,-32.775),V(4.6,2.,.039),material("",Color("162223"),1,.58))
 projector_header=mark(self,V(10,6.71,-32.74),"","",.0032,Color("d2c7af"))
 projector_header.shaded=false
 negative=add(self,MeshInstance3D.new(),V(9.03,5.875,-32.74))
 negative.mesh=QuadMesh.new()
 negative.mesh.size=Vector2(1.76,1.237)
 negative.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 negative.material_override=ShaderMaterial.new()
 negative.material_override.shader=preload("res://art/film.gdshader")
 negative.material_override.set_shader_parameter("frame",preload("res://art/reel0.jpg"))
 projector_text=mark(self,V(11.04,5.86,-32.73),"","",.0031,Color("fee1bb"))
 projector_text.shaded=false
 for i in 12:
  box(self,V(7.96+i*.37,5.137,-32.745),V(.21,.084,.018),steel3)
 for i in 3:
  pos=V(8.52+1.54*i,4,-25.7)
  model("dining_chair_02",pos,PI)
  solid(self,V(.61,.96,.58),pos+V(0,.48,0))
 # Viewing and cold room
 var photo=V(-5.73,8.764,-17.165)
 box(self,photo-V(0,.021,.063),V(.354,.375,.115),dark3)
 light(photo+V(0,.61,.41),WARM,.54,1.8)
 page("witness",photo,"ظهر الصورة","Back of the photo","أمسك سامر بقميص نادر حتى باب العمليات. دخلت الممرضة وحدها. قيل له إن نادر كان وحيدًا. في الزجاج أرى يد أمّي تمسك بيده.","Samir held Nadir’s shirt all the way to surgery. They said his brother went in alone. In the reflection I see Mum holding his hand.",[116,30]).rotation=V(-.02,.0,-.071)
 for x in [-9.28,-3.18,4.27]:
  var p=V(x,9.022,-28.34)
  var id="lamp"+str([-9.28,-3.18,4.27].find(x))
  if x== -3.18:continue
  register(id,self,p,"مصباح التشريح","Theatre lamp")
  box(self,p,V(.24,.116,.067),ink)
  box(self,p+V(0,0,.042),V(.065,.092,.032),brass3)
 register("xray",self,V(6.56,9.94,-37.62),"تفحّص صورة الأشعة","Inspect X-ray",2.55)
 register("rock",self,V(-12,1.097,-12.1),"حرّك الكرسي","Rock the chair")
 register("clock",self,V(1.97,2.27,-9.173),"اقرأ الساعة","Read the clock")
 register("generator",self,V(-1.09,-3.21,-29.01),"افحص المولّد","Inspect generator")
 register("desk",self,V(-3.23,1.29,-18.96),"مصباح الاستقبال","Reception lamp")
 desk_lamps["desk"]=light(V(-3.17,1.51,-18.78),WARM,1.29,2.27)
 # Call lamps are fastened to each station, never billboarded.
 call_point(V(-11.92,-2.841,-19.67))
 valve_wheel=mobile(add(self,Node3D.new(),V(4.81,-2.55,-30.46)))
 tube(valve_wheel,V(0,0,-.192),Vector3.ZERO,.04,steel3)
 ring(valve_wheel,Vector3.ZERO,.226,.025,maroon)
 for j in 3:tube(valve_wheel,Vector3.ZERO,V(.22*cos(j*TAU/3),.22*sin(j*TAU/3),0),.017,maroon)
 call_point(valve_wheel.position+V(0,0,.043),0,.72)
 call_point(V(-8.26,1.12,-10.77),PI,.71)
 box(self,V(-9.7,1.55,-24.76),V(.422,.61,.211),steel3,true)
 for j in 5:box(self,V(-9.7,1.764-j*.026,-24.65),V(.289,.017,.024),ink)
 call_point(V(-9.7,1.458,-24.618))
 call_point(V(-8,5.111,-23.175),0,.54)
 call_point(V(-12.69,4.713,-12.23),1.25,.68)
 call_point(V(2.19,5.124,-30.41),0,.75)
 call_point(V(-8.58,8.85,-20.846))
 call_point(V(-3.18,9.023,-28.311),0,.6)
 # Standalone status display on the desk. No screen overlays in the room.
 var at=V(-4.84,1.25,-18.83)
 box(self,at,V(.78,.44,.28),ink)
 terminal=mark(self,at+V(0,.005,.146),"","",.00147,Color("aaf3de"))
 terminal.shaded=false
 register("terminal",self,at+V(0,0,.16),"سجلّ النداءات","Call log")
 flash_lamp=light(V(10,6.21,-31.44),WARM,0,4)

func restore_case(d):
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
 negative.visible=loaded
 if loaded:negative.material_override.set_shader_parameter("frame",load("res://art/reel%d.jpg"%minutes))
 projector_header.text=t("ملف ٨٦١     /     كاميرا الجناح","CHART 861   /   WARD CAMERA")
 if ready:
  projector_text.text=t("٠٣:١٧\nمفتاح العمليات","03:17\nTHEATRE KEY")
 elif loaded:
  projector_text.text=t("الصوت     03:17\nالصورة     03:%02d","AUDIO    03:17\nFILM       03:%02d")%(10+minutes)
 else:projector_text.text=t("لا توجد بكرة","NO REEL")
 flash_lamp.light_energy=2.3 if loaded else 0.
 for j in 4:
  pulls[j][1].visible=(j==0 and story.has("first_cord")) or (j in [0,2] and story.has("cord"))
 for k in desk_lamps:desk_lamps[k].light_energy=0. if story.get("off"+k,false) else 1.38
 for i in 3:table_lights[i].light_energy=0. if story.get("offlamp"+str(i),false) else 1.26
 valve_wheel.rotation.z=PI*.5 if story.has("answer1") else 0.
 if story.has("print"):projector_text.text=t("٠١  القبول  /  ٠٢  المشرحة","01  RECEPTION   /   02  MORTUARY")
 terminal.text=t("سامر  •  زائر","SAMIR   /   VISITOR") if story.has("amend") else night_clock()

func time_tick(dt):
 if state!="play" or loader.active:return
 if film_clock>0.:
  film_clock=maxf(0.,film_clock-dt)
  var frame=7+clampi(int((7.-film_clock)/1.8),0,2)
  if film_clock==0.:frame=7
  if frame!=negative.get_meta("last",7):
   negative.set_meta("last",frame)
   negative.material_override.set_shader_parameter("frame",load("res://art/reel%d.jpg"%frame))

func evidence_action(id):
 if not story.get("appeal",false):return false
 var lead=current_lead()
 if lead=="print" and id=="projector":
  if held_id()!="carbon":
   info("أحتاج نسخة الطلب تحت ضوء العدسة.","I need the petition copy under the lens.")
   return true
  story.print=true
  film_clock=7.
  create_tween().tween_property(spool,"rotation:z",spool.rotation.z+TAU,1.)
  audio("key",-11)
  refresh_case()
  info("خلف الختم رقمان. ٠١ للاستقبال و٠٢ للمشرحة.","Under the stamp, two numbers. 01 for Reception, 02 for Mortuary.",6.)
 elif lead=="pair" and id in ["tv0","tv1"]:
  if signal_for(0)!=0 or signal_for(1)!=1:tune(int(id.right(1)))
  if signal_for(0)!=0 or signal_for(1)!=1:return true
  story.pair=true
  audio("key",-8)
  refresh_case()
  info("يوجد سامران في الدقيقة نفسها. لابد أن أصحّح سجل الزوار.","Two Samirs in the same minute. I need to correct the visitor log.",6.)
 elif lead=="amend" and id=="terminal":
  if held_id()!="carbon":
   info("أين نسخة طلب أمّي؟","Where is Mum’s petition copy?")
   return true
  story.amend=true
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
 if id in ["projector","dial"]:
  audio("click",-14,false,1.16)
  if not story.has("mount"):
   if not story.has("reel"):info("البكرة على طاولة الفرز في الأرشيف.","The reel is on the sorting bench in Records.");return true
   if held_id()!="reel":info("اختر البكرة من الحقيبة أولًا.","Select the reel in your bag first.");return true
   bag.erase("reel")
   equip("torch")
   story.mount=true
   sequence_voice([85,86])
  elif story.has("sync"):film_clock=7.;one_audio("projection",[92,93])
  elif id=="dial":
   story.dial=(int(story.get("dial",0))+1)%10
   spool.rotation.z+=.47
  elif story.get("dial",0)==7:
   story.sync=true
   film_clock=7.
   sequence_voice([87,88,89,90])
   create_tween().tween_property(spool,"rotation:z",spool.rotation.z+TAU*3,5.)
  else:info("صوت المزلاج يسبق حركة اليد. قدّم الصورة بالقرص.","The click comes before the hand moves. Advance the picture with the dial.")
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
  "clock":info("ساعة الاستقبال    "+night_clock(),"Reception clock    "+night_clock())
  "generator":
   audio("Gate_Open",-20,false,.64)
   if story.has("power"):info("الضغط مستقر.","Pressure steady.")
   else:info("المصهر مفقود من لوحة الطوارئ.","The emergency board is missing a fuse.")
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
 var outage=story.has("bell") and not story.has("power")
 for unit in floor_lamps:
  unit[0].light_energy=0. if outage else unit[1]
  unit[2].visible=not outage
 for l in emergency:l.light_energy=2.3 if outage else .22

func ambience_tick(dt):
 if state=="intro":second_hand.rotation.z=-5.85-floor(timer)*TAU/60
 for i in lower_lights.size():lower_lights[i].light_energy=.87*reveal
 if state in ["door","play"]:
  for chair3 in gallery:
   chair3.rotation.y=lerp_angle(chair3.rotation.y,atan2(cam.position.x-chair3.position.x,cam.position.z-chair3.position.z),minf(1,dt*.63*reveal))
  for ch in curtains:
   ch[0].position.y=ch[1]+.085*sin(time*.61+ch[1])
   ch[0].rotation.y+=dt*.019
 var loud=state in ["menu","ending","credits"]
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
 time_tick(dt)
 performance_tick(dt)
 update_belt()
 meter_tick(dt)
 saved_mark.visible=state=="play" and time<mark_until and not voice.playing
 cctv_tick(dt)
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
 var phase=old+step_size/1.26
 walk_cycles[obj]=fmod(phase,2.75)
 pose(obj,"Walk",walk_cycles[obj])
 var skeleton=obj.find_children("*","Skeleton3D",true,false)[0]
 var idx=skeleton.find_bone("hip")
 if idx>=0:
  var h=skeleton.get_bone_pose_position(idx)
  h.z=0
  skeleton.set_bone_pose_position(idx,h)
 if floori(phase/.55)>floori(old/.55):step(obj.position)
 return false

func in_sight(pos):
 var to=pos-cam.position
 return to.normalized().dot(-cam.basis.z)>.17 and visible_to(cam.position,pos,[player.get_rid()])

func encounters(dt):
 var p=player.position
 if runner_time>=0:
  runner_time+=dt
  var route=[V(.36,-4,-21.03),V(.29,-4,-20.22),V(1.33,-4,-19.2),V(4.01,-4,-18.95),V(5.29,-4,-18.98),V(5.29,-4,-16.85),V(3.29,-4,-16.85)]
  var n=int(events.get("runpos",0))
  if n in [0,1] and absf(p.x-.32)<.56:route[n].x=-.31 if p.x>=0 else .44
  if runner_time>.41 and n<route.size():
   if stride_actor(runner,route[n],2.08,dt):events.runpos=n+1
  if n>=route.size():
   if not in_sight(runner.position+Vector3.UP*1.41):
    runner.visible=false
    runner_time=-1
    story.passed=true
   else:stride_actor(runner,V(3.08,-4,-16.36),1.85,dt)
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
  if doctor.position.distance_to(p)<1.32 and hold_alert>0:
   hold_alert=0.
   danger=.62
   audio("Breath_Scared",-15,false,.87,doctor.position+Vector3.UP)
 else:doctor.visible=false
 if story.has("warned") and p.y>6:
  var head=double_actor.position+V(0,1.46,0)
  var direction=head-cam.position
  var seen=in_sight(head)
  var lit=flashlight and direction.normalized().dot(-cam.basis.z)>.88 and seen
  double_actor.visible=true
  var d=double_actor.position.distance_to(p)
  if p.z< -21 and not lit and d>1.17:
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
  if not story.has("ghost") and p.z< -24.:
   hall_ghost.visible=true
   if in_sight(hall_ghost.position+Vector3.UP*1.52):echo_seen=true
   elif echo_seen:
    hall_ghost.visible=false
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

func mission_tick(dt):
 if closeup:
  paper_view.scale=Vector3.ONE*page_scale*tan(deg_to_rad(cam.fov*.5))/.727
  return
 move_parts(dt)
 seal_entrance()
 visions_tick(dt)
 if not stage and owns_light() and player.position.z< -4.11:
  state="door"
  events.clear()
  timer=0.
  door_from=cam.quaternion
  return
 encounters(dt)
 scare=maxf(danger,move_toward(scare,0.,dt*.6))
 find_target()

var signed_copy

func finish_start(branch=1):
 if branch!=0:save("before")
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
 moving.lid.rotation.z=lerpf(PI*.97,0.,u)
 if once("clasp",1.17):audio("shut",-10,false,.69)
 if s<1.78:
  cam.position=return_pos.lerp(V(5.83,9.52,-34.96),u)
  var gaze=Basis.looking_at((V(5.87,9.06,-35.42)-cam.position).normalized()).get_rotation_quaternion()
  cam.quaternion=door_from.slerp(gaze,u)
  cam.fov=lerpf(opt.fov,34.,u)
  veil.color=Color(0,0,0,smoothstep(1.34,1.77,s))
 else:
  if once("still",1.78):sequence_voice([106,107,108])
  reveal=.23
  var h=1.61-.48*smoothstep(2.,4.7,s)
  shot(V(0,h,4.14-.36*minf(4.,s-1.78)),V(0,1.36,-9),55)
  stranger.visible=true
  stranger.rotation.y=0
  pose(stranger,"Rest",fmod(s*.46,2.8))
  veil.color=Color(0,0,0,maxf(1.-smoothstep(1.78,2.39,s),smoothstep(6.41,7.36,s)))
  if s>7.38 and not voice.playing and queue.is_empty():events.get_or_add("fade",s)

func certified_copy(s):
 if s<4.2:
  var u=smoothstep(0.,2.2,s)
  cam.position=return_pos.lerp(V(2.42,1.42,-23.71),u)
  var aim=Basis.looking_at((V(2.5,1.41,-24.76)-cam.position).normalized()).get_rotation_quaternion()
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
  for j in 2:city_exit[j].position.x=(j*2-1)*(.631+open*1.25)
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
  panel([t("١   /   مناوبة أخرى","I    /    Another shift"),t("٢   /   النور في الممرّ","II    /    Hall light"),t("٣   /   نسخة طبق الأصل","III    /    Certified copy")][ending_id],.84)
  textlabel(menu,[t("قائمة الزوّار فارغة. على ورقة المناوبة توقيعك بخطّ طفل.","No visitors. Your signature on the rota, in a child’s handwriting."),t("تطلع الشمس. بقيت أمك عند السرير، وظلّ اسم أخيك غائباً عن السجلّ.","At dawn she is still beside you. Your brother’s name is still missing."),t("عند الصباح حملتما النسخة إلى السجلّ المدني. وللمرّة الأولى كُتب اسمه صحيحاً.","At dawn you took the copy to the registrar together. At last his name was right.")][ending_id],30,189,1220,85,21)
  textlabel(menu,t("النهايات المكتشفة","Endings found")+"     %d  /  3"%unlocked.size(),300,319,680,43,20,GOLD)
  if readfile("turn").size():btn(t("العودة إلى أول قرار","Return to first decision"),407,396,466,54,func():load_run(readfile("turn")))
  btn(t("إعادة المشهد الأخير","Replay last decision"),407,466,466,54,func():load_run(readfile("before")))
  btn(t("القائمة الرئيسية","Main menu"),407,536,466,54,main_menu)

func stock_shelf(at,s,kind):
 var z=at.z
 for k in 4:
  var y=at.y+[1.16,6.26,11.38,16.4][k]*s
  var x=at.x
  match (kind*3+k)%7:
   0:furnishing("plastic_container",V(x-.071,y,z),-.024,3.04*s,self,false)
   1:
    for j in 3:furnishing("medicoscopia_bottle2",V(x+.18*j-.25,y,z+.078),.5*j,.25-.02*j,self,false)
   2:furnishing("folded_clothes",V(x+.11,y,z),PI/2,1.51*s,self,false)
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
 furnishing("cardboard_box_01",V(-6.19,-4,-29.97)-Vector3(.66,0,0),.33,.68)
 furnishing("vintage_suitcase",V(-16.99,8,-19.58),.14,.55)
 furnishing("book_encyclopedia_set_01",V(-14.67,9.029,-19.64),-.06,.24,self,false)
 furnishing("folded_clothes",V(-9.24,5.02,-23.25),PI/2,.132,self,false)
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
  var left=V(-13.54,11.27-i*.18,-22.02)
  tube(self,left,left+V(22.84,0,0),.059,brushed)
  for j in 6:cylinder(self,left+V(1.34+j*3.51,0,0),.084,.18,steel3,V(0,0,PI/2))
 # Visitor seating along the lobby wall, admission tray and stationery.
 for j in 3:
  var pos=V(-5.3,0,-10.65-j*1.16)
  model("dining_chair_02",pos,PI/2)
  solid(self,V(.59,.9,.58),pos+V(0,.45,0))
 var desk=V(-4.22,1.023,-18.96)
 for i in 5:
  var p=desk+V(0,i*.063,0)
  box(self,p+V(0,.016,0),V(.402,.031,.296),steel3)
  for side in [-1,1]:box(self,p+V(.192*side,.036,0),V(.02,.068,.296),steel3)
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
 var stand=V(-8.1,-2.36,-16.46)
 light(stand+V(0,.4,.34),WARM,.91,2.64)
 for bed in 4:
  var p=V(-6.43-1.955*bed,4,-18.24)
  for s in ([-1,1] if bed==2 else []):
   box(self,p+V(.524*s,.62,.22),V(.042,.295,1.55),material("denim_fabric",Color("607775"),1.05))
  if bed==1:
   var pole3=p+V(.76,0,-.52)
   cylinder(self,pole3+V(0,1.064,0),.019,2.09,brushed)
   cylinder(self,pole3+V(0,.03,0),.194,.047,steel3)
   tube(self,pole3+V(-.16,2.09,0),pole3+V(.16,2.09,0),.02,brushed)
   box(self,pole3+V(-.12,1.86,0),V(.163,.342,.071),ivory3)
   tube(self,pole3+V(-.12,1.71,0),pole3+V(-.22,.84,.12),.007,brushed)
 # Transfer trolley parked against the north wall. Bank fronts are flush with the casing.
 box(self,V(-3.32,10.392,-36.792),V(7.31,.246,2.21),steel3)
 box(self,V(-3.32,10.616,-35.918),V(3.21,.43,.207),brushed)
 for j in 2:
  var x=-6.93+7.204*j
  box(self,V(x,9.254,-36.78),V(.144,2.45,2.2),steel3)
 furnishing("adjustable-hospital-bed",V(-10.23,8,-36.31),1.41,.93)
 for k in 22:
  var p=V(-5.12+.09*sin(k*.62)+rng.randf_range(-.27,.28),8.009+k*.00012,-34.17+k*.182)
  var drop=cylinder(self,p,.022+.071*absf(sin(k*.56)),.003,maroon,Vector3.ZERO,10)
  drop.scale.z=.678+rng.randf()*.65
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
var entrance_bolt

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
 tube(snapped,V(.183,.04,-.05),V(.397,.04,.021),.024,brushed)
 cylinder(snapped,V(.18,.041,-.05),.036,.068,brushed,V(.33,0,PI/2))
 entrance_bolt=mobile(box(self,V(.617,1.35,-9.207),V(.487,.067,.067),brushed))
 for n in 8:
  var shard=mobile(box(self,V(-3,9,-17.55),V(.024,.033,.03+.016*n),desk_wood))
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

func seal_entrance():
 if not story.has("entered") or story.has("sealed") or player.position.z> -10.97 or absf(player.position.y)>1.:return
 story.sealed=true
 var d=doors.start
 d.goal=0.
 d.turn=.94
 entrance_bolt.visible=true
 entrance_bolt.position.x=1.05
 create_tween().tween_property(entrance_bolt,"position:x",.617,.22).set_delay(.78)
 audio("slam",-15,false,.87,V(0,1.27,-9))
 save()

var valve_mount
var pressure_needle
var safe_front
var combination=[]
var erased_chart
var stain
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
 field_item("handle",V(-9.46,-2.935,-28.24),"عجلة صمام","Valve wheel")
 furnishing("folded_clothes",V(-10.64,-2.974,-28.3),.15,.202,self,false)
 furnishing("wicker_basket_01",V(-8.79,-2.973,-28.33),.2,.194,self,false)
 for j in 3:
  var washer=furnishing("dryer_machine" if j==2 else "clothes_washing_machine",V(-13.23,-4,-29.65+1.24*j),PI/2,1.52)
  register("wash"+str(j),washer,V(0,.69,.575),"جرّب النشّافة" if j==2 else "جرّب الغسالة","Try dryer" if j==2 else "Try washer")
 furnishing("electric_water_heater_big",V(-13.39,-2.81,-25.5),PI/2,1.84,self,false)
 furnishing("industrial_storage_cart",V(-12.72,-4,-23.53),.29,1.46)
 furnishing("hand_truck",V(-6.82,-4,-24.34),-PI/2,1.49)
 stock_shelf(V(-8.02,-4,-21.49),2.54/21.405,1)
 furnishing("steel_frame_shelves_01",V(-8.02,-4,-21.49),PI,2.54)
 furnishing("plastic_container",V(-9.57,-4,-21.84),-.12,.49)
 furnishing("trashbag",V(-10.43,-4,-21.88),0,.62)
 light(V(-11.56,-1.47,-23.72),COLD,1.24,4.67)
 var at=V(4.81,-2.55,-30.46)
 valve_mount=add(self,Node3D.new(),at)
 cylinder(valve_mount,Vector3.ZERO,.073,.29,brushed,V(PI/2,0,0))
 box(valve_mount,V(0,0,.159),V(.039,.039,.08),brass3)
 var face=at+V(0,.581,-.044)
 cylinder(self,face,.248,.082,brushed,V(PI/2,0,0))
 cylinder(self,face+V(0,0,.048),.216,.024,ivory3,V(PI/2,0,0))
 for j in 9:
  var angle=(j-4)*.46
  box(self,face+V(.173*sin(angle),.173*cos(angle),.064),V(.018,.056,.008),material("",Color("37a564"),1,.58) if j==4 else maroon).rotation.z=-angle
 pressure_needle=mobile(add(self,Node3D.new(),face+V(0,0,.077)))
 box(pressure_needle,V(0,.078,0),V(.014,.179,.008),ink)
 # Clue in the plaster, visible from the half landing. It dries out on use.
 stain=mobile(add(self,Node3D.new(),V(12.88,3.349,-20.873)))
 var blood=material("",Color("631914"),1,.16)
 var digits=mark(stain,V(0,0,.005),"4  1  7","4  1  7",.0067,Color("78201a"))
 digits.font=preload("res://art/Amiri.ttf")
 digits.rotation.z=.079
 for j in 11:
  var h=.056+.148*absf(sin(j*2.7))
  box(stain,V((j-5)*.064,-.09-h*.49,.002),V(.008,.002+h,.003),blood)
 light(V(12.87,3.79,-20.28),WARM,1.03,2.1)
 # No menu at the combination lock. Turn the separate wheels on the safe.
 var safe=add(self,Node3D.new(),V(-7.205,1.23,-24.39))
 box(safe,V(0,-.881,0),V(1.38,.694,.807),rail,true)
 for s in [-1,1]:
  box(safe,V(.654*s,.09,0),V(.077,1.226,.802),steel3,true)
  box(safe,V(0,.09+.575*s,0),V(1.29,.073,.822),steel3,true)
 box(safe,V(0,.09,-.348),V(1.34,1.16,.11),ink)
 safe_front=mobile(add(safe,Node3D.new(),V(-.61,.081,.41)))
 box(safe_front,V(.61,0,0),V(1.19,1.044,.078),brushed,true)
 for i in 3:
  var center=V(.223+i*.246,.076,.085)
  cylinder(safe_front,center,.114,.089,ink,V(PI/2,0,0))
  var digit=mark(safe_front,center+V(0,0,.048),"0","0",.0026)
  digit.shaded=false
  combination.append(digit)
  register("wheel"+str(i),safe_front,center+V(0,0,.066),"أدر القرص","Turn dial")
 tube(safe_front,V(1.,-.16,.13),V(1.,.181,.13),.04,brass3)
 for s in [-1,1]:tube(safe_front,V(1.,s*.16,.13),V(1.,s*.16,.026),.029,brass3)
 register("safe",safe_front,V(1.,0,.134),"اسحب المزلاج","Try latch")
 field_item("uv",V(0,-.407,.204),"مصباح بنفسجي","UV lamp",safe)
 light(V(-7.18,1.911,-23.37),WARM,1.69,2.88)
 # A chart whose original writing only fluoresces in violet light.
 box(self,V(-8.03,5.86,-23.84),V(2.42,.88,.062),ivory3)
 erased_chart=mark(self,V(-8.03,5.86,-23.802),"12   →   14","12   →   14",.0054,Color("ad82ff"))
 erased_chart.shaded=false
 register("chart",self,V(-8.03,5.86,-23.78),"افحص الحبر","Inspect ink",2.5)
 uv_beam=add(cam,SpotLight3D.new())
 uv_beam.light_color=Color("8952ff")
 uv_beam.spot_range=4.
 uv_beam.spot_angle=24
 uv_beam.light_energy=3.63
 uv_beam.light_cull_mask=128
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
 field_item("slide",V(11.225,9.047,-29.06),"لوح الأشعة","Negative")
 for j in 3:
  var pos=V(11.975+j*.818,9.069,-29.26)
  box(self,pos,V(.741,.099,.612),brushed)
  var tray3=mobile(box(self,pos+V(0,.052,0),V(.666,.017,.527),[maroon,rail,dark3][j]))
  trays.append(tray3)
  var label=[["المثبّت","Fixer"],["المُظهِّر","Developer"],["ماء","Water"]][j]
  plaque(pos+V(0,.348,-.603),0,label[0],label[1],.718)
  register("bath"+str(j),self,pos+V(0,.083,0),label[0],label[1])
 plaque(V(12.77,9.958,-29.857),0,"١  مُظهّر     ٢  ماء     ٣  مثبّت","1 Developer    2 Water    3 Fixer",3.42)
 light(V(12.81,10.26,-29.064),RED,1.27,2.52)
 var desk=V(16.942,8,-28.954)
 tray("labdrawer",desk+V(0,.861,0),1.12,.693,.288,"861")
 box(self,desk+V(0,.343,-.34),V(1.12,.686,.695),desk_wood,true)
 box(self,desk+V(0,1.049,-.34),V(1.16,.064,.754),brushed)
 field_item("seal",V(.264,-.041,-.303),"ختم الطبيب","Seal",drawers.labdrawer.n)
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
 sequence_voice(clips)

func sync_rooms():
 if not is_instance_valid(safe_front):return
 for i in 3:combination[i].text=str(int(story.get("wheel"+str(i),0)))
 safe_front.rotation.y=-1.42 if story.has("cipher") else 0.
 stain.visible=not story.has("cipher")
 valve_wheel.visible=story.has("fitted")
 pressure_needle.rotation.z=-.66*(2.-int(story.get("turns",0)))
 valve_wheel.rotation.z=PI*.5*int(story.get("turns",0))
 plate_light.visible=story.has("examined")
 pressed.visible=story.has("certified")
 entrance_bolt.visible=story.has("sealed")
 entrance_bolt.position.x=.617
 erased_chart.visible=story.has("violet") and not story.has("cord")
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
    sequence_voice([41,11])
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
  combination[int(id.right(1))].text=str(story[id])
  audio("click",-12,false,1.48)
 elif id=="safe":
  if [int(story.get("wheel0",0)),int(story.get("wheel1",0)),int(story.get("wheel2",0))]!=[4,1,7]:
   audio("latch",-14)
   return true
  story.cipher=true
  stain.visible=false
  create_tween().tween_property(safe_front,"rotation:y",-1.42,.49).set_trans(Tween.TRANS_SINE)
  audio("open",-16)
 elif id=="chart":
  if held_id()!="uv":
   info("سُحبت الورقة. بقي أثر الحبر.","Only a trace of ink remains.")
   return true
  story.violet=true
  erased_chart.visible=not story.has("cord")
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
 vision_id=-1
 vision_seen=false
 hallucination=0.
 last_fright=0.
 apparition.visible=false


func visions_tick(dt):
 hallucination=move_toward(hallucination,0.,dt*.49)
 last_fright=maxf(0.,last_fright-dt)
 if not stage or not story.has("entered"):return
 if vision_id<0:
  if last_fright>0:return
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
  pose(apparition.get_child(0 if apparition.get_child(0).visible else 1),"Rest",fmod(time,2.78))
 var seen=in_sight(p+Vector3.UP) or in_sight(p+Vector3.UP*1.5)
 if seen and not vision_seen:
  vision_seen=true
  hallucination=.81
  audio("Breath_Scared",-19,false,.76,p)
 if vision_seen and not seen or player.position.distance_to(p)>15. or absf(player.position.y-p.y)>2.12:
  if vision_seen:story["vision"+str(vision_id)]=true
  apparition.visible=false
  vision_id=-1
  vision_seen=false
  last_fright=3.
