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
var feed_view
var feed_cam
var channel_index=0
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
 var path="res://art/"+n+"/"+n+".gltf" if n not in ["mother","samir","sleep","doctor"] else "res://art/"+n+".gltf"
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
 sleeper=actor("sleep",V(-1.4,.927,HOME-3.037),0)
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
   var y=.756+.364*exp(-pow(abs(x)/.417,3.1))*(1.-.22*smoothstep(.45,1.66,z))-.38*smoothstep(.52,.67,abs(x))
   y+=.144*exp(-pow((z-1.295)/.185,2.))*exp(-pow(x/.29,2.))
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
  var amber=material("",WARM,1,2.2)
  for s in [-1,1]:
   var mark=box(seat,V(s*.075,.02,.69),V(.055,.014,.29),amber)
   mark.rotation.y=-s*.55
  var bulb=light(pos+Vector3.UP*1.73,WARM,0,3.6)
  bulbs.append(bulb)

 waiting_detail()
 var central=model("wheelchair_01",V(0,0,-2))
 central.name="Central"
 solid(self,V(.86,1.2,1.1),V(0,.6,-2))
 for k in 4:
  var strip=box(self,V(0,.009,-2)+Vector3.FORWARD.rotated(Vector3.UP,k*PI/2)*.82,V(1.68,.016,.035),material("",Color("ffe3ac"),1,.58))
  strip.rotation.y=k*PI/2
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

func _ready():
 rng.seed=317
 replay_test=args.has("test") and not OS.get_environment("LAST_AWAKE_QA").is_empty()
 var saved=readfile("config")
 for key in opt:
  if saved.has(key):opt[key]=int(saved[key])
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

func readfile(slot):
 var path="user://"+("II24-" if slot=="config" else "II11-")+slot+".json"
 if FileAccess.file_exists(path):
  var d=JSON.parse_string(FileAccess.get_file_as_string(path))
  if d is Dictionary:return d
 return {}

func writefile(slot,d):
 if replay_test:return
 var f=FileAccess.open("user://"+("II24-" if slot=="config" else "II11-")+slot+".json",FileAccess.WRITE)
 if f:
  f.store_string(JSON.stringify(d))
  f.close()

func apply_settings(window=false):
 if window and not replay_test:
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
 add_child(ui)
 add(ui,hud)

 add(ui,post)
 post.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 post.mouse_filter=Control.MOUSE_FILTER_IGNORE
 post.material=ShaderMaterial.new()
 var shader=Shader.new()
 shader.code="""shader_type canvas_item;
 uniform sampler2D scene : hint_screen_texture, filter_linear_mipmap, repeat_disable;
 uniform float grain=1.;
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
 float l=dot(c,vec3(.2126,.7152,.0722));
 vec3 shadows=mix(vec3(.74,1.015,1.08),vec3(.85,.96,1.09),interior);
 vec3 highs=mix(vec3(1.05,1.01,.92),vec3(1.05,1.01,.93),interior);
 c*=mix(shadows,highs,smoothstep(.01,.5,l));
 c=(c*.92+vec3(l)*.08)*(1.-edge*.72)+vec3(.005,.009,.011);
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
 dot=textlabel(ui,"•",625,337,30,46,16)
 objective=textlabel(ui,"",40,24,1200,48,17,Color("d4d1c5"),2)
 notice=textlabel(ui,"",40,112,1200,55,21,GOLD)
 subtitles=textlabel(ui,"",20,591,1240,56,24)
 subtitles.add_theme_constant_override("outline_size",6)
 prompt.add_theme_constant_override("outline_size",5)
 add(ui,menu)
 get_viewport().size_changed.connect(layout)
 layout()

func layout():
 var dims=get_viewport().get_visible_rect().size
 var offset=(dims-Vector2(1280,720))*.5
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
 panel("",.12)
 for i in 55:
  rect(menu,719+i*10,-300,10,1400,Color(.008,.024,.032,i*.015))
 rect(menu,775,78,2,552,Color("be9560"))
 var brand=add(menu,TextureRect.new())
 brand.texture=load("res://art/emblem.svg")
 brand.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 place(brand,954,58,66,66)
 textlabel(menu,t("آخر من ينام     /     جناح ١٤","WARD 14"),804,213,358,37,18,GOLD)
 textlabel(menu,"v1.1.0",950,691,200,25,13,Color("98acaf"))
 textlabel(menu,"03   :   17",60,617,143,41,20,GOLD)
 rect(menu,67,667,164,1,GOLD)
 textlabel(menu,t("كاميرا   ٠١     •     انتظار","CAM 01    /    STANDBY"),38,666,231,31,14,Color("92b3b0"))
 var title=textlabel(menu,"LastAwake -",780,125,350,95,64,Color("f7ead4"),1,true)
 title.text_direction=Control.TEXT_DIRECTION_LTR
 textlabel(menu,"II",1108,125,78,95,68,Color("ff3a34"),1,true)
 rect(menu,862,263,245,1,GOLD)
 var saved=readfile("auto")
 var labels=[t("متابعة","Continue"),t("لعبة جديدة","New game"),t("ملفات الحفظ","Load game"),t("الإعدادات","Settings"),t("خروج","Exit")]
 var actions=[func():start_run(saved),func():start_run(),func():slots(false),func():settings(0),func():get_tree().quit()]
 for i in 5:
  if not i and not saved.size():continue
  btn(labels[i],812,288+54*i,344,46,actions[i],i==int(not saved.size()))
 btn(t("English","العربية"),991,584,165,45,toggle_language)
 btn(t("المساهمون","Credits"),812,584,165,45,credits)
 textlabel(menu,t("استخدم سمّاعات الرأس لتحديد اتجاه الصوت","Headphones recommended"),735,657,498,40,15,Color("97a9a9"))

func credits():
 state="credits"
 panel(t("المساهمون والحقوق","Acknowledgements"),.92)
 var scroll=add(menu,ScrollContainer.new())
 place(scroll,180,158,920,392)
 var copy=textlabel(scroll,"",0,0,877,390,16,Color("dcd6c8"),0)
 copy.custom_minimum_size.x=877
 copy.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 for file in ["ATTRIBUTION","ARABIC-VOICE","GODOT","GODOT-COPYRIGHT","CMU","OFL","AMIRI"]:
  copy.text+=FileAccess.get_file_as_string("res://licenses/"+file+".txt")+"\n"
 btn(t("عودة","Back"),480,591,320,51,main_menu)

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
 if prev=="play":btn(t("حفظ","Save"),445,248,390,50,func():slots(true))
 btn(t("تحميل","Load"),445,312,390,50,func():slots(false))
 btn(t("الإعدادات","Settings"),445,376,390,50,func():settings(0))
 btn(t("القائمة الرئيسية","Main menu"),445,440,390,50,main_menu)
 textlabel(menu,t("حركة  WASD     •     ركض  Shift     •     تفاعل  E     •     مصباح  F     •     تلميح  H","WASD   Move     •     Shift   Run     •     E   Interact     •     F   Light     •     H   Hint"),40,579,1200,56,19,GOLD)

func resume():
 state=prev
 menu.visible=false
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func slots(saving):
 if state!="slots":settings_origin=state
 state="slots"
 panel(t("حفظ التقدّم","Save progress") if saving else t("ملفات الحفظ","Load game"))
 for i in 4:
  if not i and saving:continue
  var slot="auto" if not i else "slot"+str(i)
  var d=readfile(slot)
  var name=t("تلقائي","Automatic") if not i else t("ملف ","Slot ")+str(i)
  var desc="   ·   "+d.date+"    /    "+str(int(d.stage)+1) if d.size() else t("    —    فارغ","    —    Empty")
  var b=btn(name+desc,322,175+i*80,636,62,func():
   if saving:
    save(slot)
    pause_menu()
   else:start_run(d))
  b.disabled=not saving and not d.size()
 btn(t("عودة","Back"),477,553,326,52,back)

func back():
 if state=="settings":
  writefile("config",opt)
  apply_settings(true)
 if state in ["inventory","feed"]:
  close_feed()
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
 for i in 6:
  btn([t("العرض","Display"),t("الرسوم","Graphics"),t("الصوت","Sound"),t("اللعب","Game"),t("الأداء","Performance"),t("الميكروفون","Microphone")][i],103+i*180,132,174,48,settings.bind(i),tab==i)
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
 hint_time=length

func _exit_tree():
 stop_mic()
 for child in get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D:
   child.stop()
   child.stream=null

func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and state=="play" and not replay_test:pause_menu()

func _physics_process(dt):
 if state!="play" or closeup or pry_id!="":return
 var move=Vector3.ZERO
 if Input.is_physical_key_pressed(KEY_W):move.z-=1
 if Input.is_physical_key_pressed(KEY_S):move.z+=1
 if Input.is_physical_key_pressed(KEY_A):move.x-=1
 if Input.is_physical_key_pressed(KEY_D):move.x+=1
 if stamina<=.05:exhausted=true
 if stamina>1.3:exhausted=false
 crouch_want=Input.is_physical_key_pressed(KEY_CTRL) or Input.is_physical_key_pressed(KEY_C)
 var sprint=not crouch_want and Input.is_physical_key_pressed(KEY_SHIFT) and not exhausted and move.length()>0
 stamina=clampf(stamina+dt*(-1 if sprint else .49),0,4)
 var fall_speed=player.velocity.y
 player.velocity=move.normalized().rotated(Vector3.UP,facing)*(4.15 if sprint else 1.28 if crouch_want else 2.45)
 player.velocity.y=-.23 if player.is_on_floor() else maxf(-16.,fall_speed-9.81*dt)
 player.move_and_slide()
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
  bend(rig,"r-elbow",V(-.115-.025*sin(s*1.41),0,0))
  bend(rig,"l-elbow",V(-.092,0,0))
 else:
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
 var title=state=="menu" or (state in ["slots","settings"] and settings_origin=="menu")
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

 var fps=state in ["play","door"]
 var active_mask=1 if in_house else 0
 if not in_house:active_mask=2 if title else 130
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
 spot.visible=fps and flashlight and owns_light()
 spot.light_energy=1.92 if not closeup else .24

 fill.visible=fps
 hand_tick(dt)
 if closeup or pry_id!="":hand.visible=false
 post.material.set_shader_parameter("fear",minf(.86,scare+flash_fx) if opt.shake else 0.0)
 for r in letter:r.visible=active and state!="play"
 notice.visible=state=="play" and hint_time>0 and not closeup
 prompt.visible=state=="play" and pry_id==""
 if closeup:prompt.text=t("E    إعادة الورقة","E    Put away");prompt.position=Vector2(12.,get_viewport().get_visible_rect().size.y*.52);prompt.size.x=251
 else:prompt.position=(get_viewport().get_visible_rect().size-Vector2(1280,720))*.5+Vector2(240,406);prompt.size.x=800
 dot.visible=state=="play" and not closeup and pry_id==""
 objective.visible=state in ["play","intro"]
 objective.text=t("تخطّي     Space","Skip     Space") if state=="intro" else task()
 subtitles.visible=active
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
  bend(rig,"head",V(.2,-.12,0))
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
 if once("shut",span+4.14):audio("open",-12,false,.7)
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

func cart(obj,i):
 solid(obj,V(1.08,1.13,.685),V(0,.565,0))
 for y in [.228,.623,1.013]:
  box(obj,V(0,y,0),V(1.11,.044,.689),brushed)
  for k in [-1,1]:box(obj,V(0,y+.045,k*.341),V(1.11,.089,.027),steel3)
 for k in [-1,1]:
  for j in [-1,1]:
   var b=V(.51*k,.09,.309*j)
   tube(obj,b,b+V(0,1.08,0),.024,brushed)
   ring(obj,b,.063,.021,dark3)
  tube(obj,V(.51*k,1.15,-.31),V(.51*k,1.15,.31),.019,brushed)
 model("metal_toolbox",V(.033,.668,0),0,.74,obj)
 for k in 5:
  var h=.167+.084*sin(k*.82)
  var loc=V(-.385+k*.137,1.04,-.136)
  cylinder(obj,loc+Vector3.UP*h*.5,.047,h,brass3 if k%2 else ivory3)
  cylinder(obj,loc+Vector3.UP*(h+.018),.038,.036,maroon)
 model("binder_notebook",V(.247,1.043,.125),.43,.816,obj)

func night_site():
 exterior=add(self,Node3D.new())
 var shade=ShaderMaterial.new()
 shade.shader=load("res://art/block.gdshader")
 var night=material("",Color("20364e"),1,.44)
 var warm=material("",Color("ffb678"),1,2.1)
 var ice=material("",Color("8daec5"),1,.57)
 var aviation=material("",Color("fe332b"),1,1.44)
 var empty=material("",Color("142127"),1,.18)
 var road=material("concrete_floor_damaged_01",Color("3d5664"),6,.038)
 var gen=RandomNumberGenerator.new()
 gen.seed=1299
 for j in 4:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,j*PI/2)
  var axis=dir.cross(Vector3.UP)
  var dist=[88,90,93,62][j]
  var skyline=V(0,0,-28)+dir*dist
  box(exterior,skyline+V(0,18,0),edge_size(dir,192,60,2),night)
  for b in 12:
   var p=skyline+axis*(b*13-72)-dir*gen.randf_range(8,21)
   var h=gen.randf_range(12,33)
   var w=gen.randf_range(7.81,13.)
   box(exterior,p+V(0,h*.5-7,0),edge_size(dir,w,h,7),shade)
   box(exterior,p+V(0,h-7,0),edge_size(dir,w+.47,.56,7.63),empty)
   if b%2==0:
    var tank=p+V(0,h-5.22,0)
    cylinder(exterior,tank,1.15,3.54,empty)
    cylinder(exterior,tank+V(0,1.82,0),1.25,.25,steel3)
    tube(exterior,tank+axis*2,tank+axis*2+V(0,5,0),.071,empty)
    cylinder(exterior,tank+axis*2+V(0,5,0),.145,.24,aviation)
 box(exterior,V(0,-6.81,-18),V(190,.42,157),road)
 for s in [-1,1]:
  for j in 7:
   var p=V(s*(63 if s<0 else 56),-6.49,-57+j*9)
   pole(p,s,warm)
   box(exterior,p+V(-s*2,.021,1),V(.2,.064,3),ice)
   box(exterior,p+V(s*3,.02,3),V(2.34,1.41,4.52),empty)
   box(exterior,p+V(s*3,1.02,3),V(2.21,.81,2.89),night)
   for a in [-1,1]:box(exterior,p+V(s*3+.73*a,.467,5.29),V(.355,.18,.033),aviation)
 for x in [-36,-19,-9,12,22,44]:
  for z in [1,-61]:
   pole(V(x,-6.56,z),1 if z==1 else -1,warm)
 for i in 2:
  var p=V(-27,-6.51,-18-i*28)
  box(exterior,p+V(0,3.4,0),V(5.1,6.8,9.1),shade)
  box(exterior,p+V(0,6.89,0),V(5.63,.37,9.6),empty)
  cylinder(exterior,p+V(.74,9.14,0),1.23,4.51,empty)
  cylinder(exterior,p+V(.74,11.44,0),1.31,.21,aviation)
  pole(p+V(-1.5,0,6),-1,warm)
 for n in exterior.get_children():
  if n is MeshInstance3D:n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func pole(p,side,warm):
 var start=p+V(0,6.01,0)
 var end=start+V(.87*side,.42,0)
 tube(exterior,p,start,.088,steel3)
 tube(exterior,start,end,.047,steel3)
 box(exterior,end,V(.716,.22,.38),steel3)
 box(exterior,end-V(0,.134,0),V(.589,.07,.29),warm)
 light(end-V(0,.48,0),WARM,2.89,8.48)

func conceal_orderly(obj):
 var mesh=obj.find_children("*","MeshInstance3D",true,false)[0]
 for i in mesh.mesh.get_surface_count():
  var clone=mesh.get_active_material(i).duplicate()
  clone.albedo_color=Color("4b625d") if i==1 else Color("8c9487")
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

func camera_screen(k):
 close_feed()
 channel_index=k
 state="feed"
 panel(t("جهاز المراقبة   /   بث مباشر","Surveillance   /   Live"),.97)
 if k==2:
  textlabel(menu,t("انقطع الكابل   •   03:10","SEVERED CABLE    •    03:10"),220,270,840,103,30,RED)
 else:
  feed_view=add(self,SubViewport.new())
  feed_view.size=Vector2i(832,416)
  feed_view.world_3d=get_viewport().world_3d
  feed_view.render_target_update_mode=SubViewport.UPDATE_ONCE
  feed_cam=add(feed_view,Camera3D.new(),feeds[k])
  feed_cam.current=true
  feed_cam.fov=42
  feed_cam.cull_mask=128
  feed_cam.look_at([V(0,.8,-17),V(-3,9,-29)][k])
  var screen=add(menu,TextureRect.new())
  screen.texture=feed_view.get_texture()
  screen.modulate=Color(.74,1,.87)
  place(screen,224,132,832,416)
  textlabel(menu,"REC   ●    0"+str(k+1),254,143,156,46,16,Color("d8d0b1"),0)
  for h in 100:rect(menu,224,134+4*h,832,1,Color(0,0,0,.12))
 for j in 3:btn("CAM   0"+str(j+1),218+j*209,585,195,55,camera_screen.bind(j),j==k)
 btn(t("رجوع","Back"),851,585,200,55,func():
  close_feed()
  back())
 scene_origin=V(999,999,999)

func close_feed():
 if is_instance_valid(feed_view):
  feed_view.queue_free()
  feed_view=null
  scene_origin=V(999,999,999)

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
 if is_instance_valid(feed_view):center=feed_cam.position
 if vis_age<.26 and center.distance_to(scene_origin)<2.35:return
 vis_age=0.
 scene_origin=center
 var budget=[0,0,3,5][opt.shadow]
 var dist=[24.,40.,65.][opt.draw]
 var ranked=[]
 for light3 in local_lights:
  var d=light3.global_position.distance_to(center)
  var on=d<minf(dist,26.) and (abs(light3.global_position.y-center.y)<4.0 or light3.global_position.x>7) and (light3.position.z>25)==(center.z>25)
  light3.visible=on
  if on and budget and light3 in lights and d<16:ranked.append([d,light3])
 ranked.sort_custom(func(a,b):return a[0]<b[0])
 var selected=[]
 for i in mini(budget,ranked.size()):selected.append(ranked[i][1])
 for light3 in lights:light3.shadow_enabled=light3 in selected
 for item in world_items:
  var delta=item.position.distance_squared_to(center)
  var show=delta<dist*dist and absf(item.position.y-center.y)<5.3
  if item.visible!=show:item.visible=show

func performance_tick(dt):
 frame_count+=1
 if state!="play" or replay_test:
  if state!="feed":frame_count=0;ratio_time=0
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
 box(p,Vector3.ZERO,V(w,.36,.045),placard)
 box(p,V(-w*.5+.052,0,.026),V(.05,.33,.012),brass3)
 mark(p,V(.024,0,.026),ar,en,minf(.0026,w/(maxi(ar.length(),en.length())*37.)))
 for sign_side in [-1,1]:
  cylinder(p,V(sign_side*(w*.5-.06),.122,.027),.014,.012,brushed,V(PI/2,0,0))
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
  lever(leaf,1.307,side,brushed)
  box(leaf,V(.73,.204,.063*side),V(1.36,.338,.022),brushed)
  box(leaf,V(.73,1.88,.063*side),V(.93,.432,.031),steel3)
  box(leaf,V(.73,1.88,.083*side),V(.864,.367,.017),placard)
  mark(leaf,V(.73,1.88,.094*side),ar,en,.00185,ivory_color(),0 if side>0 else PI)
 box(root,V(0,2.607,0),V(1.67,.126,.31),steel3)
 box(leaf,V(.73,1.279,0),V(1.45,2.54,.114),mat)
 for y in [.34,1.24,2.28]:cylinder(leaf,V(0,y,0),.035,.152,brass3)
 connect_door(id,leaf)
 plaque(p+V(0,2.91,0)+V(0,0,.143).rotated(Vector3.UP,yaw),yaw,ar,en)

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
  var num=["B","G","1","2"][j+1]
  slab(6,8,-21,-13,y,tile,false)
  partition(y,-21,6,14,plaster)
  partition(y,-13,6,14,plaster)
  partition(y,14,-21,-13,plaster,-17,true,j>=0)
  partition(y,6,-21,-19.94,plaster,null,true)
  partition(y,6,-14.06,-13,plaster,null,true)
  var msg=[["الأمن  ·  الكهرباء","Security  /  Power"],["الاستقبال  ·  الخروج","Reception  /  Exit"],["المرضى  ·  الأرشيف","Ward  /  Records"],["المشرحة","Mortuary"]][j+1]
  plaque(V(7.13,y+1.79,-13.15),PI,num+"   "+msg[0],num+"   "+msg[1],2.08)
  plaque(V(7.13,y+1.79,-20.85),0,num+"   "+msg[0],num+"   "+msg[1],2.08)
  var captions=[["B    الأمن","B    SECURITY"],["G    الأرضي","G    LOBBY"],["1    الأرشيف","1    RECORDS"],["2    المشرحة","2    MORTUARY"]]
  for d in [-1,1]:
   if j+d< -1 or j+d>2:continue
   var c=captions[j+d+1]
   var post=V(8.06,y+1.43,-17+d*.61)
   plaque(post,-PI/2,("↑ " if d>0 else "↓ ")+c[0],("↑ " if d>0 else "↓ ")+c[1],1.18)
   cylinder(self,post-V(0,.7,0),.025,1.4,steel3)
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
   plaque(V(10,y+2.57,-13.142),PI,num+"    →    "+["G","1","2"][j+1],num+"    →    "+["G","1","2"][j+1])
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
 partition(0,-6,-25,-20,plaster,null,true)
 partition(0,-6,-20,-9,plaster,-15,true)
 door("lounge",V(-6,0,-15),PI/2,"الزوار","Visitors")
 slab(-14,-6,-20,-10,0,material("herringbone_parquet",Color("806654"),2.64))
 partition(0,-14,-20,-10,plaster2,-15,true,true)
 for z in [-10,-20]:partition(0,z,-14,-6,plaster2)
 door("exit",V(0,0,-25),0,"خروج","Exit")
 slab(-3,3,-33,-25,0,tile)
 for x in [-3,3]:partition(0,x,-33,-25,plaster,null,true)
 partition(0,-33,-3,3,plaster,0,false,true)
 lamp_at(V(0,0,-29),true)
 lamp_at(V(-9,0,-15),true)
 lamp_at(V(-2,0,-13),true)
 lamp_at(V(-2,0,-20))
 lamp_at(V(4,0,-18))
 plaque(V(5.87,1.93,-11.01),-PI/2,"الدرج   ←","STAIRS    ←")
 plaque(V(-1.6,2.44,-24.86),0,"الاستقبال","RECEPTION")
 # B / service level
 slab(-6,6,-21,-13,-4,tile)
 partition(-4,-13,-6,6,tile)
 partition(-4,-6,-21,-13,tile,-17,true)
 door("security",V(-6,-4,-17),PI/2,"الأمن","Security")
 slab(-13,-6,-21,-13,-4,material("dirty_carpet",Color("6b625a"),1.7))
 partition(-4,-13,-21,-13,tile,null,true)
 for z in [-21,-13]:partition(-4,z,-13,-6,tile)
 partition(-4,-21,-6,6,tile,0)
 door("plant",V(0,-4,-21),0,"الكهرباء","Power")
 slab(-6,6,-31,-21,-4,tile)
 for x in [-6,6]:partition(-4,x,-31,-21,tile,null,true)
 partition(-4,-31,-6,6,tile)
 partition(-4,-2.62,-30,-24,tile,null,true)
 partition(-4,-24,-6,-4.73,tile)
 lamp_at(V(-10,-4,-17),true)
 lamp_at(V(0,-4,-17))
 lamp_at(V(2,-4,-26))
 for p in [V(-5,-1.62,-20.71),V(3,-1.54,-30.65),V(-10,-1.64,-20.71),V(4,2.32,-24.68)]:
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
 for x in [-10,6]:partition(4,x,-33,-24,plaster,null,true)
 partition(4,-33,-10,6,plaster,-3,false,true)
 for v in [V(-9,4,-15),V(-7,4,-22),V(1,4,-14),V(1,4,-22),V(2,4,-29),V(-7,4,-29)]:lamp_at(v,v.z< -21)
 # 2 / observation and autopsy hall
 slab(-3,6,-21,-13,8,bone)
 partition(8,-13,-3,6,rail,1,false,true)
 partition(8,-3,-21,-13,rail,-17,true)
 door("observe",V(-3,8,-17),PI/2,"المراقبة","Viewing")
 slab(-11,-3,-21,-13,8,tile)
 partition(8,-11,-21,-13,plaster,null,true)
 partition(8,-13,-11,-3,plaster)
 partition(8,-21,-14,-3,bone,-7,false,true)
 partition(8,-21,-3,10,bone,1)
 door("mortuary",V(1,8,-21),0,"المشرحة","Mortuary")
 slab(-14,10,-38,-21,8,material("dirty_tiles",Color("98a5a1"),2.66))
 partition(8,-14,-38,-21,bone,-28,true,true)
 partition(8,10,-38,-21,bone,-32,true,true)
 partition(8,-38,-14,10,bone)
 for v in [V(-7,8,-17),V(1,8,-17),V(-8,8,-34),V(-2,8,-35),V(6,8,-33),V(-8,8,-26),V(0,8,-26),V(6,8,-25)]:lamp_at(v,false,3.54)
 stairs_directory()
 equip_building()
 building_detail()
 night_site()
 courtyard()
 group_solids(total,get_child_count())
 for j in range(total,get_child_count()):
  var n=get_child(j)
  if n is VisualInstance3D:n.layers=128
  if n is Node3D and n.scene_file_path!="" and n not in [runner,doctor,double_actor,hall_ghost]:world_items.append(n)
  for mesh in n.find_children("*","VisualInstance3D",true,false):mesh.layers=128
 for l in local_lights:
  l.layers=255
  l.light_cull_mask=1 if l.position.z>25 else 254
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

func stairs_directory():
 for level in [-4,0,4,8]:
  var pos=V(5.84,level+2.35,-17)
  var board=add(self,Node3D.new(),pos)
  board.rotation.y=-PI/2
  box(board,V(0,.35,0),V(6.7,.53,.105),placard)
  var i=int(level/4)+1
  var ar=["الأمن والكهرباء","الاستقبال","عنبر ١٤ والأرشيف","المشرحة"][i]
  var en=["SECURITY & POWER","RECEPTION","WARD 14 & RECORDS","MORTUARY"][i]
  mark(board,V(0,.34,.058),ar,en,.00345)
  for side in [-1,1]:
   if i+side not in range(4):continue
   var num=["B","G","1","2"][i+side]
   var way="↑ " if side==1 else "↓ "
   mark(board,V(side*2.15,.34,.058),way+num,way+num,.004,GOLD)

func courtyard():
 var facade=material("worn_plaster_wall",Color("516071"),3,.16)
 var glass=material("",Color("152330"),1,.24)
 var glow=material("",Color("fbca84"),1,1.21)
 var gen=RandomNumberGenerator.new()
 gen.seed=1761
 for x in [-34,32]:
  var dir=signf(-x)
  for n in 3:
   var z=-42+n*15
   var levels=4+gen.randi_range(0,4)
   box(exterior,V(x,1.62*levels-1,z),V(8,3.24*levels+2,13),facade)
   for i in levels:
    var base=V(x+dir*4.04,3.24*i,z)
    box(exterior,base,V(.64,.196,13.41),steel3)
    for j in range(-2,3):
     var p=base+V(.086*dir,1.61,j*2.48)
     box(exterior,p,V(.14,1.65,1.68),glow if gen.randf()<.17 else glass)
     box(exterior,p+V(.08*dir,0,0),V(.13,1.72,.083),steel3)
     box(exterior,p+V(0,-.84,0),V(.5,.086,1.89),brushed)
   box(exterior,V(x,levels*3.24+.56,z),V(3,1.12,3.58),steel3)
   tube(exterior,V(x,levels*3.24,z),V(x,levels*3.24+4,z),.053,steel3)
  for z in [-37,-23,-10]:pole(V(x*.58,-1.25,z),dir,glow)
 box(exterior,V(0,-1.46,-34),V(80,.23,50),tile)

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
 if records.has(id):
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
 light(p+V(0,2.16,0),COLD,1.26,3.25)
 for k in 11:cylinder(unit,V(.4+.15*sin(k*2),1.059+k*.0003,.126*cos(k)),.052+.035*sin(k),.004,maroon)
 contact(p,3.4,1.96)

func equip_building():
 catalog["carbon"]=["نسخة الطلب","Petition copy"]
 records["carbon"]=["أطلب تصحيح اسم المتوفى إلى نادر ناصر. سامر زائر. القرار: مرفوض.","Change the name of the deceased to Nadir Nasser. Samir was a visitor. Petition denied.",[76,77,78]]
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
 page("log",V(-2.48,1.03,-18.79),"سجل المناوبة","Shift report","٠٣:١٧  انقطاع متكرر. مصهر الطوارئ في درج الأمن ٢ بالقبو. العتلة على طاولة المولّد.","03:17   Power failure. Spare fuse in security drawer 2 downstairs. Pry bar on generator bench.",[8])
 model("vintage_telephone_wall_clock",V(2.5,1.38,-24.76),0,1.35)
 register("phone",self,V(2.5,1.44,-24.53),"سماعة الهاتف","Use telephone")
 plaque(V(2.5,2.3,-24.85),0,"تحويلة ١٤","EXTENSION 14")
 for j in 3:
  var p=V(-7.74-2.14*j,0,-18.83)
  model("modern_arm_chair_01",p)
  solid(self,V(1.05,.94,.88),p+Vector3.UP*.48)
 model("Rockingchair_01",V(-12,0,-12.1),2.38)
 model("vintage_grandfather_clock_01",V(-8.26,0,-10.51),PI)
 counter_top(V(-10,0,-15),2.24)
 page("letter",V(-10,1.031,-15),"رسالة لم تُرسل","Unsent letter","كانوا يطفئون نور الممر بعد الزيارة. كنت أجلس تحت النافذة كي يعرف أنني ما زلت هنا. أمّك.","They switched off the hall light after visiting hours. I sat under his window so he knew I was still here. Mum.",[118,119])
 # Security desk, fuse holder, switch and generator.
 counter_top(V(-9.57,-4,-20.07),3.64)
 for j in 3:
  var at=V(-10.56+j*.91,-2.62,-20.11)
  box(self,at,V(.839,.67,.39),ink)
  box(self,at+V(0,0,.201),V(.72,.511,.021),material("",Color("315b63") if j!=2 else Color("100f0f"),1,1.5))
  for n in 12:box(self,at+V(0,.219-n*.04,.216),V(.713,.005,.009),ink)
 register("feeds",self,V(-9.57,-2.6,-19.86),"عرض الكاميرات","View cameras")
 feeds=[V(4.79,3.18,-11),V(8.82,11.28,-22.87)]
 for v in feeds:model("security_camera_01",v,1.02)
 var cabinet=V(-8.1,-4,-16.)
 for j in 3:tray("drawer"+str(j),cabinet+V(0,.216+j*.342,0),.92,.68,.323,str(j+1))
 solid(self,V(1.,1.117,.68),cabinet+V(0,.556,-.355))
 box(self,cabinet+V(0,1.093,-.328),V(1.014,.06,.765),brushed)
 box(self,V(-8.1,-2.732,-16.46),V(1.04,.335,.12),desk_wood)
 plaque(V(-8.1,-2.732,-16.366),0,"الاحتياطي","SPARES",1.01)
 model("vintage_radio_transceiver",V(-11,-2.965,-20.1),0,.46)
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
 plaque(V(2.97,-1.34,-30.84),0,"لوحة الطوارئ","EMERGENCY POWER")
 # Children's ward. One pair of beds is marked with transposed names.
 for j in 4:
  var p=V(-6.43-1.955*j,4,-18.19)
  model("old_bed_frame",p,0,1.17)
  box(self,p+V(0,.64,0),V(1.07,.22,2.22),ivory3)
  box(self,p+V(0,.825,-.77),V(.79,.146,.4),ivory3)
  box(self,p+V(0,.781,.321),V(1.086,.096,1.53),material("denim_fabric",Color("658387"),1.12))
  solid(self,V(1.13,.822,2.29),p+V(0,.411,0))
  contact(p,1.73,3.22)
  plaque(p+V(0,1.764,-1.667),0,str(12+j),str(12+j),.734)
  if j==2:
   field_item("band",p+V(0,.867,.871),"سوار نادر","Nadir’s wristband")
   light(p+V(0,1.62,.45),WARM,1.02,2.8)
 model("wheelchair_01",V(-13.1,4,-12),1.28)
 counter_top(V(-7.65,4,-12.2),2.62)
 field_item("recording",V(-7.2,5.052,-12.09),"مسجّل الممرّضة","nurse recorder")
 model("binder_notebook",V(-8.28,5.03,-12.23))
 counter_top(V(-7,4,-23.32),3.75)
 model("vintage_electric_kettle",V(-8,5.024,-23.34))
 field_item("cup",V(-6.67,5.082,-23.14),"كوب قهوة","coffee mug")
 for k in 2:model("dining_chair_02",V(-8.4+k*1.57,4,-20.67),PI)
 for j in 3:
  var p=V(-8.73+j*2.35,4,-29.72)
  for d in [0,1]:
   model("wooden_bookshelf_worn",p+V(0,0,d*.66),PI*d)
  solid(self,V(1.69,2.23,1.31),p+V(0,1.113,.32))
 counter_top(V(1,4,-30.42),3.4)
 model("desk_lamp_arm_01",V(2.19,5.024,-30.61))
 page("file",V(.95,5.033,-30.12),"أمر النقل","Transfer order","نادر ناصر. السوار ١٤. نُقل من السرير ١٤ إلى البراد ١٤. مفتاح سجلّ الوفيات مع متعلقاته. احتفظ بنسخة من طلب الأم.","Nadir Nasser. Band 14. Bed 14 to cold drawer 14. Registry key with personal effects. Keep a copy of the mother’s petition.",[76,77,78])
 barricade()
 # Mortuary with real sliding trays and washable workstations.
 for j in 4:model("dining_chair_02",V(-9.66+1.31*j,8,-17.5),PI)
 for i in 12:
  var number=10+i
  var p=V(-6.27+(i%6)*1.177,8.675+floori(i/6.)*.923,-35.77)
  tray("cold"+str(number),p,1.135,2.032,.883,str(number),true)
 solid(self,V(7.14,2.6,2.066),V(-3.32,9.3,-36.935))
 plaque(V(-3.32,10.56,-35.814),0,"حفظ الجثامين","COLD STORAGE",3.17)
 for x in [-9.28,-3.18,4.27]:
  theatre(V(x,8,-28.87))
  cart(add(self,Node3D.new(),V(x+1.35,8,-30.12)),0)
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
 if slot=="auto":
  save_age=0.
  mark_until=time+1.4
  saved_mark.text=t("تم الحفظ","Saved")
 var x=player.position
 if slot=="before" or (x.z< -25. and absf(x.y)<1. and story.has("named")):x.z=-23.75
 var opened={}
 for id in doors:opened[id]=[doors[id].goal,doors[id].swing]
 var ext={}
 for id in drawers:ext[id]=drawers[id].want
 writefile(slot,{"version":4,"story":story,"bag":bag,"selected":held_id(),"x":x.x,"y":x.y,"z":x.z,"stage":stage,"facing":facing,"pitch":pitch,"flash":flashlight,"doors":opened,"drawers":ext,"date":Time.get_datetime_string_from_system(false,true)})

func start_run(d={}):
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
  b.goal=stored[0]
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
 state="play" if not d.is_empty() else "intro"
 runner.visible=not story.has("passed") and doors.plant.goal==0
 if doors.plant.goal>0:story.passed=true
 runner.position=V(.25,-4,-23.71)
 double_actor.position=V(-.12,8,-33.16)
 doctor.position=V(2,4,-12)
 patrol=0
 actor_target=doctor.position
 air_time=18.
 danger_clock=0.
 refresh_items()
 refresh_power()
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func wake():
 state="play"
 silence()
 events.clear()
 timer=0
 reveal=0
 veil.color=Color.BLACK
 say(3)
 info("تحرّك WASD     •     تفاعل E     •     المصباح F     •     الحقيبة Tab","WASD   Move     •     E   Interact     •     F   Light     •     Tab   Bag",6)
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
  var tile_ui=add(bag_ui,Control.new())
  tile_ui.position=Vector2(i*135,0)
  rect(tile_ui,0,0,132,39,Color("061014bd"))
  var bar=rect(tile_ui,0,37,132,2,Color("edc14c"))
  var title=textlabel(tile_ui,"",1,0,130,38,14,Color("dddcd7"))
  belt.append([tile_ui,bar,title])

func update_belt():
 var dims=get_viewport().get_visible_rect().size
 place(objective,dims.x-644,15,623,55)
 place(action_stripe,dims.x-4,24,4,36)
 action_stripe.visible=state=="play"
 bag_ui.visible=state=="play" and bag.size()>0
 if not bag_ui.visible:return
 var center=bag.find(held_id())
 var count=mini(5,bag.size())
 var start=clampi(center-2,0,bag.size()-count)
 bag_ui.position=Vector2((dims.x-count*135)*.5,dims.y-55)
 for i in 5:
  var slot=belt[i]
  slot[0].visible=i<count
  if i>=count:continue
  var id=bag[start+i]
  slot[1].visible=start+i==center
  slot[2].text=t(catalog[id][0],catalog[id][1])
  slot[2].modulate=GOLD if slot[1].visible else Color("a3b2b5")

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
 for i in bag.size():
  var id=bag[i]
  btn(t(catalog[id][0],catalog[id][1]),144+(i%3)*335,150+floori(i/3.)*71,318,59,func():
   back()
   equip(id)
   if id in records:read_page(id)
   if id=="recording":play_recording(),id==held_id())
 textlabel(menu,t("عجلة الفأرة للتبديل   •   R لقراءة الورقة أو سماع المسجّل","Wheel to switch   •   R to read or replay"),150,550,980,53,18,GOLD)
 btn(t("عودة","Back"),458,621,364,55,back)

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
 if not records[id][2].is_empty():
  silence()
  sequence_voice(records[id][2])

func play_recording():
 silence()
 sequence_voice([74,75,92,93,94,95])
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
 if key==KEY_ESCAPE:
  if state=="menu":return
  if state in ["done","credits"]:main_menu()
  elif state in ["play","intro","door","ending"]:pause_menu()
  elif state=="choice":prev="play";resume()
  else:back()
  return
 if state=="inventory" and key==KEY_TAB:back();return
 if state=="intro" and key==KEY_SPACE:wake();return
 if state!="play" or pry_id!="":return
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
 elif key==KEY_F5:save("slot3");info("حُفظ في الملف الثالث","Saved to slot 3")
 elif wheel:shift_bag(wheel)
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
 var held=Input.is_physical_key_pressed(KEY_E) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or pry_started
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
  "start":return "" if stage else "torch"
  "security":return "" if story.has("bell") else "bell"
  "plant":return "" if "badge" in bag else "badge"
  "archive":return "" if freed(0) and freed(1) else "crowbar"
  "ward":return "" if story.has("power") else "power"
  "mortuary":return "" if story.has("file") and story.has("band") else "file"
  "exit":return "" if story.has("named") else "register"
 return ""

func locked(id):
 var msg={
  "torch":["التقط المصباح قرب الكرسي المكسور.","Find the torch by the broken chair."],
  "bell":["اضغط جرس الاستقبال في الأرضي أولاً.","Ring the reception bell on G first."],
  "badge":["خذ البطاقة من الدرج ٢ في الأمن.","Take the badge from security drawer 2."],
  "crowbar":["انزع المسامير الأربعة بالعتلة من غرفة الكهرباء.","Use the pry bar from Power on all four nails."],
  "power":["أعد الكهرباء من القبو.","Restore power in the basement."],
  "file":["أحضر أمر النقل من الأرشيف وسوار السرير ١٤ بالطابق الأول.","Bring the transfer order and bed 14 wristband from floor 1."],
  "register":["أكمل سجلّ الوفيات في المشرحة.","Finish the register in the mortuary."]}
 var k=msg[id]
 info("مقفل. "+k[0],"Locked. "+k[1],5)
 audio("click",-16,false,.65)

func visible_to(a,b,exclude=[]):
 var query=PhysicsRayQueryParameters3D.create(a,b,1,exclude)
 var hit=get_world_3d().direct_space_state.intersect_ray(query)
 return hit.is_empty() or hit.position.distance_to(b)<.151

func usable(id):
 if id=="torch":return not owns_light()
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
 if focus=="register" and story.has("unsealed"):
  if not story.has("matched"):title=t("طابق السوار","Compare wristband")
  elif not story.has("copy"):title=t("راجع طلب الأم","Review the petition")
  else:title=t("حدّد اسم المريض","Identify the patient")
 if focus in doors:
  if doors[focus].goal>0:title=t("أغلق الباب","Close door")
  elif required_key(focus)!="":title=t("مقفل","Locked")
 if focus in drawers and drawers[focus].want>0:title=t("أغلق الدرج","Close drawer")
 if focus in drawers:title+="   "+(focus.trim_prefix("cold") if focus.begins_with("cold") else str(int(focus.right(1))+1))
 if focus.begins_with("nail"):title=t("اضغط باستمرار لانتزاع المسمار","Hold to pry out this nail")
 prompt.text="[ E ]   "+title

func swing(id):
 var d=doors[id]
 if d.turn>0:return
 if id=="plant" and runner_time>=0 and runner_time<2.8:return
 var req=required_key(id)
 if req!="":locked(req);return
 if d.goal==0:
  var pivot=d.leaf.get_parent()
  d.swing=1. if pivot.to_local(player.position).z>d.leaf.position.z else -1.
  d.goal=1.
 else:d.goal=0.
 d.turn=.94
 audio("open",-15,false,1.1,d.leaf.global_position)
 if id=="plant" and not story.has("passed"):
  runner_time=0.
  runner.visible=true
 if id=="start" and not story.has("entered"):story.entered=true;say(6)
 if id=="mortuary" and not story.has("warned"):story.warned=true;say(10)
 save()

func move_parts(dt):
 for id in doors:
  var d=doors[id]
  if d.turn<=0:continue
  var u=.94-d.turn
  pull_handle(d.leaf,smoothstep(0,.18,u)*(1.-smoothstep(.72,.93,u)))
  if u>.134:
   var delta=d.leaf.to_local(player.position)
   if d.goal==0 and delta.x>-.14 and delta.x<1.78 and abs(delta.z)<.4 and abs(delta.y)<1.9:
    d.goal=1.
   d.phase=move_toward(d.phase,d.goal,dt*1.41)
   d.leaf.rotation.y=smoothstep(.0,1.,d.phase)*1.52*d.swing
  d.turn=maxf(0,d.turn-dt)
  if d.turn<=0 and absf(d.phase-d.goal)>.01:d.turn=.11
  if d.turn<=0:
   d.phase=d.goal
   d.leaf.rotation.y=d.phase*1.52*d.swing
   pull_handle(d.leaf,0.)
   if d.goal==0:audio("click",-16,false,.7,d.leaf.global_position)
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
 if id=="" or cooldown>0 or not usable(id) or pry_id!="":return
 cooldown=.27
 if id in doors:swing(id);return
 if id in drawers:
  var d=drawers[id]
  d.want=1.-d.want
  if d.want>0. and d.n.global_position.distance_to(player.position)<2.06:info("ارجع خطوة ليفتح الدرج بالكامل.","Step back to let the drawer slide out.",2.2)
  audio("Gate_Open",-18,false,1.28,d.n.global_position)
  if id=="cold14" and not story.has("cold"):story.cold=true;say(67)
  return
 if id.begins_with("nail"):
  if not "crowbar" in bag:locked("crowbar");return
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
    say(36)
  "feeds":camera_screen(0)
  "insert":
   if not "fuse" in bag:info("خذ المصهر من الدرج ٢ بمكتب الأمن.","Take the fuse from security drawer 2.");return
   if held_id()!="fuse":info("اختر المصهر بعجلة الفأرة أو من الحقيبة أولاً.","Equip the fuse with Tab or the wheel first.");return
   story.insert=true
   bag.erase("fuse")
   equip("torch")
   relay.visible=true
   audio("click",-10)
  "switch":
   if not story.has("insert"):info("ركّب المصهر في الفتحة الفارغة يسار القاطع.","Fit the fuse in the empty holder on the left.");return
   story.power=true
   create_tween().tween_property(moving["switch"],"rotation:x",2.68,.37).set_trans(Tween.TRANS_SINE)
   refresh_power()
   say(24)
   audio("Gate_Open",-11,false,.71)
  "phone":
   if not story.has("power"):info("الهاتف مفصول عن التيار.","No power to the telephone.");return
   if story.has("call"):say(13 if story.call==1 else 63);return
   choose("call")
  "register":
   if not "key" in bag:info("المفتاح مع متعلقات نادر في البراد ١٤.","The key is in cold drawer 14 with Nadir’s things.");return
   if not "band" in bag:locked("file");return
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
  "named":[["سجلّ الوفيات   /   ١٤","Death register   /   14"],["أصحح الاسم إلى نادر ناصر","Correct it to Nadir Nasser"],["أترك اسم سامر كما هو","Leave Samir’s name"],["السوار يحمل حرف ن، وأمر النقل باسم نادر. من كان المريض؟","The band reads N. The transfer order names Nadir. Who was the patient?"]]}
 var line=rows[id]
 panel(t(line[0][0],line[0][1]),.78)
 rect(menu,231,173,818,261,Color("d8caab"))
 var txt=textlabel(menu,t(line[3][0],line[3][1]),269,200,742,182,23,Color("232329"))
 txt.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 txt.remove_theme_color_override("font_shadow_color")
 for i in [1,2]:btn(t(line[i][0],line[i][1]),215+437*(i-1),493,415,65,resolve_choice.bind(id,i))

func resolve_choice(id,i):
 story[id]=i
 prev="play"
 resume()
 if id=="call":sequence_voice([13,42,62] if i==1 else [63])
 if id=="copy":
  say(79 if i==1 else 80)
  if i==1:
   bag.append("carbon")
   equip("carbon")
 if id=="named":sequence_voice([99,100,101] if i==1 else [64])
 save()

func task():
 if not owns_light():return t("خذ المصباح عن الأرض قرب الكرسي المكسور","Pick up the flashlight beside the broken chair")
 if not stage:return t("اقترب من الباب المضيء في آخر القاعة","Approach the lit door across the hall")
 if not story.has("entered"):return t("افتح الباب بنفسك بمفتاح التفاعل","Open the door with E")
 if not story.has("bell"):return t("الأرضي  •  اضغط الجرس النحاسي على مكتب الاستقبال","G  •  Ring the brass bell at reception")
 if not story.has("badge") or not story.has("fuse"):return t("القبو  •  افتح درج الأمن ٢ وخذ البطاقة والمصهر","B  •  Open security drawer 2. Take both badge and fuse")
 if not story.has("power"):
  if not story.has("insert"):return t("القبو  •  جهّز المصهر وركّبه في لوحة غرفة الكهرباء","B  •  Equip the fuse. Fit it into the panel inside Power")
  return t("القبو  •  اسحب القاطع الأحمر بجانب المصهر","B  •  Pull the red switch next to the fuse")
 if not story.has("crowbar"):return t("القبو  •  خذ العتلة الحمراء من طاولة المولّد","B  •  Pick up the red pry bar on the generator workbench")
 if not story.has("call") and not story.has("band") and not story.has("file"):return t("الأرضي  •  ارفع سماعة الهاتف بجوار باب الخروج","G  •  Pick up the wall phone beside the exit")
 if not story.has("band"):return t("الأول  •  خذ السوار من طرف السرير ١٤ في العنبر","1  •  Take the wristband at the foot of bed 14")
 if not story.has("recording") and not story.has("file"):return t("الأول  •  خذ المسجّل من الطاولة مقابل الأسرّة","1  •  Take the recorder from the desk opposite the beds")
 if not freed(0) or not freed(1):
  var count=0
  for i in 4:count+=int(story.has("nail"+str(i)))
  return t("الأول  •  جهّز العتلة وانزع مسامير باب الأرشيف","1  •  Equip the pry bar and pull the archive nails")+"   %d / 4"%count
 if not story.has("file"):return t("الأول  •  خذ أمر النقل من مكتب الأرشيف","1  •  Take the transfer order on the archive desk")
 if not story.has("key"):return t("الثاني  •  افتح البراد ١٤ بالمشرحة وخذ المفتاح","2  •  Pull out cold drawer 14. Take the key inside")
 if not story.has("unsealed"):return t("الثاني  •  جهّز المفتاح وافتح السجل على يمين البرادات","2  •  Equip the key and unlock the register to the right of the drawers")
 if not story.has("matched"):return t("الثاني  •  جهّز سوار نادر وطابقه مع السجل المفتوح","2  •  Select Nadir’s band and match it to the open register")
 if not story.has("named"):return t("الثاني  •  راجع الطلب وسجّل اسم المريض في السجل","2  •  Review the petition and enter the patient’s name in the register")
 return t("الأرضي  •  افتح باب الخروج بجانب هاتف الاستقبال واعبره","G  •  Open the exit beside reception’s phone and walk through")

func direction_hint():
 var y=player.position.y
 var goal=0
 if story.has("bell") and (not story.has("power") or not story.has("crowbar")):goal=-1
 elif (story.has("call") or story.has("band") or story.has("file")) and not story.has("named"):goal=1 if not story.has("file") or not story.has("band") else 2
 if absf(goal*4-y)>1.3:
  var up=goal*4>y
  info("الدرج مقابل الأبواب الخضراء. اتبع سهم "+("الصعود ↑" if up else "النزول ↓")+" حتى "+["B","G","1","2"][goal+1],"Use the stairwell. Follow "+("↑ UP" if up else "↓ DOWN")+" to "+["B","G","1","2"][goal+1],6)
 elif goal==-1:info("مكتب الأمن مقابل الدرج. الخزانة وسطه. الكهرباء خلف الباب بجوار الضوء الأحمر.","Security faces the stairs. The cabinet is in the middle. Power is beside the red lamp.",6)
 elif goal==1:info("العنبر مقابل الدرج. الأرشيف عند نهاية الرواق خلف لوحين. بدّل الأدوات بعجلة الفأرة.","Ward opposite the stairs. Records behind two boards at the corridor end. Wheel selects tools.",6)
 elif goal==2:info("البراد ١٤ في الصف السفلي. قف جانبًا ليسحب الدرج بالكامل ثم انظر داخله.","14 is on the bottom row. Step back to let it slide out, then look down.",6)
 else:info(task(),task(),6)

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
 performance_tick(dt)
 update_belt()
 meter_tick(dt)
 saved_mark.visible=state=="play" and time<mark_until and not voice.playing
 if state=="feed" and is_instance_valid(feed_view) and frame_count%5==0:feed_view.render_target_update_mode=SubViewport.UPDATE_ONCE
 if state=="play":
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
 if not stage and owns_light() and player.position.z< -4.11:
  state="door"
  events.clear()
  timer=0.
  door_from=cam.quaternion
  return
 encounters(dt)
 scare=maxf(danger,move_toward(scare,0.,dt*.6))
 find_target()
 if player.position.z< -26.32 and absf(player.position.x)<2.9 and absf(player.position.y)<.64 and story.has("named"):
  finish_start()

func finish_start():
 # Keep a playable checkpoint immediately inside the threshold.

 save("before")
 clear_action()
 events.clear()
 ending_id=0 if story.named==2 else (2 if story.get("copy")==1 and story.get("call")==1 else 1)
 state="ending"
 timer=0.
 silence()
 stop_mic()
 door_from=cam.quaternion
 return_pos=cam.position

func ending():
 var s=timer
 var dawn_end=ending_id>0
 if s<4.6:
  var goal=V(0,1.58,-32.8)
  cam.position=return_pos
  cam.quaternion=door_from.slerp(Basis.looking_at((goal-return_pos).normalized()).get_rotation_quaternion(),smoothstep(0,1.18,s))
  cam.fov=lerpf(opt.fov,45.,smoothstep(.42,3.8,s))
  if once("foot",.73):audio("step2",-12,false,.84,V(-.32,0,-28.76))
  if once("other",1.24):audio("step4",-11,false,.91,V(.32,0,-30.01))
  veil.color=Color(.012,.017,.021,smoothstep(2.07,4.22,s))
 elif dawn_end:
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
  if once("morning",5.91):sequence_voice([102,103,104,105] if ending_id==2 else [109,110,111,112])
 else:
  shot(V(0,1.56,10.9-.14*(s-4.6)),V(0,1.58,-9),63)
  reveal=0
  if once("still",5.81):sequence_voice([106,107,108])
 if s>=4.6:
  if s>(16.5 if dawn_end else 12.35) and not voice.playing and queue.is_empty() and not events.has("fade"):events.fade=s
  veil.color=Color(0,0,0,maxf(1.-smoothstep(4.7,6.14,s),smoothstep(0.,1.61,s-events.get("fade",s))))
 if events.has("fade") and s-events.fade>1.85:
  state="done"
  var unlocked=readfile("endings")
  unlocked[str(ending_id)]=true
  writefile("endings",unlocked)
  panel([t("١   /   مناوبة أخرى","I    /    Another shift"),t("٢   /   النور في الممرّ","II    /    Hall light"),t("٣   /   نسخة طبق الأصل","III    /    Certified copy")][ending_id],.84)
  textlabel(menu,[t("قائمة الزوّار فارغة. على ورقة المناوبة توقيعك بخطّ طفل.","No visitors. Your signature on the rota, in a child’s handwriting."),t("تطلع الشمس. بقيت أمك عند السرير، وظلّ اسم أخيك غائباً عن السجلّ.","At dawn she is still beside you. Your brother’s name is still missing."),t("عند الصباح حملتما النسخة إلى السجلّ المدني. وللمرّة الأولى كُتب اسمه صحيحاً.","At dawn you took the copy to the registrar together. At last his name was right.")][ending_id],30,189,1220,85,21)
  textlabel(menu,t("النهايات المكتشفة","Endings found")+"     %d  /  3"%unlocked.size(),300,319,680,43,20,GOLD)
  if readfile("turn").size():btn(t("العودة إلى أول قرار","Return to first decision"),407,396,466,54,func():start_run(readfile("turn")))
  btn(t("قبل الباب الأخير","Before the last door"),407,466,466,54,func():start_run(readfile("before")))
  btn(t("القائمة الرئيسية","Main menu"),407,536,466,54,main_menu)

func building_detail():
 # Suspended direction boards, ceiling hangers and data conduits.
 for level in [-4,0,4,8]:
  for side in [-1,1]:
   tube(self,V(5.84,level+2.96,-17+side*2.84),V(5.84,level+3.67,-17+side*2.84),.024,steel3)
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
 model("wall_clock",V(0,2.38,-9.173),PI,1.48)
 for j in 4:
  model("cardboard_box_01",V(4.56+(j%2)*.73,-3.976,-28.3+.64*floori(j/2.)),.24*j)
 solid(self,V(1.52,.62,1.58),V(4.9,-3.69,-28.02))
 for p in [V(-9.24,4,-25.5),V(4.84,4,-31.23),V(-12.72,8,-35.28),V(8.97,8,-24.76)]:
  model("steel_frame_shelves_01",p,0,.108)
  solid(self,V(1.2,1.74,.56),p+Vector3.UP*.87)
  for k in 2:model("cardboard_box_01",p+V(k*.49-.24,.024,.52),.06*k,.76)
 var stand=V(-8.1,-2.36,-16.46)
 light(stand+V(0,.4,.34),WARM,.91,2.64)
 for bed in 4:
  var p=V(-6.43-1.955*bed,4,-18.24)
  for s in [-1,1]:
   box(self,p+V(.524*s,.62,.22),V(.042,.295,1.55),material("denim_fabric",Color("607775"),1.05))
  if bed%2==1:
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
 var stretcher=add(self,Node3D.new(),V(-10.23,8,-36.31))
 box(stretcher,V(0,.87,0),V(2.21,.11,.84),brushed)
 box(stretcher,V(0,.957,0),V(2.13,.098,.78),dark3)
 solid(stretcher,V(2.24,1.02,.86),V(0,.51,0))
 for j in [-1,1]:
  for k in [-1,1]:
   tube(stretcher,V(.923*k,.866,.36*j),V(-.88*k,.148,.36*j),.032,brushed)
   ring(stretcher,V(.88*k,.104,.36*j),.085,.024,dark3)
 for k in 22:
  var p=V(-5.12+.09*sin(k*.62)+rng.randf_range(-.27,.28),8.009+k*.00012,-34.17+k*.182)
  var drop=cylinder(self,p,.022+.071*absf(sin(k*.56)),.003,maroon,Vector3.ZERO,10)
  drop.scale.z=.678+rng.randf()*.65
 # The figure exits into the dogleg of a service corridor, never fading out in view.
 partition(-4,-17.82,2.35,4.52,tile)
 partition(-4,2.35,-17.82,-15.86,tile,null,true)
