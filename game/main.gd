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
var spins=[1,3,2]
var grid=0
var tapes=false
var sequence=[]
var preview_sound
var chair=false
var seals=[false,false]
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
var code=""
var return_pos=Vector3.ZERO
var rng=RandomNumberGenerator.new()
var mats={}
var texmats=[]
var items={}
var env=Environment.new()
var cam=Camera3D.new()
var player=CharacterBody3D.new()
var spot=SpotLight3D.new()
var fill=OmniLight3D.new()
var lights=[]
var portals=[]
var blocks=[]
var seats=[]
var barriers=[]
var bulbs=[]
var dust=[]
var signs=[]
var home_door
var son
var mom
var sleeper
var stranger
var hunter
var rocking
var counter
var dawn
var stage_lamp
var roomtone
var air
var voice
var machine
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
var chase_start=0.0
var walking=false
var crouch=0.
var crouch_want=false
var replay_test=false
var args=OS.get_cmdline_user_args()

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
  if center==-30.5:
   stair_port(side,width,center,depth,height,wall,wainscot)
   continue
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
  box(pivot,V(1.21,1.12,dir*.178),V(.27,.042,.065),brass)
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
   var y=1.135-.215*pow(abs(x)/.63,2.7)-.14*smoothstep(.53,.64,abs(x))
   y+=.128*smoothstep(1.45,1.88,z)*(1-smoothstep(1.92,2.04,z))
   y+=.013*sin(30*x+z*4)+.007*cos(44*x-7*z)+.011*sin(z*17+x*6)
   if i<4:y+=.033*sin(i*.88)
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

func interactable(id,pos,a,b):
 items[id]=[pos,a,b]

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
  barriers.append(solid(self,V(.68,1.17,.68),pos+Vector3.UP*.585))
  var amber=material("",WARM,1,2.2)
  for s in [-1,1]:
   var mark=box(seat,V(s*.075,.02,.69),V(.055,.014,.29),amber)
   mark.rotation.y=-s*.55
  var bulb=light(pos+Vector3.UP*1.73,WARM,0,3.6)
  bulbs.append(bulb)
  interactable("seat"+str(i),pos+Vector3.UP*.84,"تدوير المقعد","Turn chair")
  sign3(V(0,1.11,-.332),"0"+str(i+1),"0"+str(i+1),PI,.0027,GOLD,seat)
 waiting_detail()
 var central=model("wheelchair_01",V(0,0,-2))
 central.name="Central"
 barriers.append(solid(self,V(.86,1.2,1.1),V(0,.6,-2)))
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
 for i in 60:
  var pos=V(rng.randf_range(-8,8),.008,rng.randf_range(-7,12))
  box(self,pos,V(.21,.006,.29),material("grey_plaster",Color("baad93"),.35)).rotation.y=i*2.1
 for x in [-8.78,8.78]:
  for h in [4.1,4.35,4.67]:
   box(self,V(x,h,2.43),V(.15,.14,22.9),steel)
 model("vintage_telephone_wall_clock",V(-1.45,1.37,-8.8),0,1.25)
 interactable("memo",V(-1.5,1.63,-8.73),"قراءة سجل المناوبة","Read shift notes")
 sign3(V(-1.5,2.12,-8.77),"المناوبة  ٠٣","SHIFT   03",0,.0036)
 sign3(V(0,3.52,-8.8),"الانتظار","WAITING",0,.006)
 interactable("exit0",V(0,1.44,-8.83),"فحص الباب","Inspect door")

func ward():
 secrets()
 var steel=material("rusty_metal_02",Color("68665d"),1.4)
 var wall=material("worn_plaster_wall",Color("95a9a0"),2.3)
 architecture(10,-16,14,4.1,wall,material("dirty_tiles",Color("939c97"),3))
 doorway(-23,10,4.1)
 sign3(V(0,3.52,-22.79),"جناح اضطرابات النوم","SLEEP UNIT",0,.0048)
 for x in [-3.6,3.6]:
  for z in [-10.84,-16,-20]:
   if x>0 and z==-16:continue
   hospital_linen(x,z)
   model("old_bed_frame",V(x,0,z),-sign(x)*PI/2)
   box(self,V(x,.5,z),V(1.93,.19,.84),material("denim_fabric",Color("bcbcb5")))
   box(self,V(x+sign(x)*.63,.65,z),V(.45,.14,.65),material("grey_plaster",Color.WHITE))
   bed_box(x,z)
   model("industrial_wall_lamp",V(sign(x)*4.84,2.13,z),-sign(x)*PI/2)
   light(V(x,2.14,z),Color("a0d4b8"),1.24,4.1)
 model("painted_wooden_table",V(2.42,0,-16),PI/2)
 solid(self,V(1.18,1,2.5),V(2.42,.5,-16))
 model("vintage_radio_transceiver",V(2.5,1.119,-16.53),-PI/2,1.4)
 model("portable_cassette_player",V(2.24,1.1,-15.58),-PI/2,2)
 model("desk_lamp_arm_01",V(2.7,1.05,-15.08),-1.1)
 light(V(2.22,1.65,-15.32),WARM,1.45,4.7,true)
 interactable("tape",V(2.25,1.21,-15.73),"مسجّل المريض","Patient recorder")
 sign3(V(1.81,1.51,-15.94),"شريط  ٧","TAPE   7",-PI/2,.0033)
 model("drawer_cabinet",V(-1.97,0,-22.49))
 solid(self,V(1.2,1.9,.7),V(-1.97,.95,-22.5))
 box(self,V(-1.97,1.37,-22.17),V(.84,.9,.13),steel)
 for i in 9:
  targets_lit.append(box(self,V(-2.17+i%3*.2,1.58-floor(i/3.0)*.2,-22.075),V(.115,.12,.08),material("",RED,1,1.1)))
 light(V(-2,1.83,-21.79),RED,.64,2.5)
 interactable("fuse",V(-1.97,1.4,-22.03),"لوحة التيار","Breaker panel")
 counter=sign3(V(-4.78,2.22,-16),"— —   — —","— —   — —",PI/2,.008,RED)
 box(self,V(-4.815,2.24,-16),V(.09,.65,2.02),steel)
 interactable("clock",V(-3.68,1.62,-16),"قراءة ساعة المراقبة","Check monitor")
 box(self,V(1.29,1.44,-22.8),V(.5,.71,.22),steel)
 sign3(V(1.28,1.45,-22.66),"••••","••••",0,.005)
 interactable("pin",V(1.22,1.47,-22.62),"قفل الجناح","Ward lock")
 interactable("exit1",V(0,1.34,-22.81),"فحص الباب","Inspect door")
 for z in [-13,-19]:
  model("hanging_industrial_lamp",V(0,4.07,z))
  light(V(0,2.59,z),COLD,.94,5.1)

func passage():
 var wall=material("decrepit_wallpaper",Color("958a82"),2.4)
 architecture(5,-79,22,3.5,wall,material("old_wood_floor",Color("7d726a")))
 doorway(-90,5,3.5)
 for i in 5:
  var z=-71-i*4
  var dir=1 if i%2==0 else -1
  model("industrial_wall_lamp",V(2.32*dir,2.35,z),-dir*PI/2)
  light(V(2.05*dir,2.34,z),RED if i%2 else WARM,.94,4.9)
  model("dining_chair_02",V(-dir*1.7,0,z),dir*PI/2)
  solid(self,V(.56,1,.6),V(-dir*1.7,.5,z))
  if i in [1,2]:
   var name="A" if i==1 else "B"
   sign3(V(dir*2.02,1.6,z),name,name,-dir*PI/2,.01)
   box(self,V(dir*2.18,1.49,z),V(.23,.62,.48),material("rusty_metal_02",Color("ddc7ae")))
   interactable(name,V(dir*2,1.51,z),"فك المزلاج  "+name,"Release latch  "+name)
 rocking=model("Rockingchair_01",V(1.32,-.1,-88.1),-.78)
 interactable("wedge",V(1.32,.82,-88.1),"أخذ الكرسي الهزّاز","Take rocking chair")
 interactable("end",V(0,1.33,-89.85),"الباب الأخير","Last door")
 for dir in [-1,1]:
  box(self,V(dir*4.25,1.9,-68.2),V(3.55,3.8,.22),wall,true)
 hunter=actor("samir",V(0,0,-69.3),PI,1.1)
 hunter.visible=false
 box(self,V(0,1.6,-94),V(5,4,.1),material("",Color("ffe5b5"),1,4))
 box(self,V(0,-.08,-92),V(5,.16,4),material("white_plaster_rough_01",Color("d9cfc5")))
 for h in [-1,1]:box(self,V(2.5*h,1.86,-92),V(.18,3.8,4),wall)
 light(V(0,1.8,-91.13),WARM,4,4.5)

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
 spot.spot_angle_attenuation=1.84
 spot.spot_range=25
 spot.shadow_bias=.095
 spot.light_cull_mask=255
 fill.light_cull_mask=255
 spot.shadow_normal_bias=1.75
 spot.shadow_blur=1.12
 spot.shadow_reverse_cull_face=true
 cam.far=125
 cam.near=.091
 spot.spot_attenuation=.746
 spot.light_color=Color("ffefd1")
 spot.light_energy=3.45
 add(cam,fill)
 fill.light_color=COLD
 fill.omni_range=3.1
 fill.light_energy=.24
 for factory in [home,waiting_room,ward,stacks,pumps,theater,passage]:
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
 build_new()
 rainfall=audio("rain",-19,true)
 tick=audio("tick",-14,true)
 roomtone=audio("room",-12,true)
 air=audio("breath",-20,true)
 machine=audio("Evil_Machine_Loop",-24,true)
 voice=add(self,AudioStreamPlayer.new())
 apply_settings(true)
 main_menu()
 if replay_test:
  if args.has("inspect"):inspect_game()
  else:run_test()

func audio(id,db=0.0,loop=false,speed=1.0,at=null):
 var p
 if at==null:p=add(self,AudioStreamPlayer.new())
 else:
  p=add(self,AudioStreamPlayer3D.new(),at)
  p.unit_size=3.8
 p.stream=load("res://sound/"+id+".ogg")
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
 var path="user://II24-"+slot+".json"
 if FileAccess.file_exists(path):
  var d=JSON.parse_string(FileAccess.get_file_as_string(path))
  if d is Dictionary:return d
 return {}

func writefile(slot,d):
 if replay_test:return
 var f=FileAccess.open("user://II24-"+slot+".json",FileAccess.WRITE)
 if f:
  f.store_string(JSON.stringify(d))
  f.close()

func save(slot="auto"):
 if slot=="auto":
  save_age=0
  mark_until=time+1.62
  if is_instance_valid(saved_mark):saved_mark.text=t("حفظ تلقائي","Autosaved")
 var x=player.position
 if stage==9 and x.z< -68:x=V(0,.04,-67.43)
 writefile(slot,{"version":3,"story":story,"gear":gear,"py":x.y,"flash":flashlight,"entries":entries,"amounts":amounts,"film":film,"audience":audience,"date":Time.get_datetime_string_from_system(false,true),"stage":stage,"x":x.x,"z":x.z,"angle":facing if stage!=9 else 0,"spins":spins,"grid":grid,"tape":tapes,"latches":seals,"chair":chair})

func start_run(d={}):
 focus=""
 player.velocity=Vector3.ZERO
 events.clear()
 reset_new(d)
 silence()
 stage=int(d.get("stage",0))
 if d.get("version",1)==1 and stage>=4:
  stage+=5
  d.z-=45
 entries=d.get("entries",[stage>4,stage>4,stage>4])
 amounts=d.get("amounts",[0,0,0] if stage<6 else [2,1,3])
 film=d.get("film",[2,3,1,2] if stage<8 else [0,0,0,0])
 audience=int(d.get("audience",0))
 for i in 3:amounts[i]=int(amounts[i])
 for i in 4:film[i]=int(film[i])
 visitor.visible=false
 glimmer=0
 memory_step=0
 recall=0
 beat=-1
 clocklight.light_energy=.17
 annex_update()
 grid=int(d.get("grid",0))
 tapes=d.get("tape",false)
 sequence.clear()
 chair=d.get("chair",false)
 rocking.position=V(1.32,-.1,-88.1)
 rocking.visible=not chair
 stranger.position=V(0,0,-7.35)
 stranger.rotation.y=PI
 seals=d.get("latches",[false,false])
 spins=d.get("spins",[1,3,2])
 for i in 3:spins[i]=int(spins[i])
 facing=d.get("angle",0.0)
 pitch=0
 flashlight=d.get("flash",owns_light()) and owns_light()
 reset_props()
 stamina=4
 exhausted=false
 lag=Vector2.ZERO
 player.position=V(d.get("x",0),d.get("py",.04),d.get("z",10.9))
 timer=0
 scare=0
 cooldown=0
 reveal=1 if stage>0 else 0
 state="play" if d.size() else "intro"
 menu.visible=false
 home_door.rotation.y=1.68
 son.visible=true
 sleeper.visible=false
 mom.visible=true
 stranger.visible=false
 hunter.visible=false
 dawn.light_energy=0
 hint_time=0
 veil.color=Color.BLACK
 for i in portals.size():portals[i].rotation.y=1.61 if stage>=GATES[i] else 0
 refresh()
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func refresh():
 gate_check()
 for i in 3:
  var target=[PI/2,-PI/2,PI][i]+spins[i]*PI/2
  if timer==0:seats[i].rotation.y=target
  elif abs(seats[i].rotation.y-target)>.01:
   var job=create_tween()
   new_tweens.append(job)
   job.tween_property(seats[i],"rotation:y",target,.45).set_trans(Tween.TRANS_SINE)
 for i in blocks.size():blocks[i].get_child(0).set_deferred("disabled",stage>=GATES[i])
 counter.text="03   17" if tapes else "— —   — —"
 for id in ["A","B"]:
  for item in signs:
   if item[1]==id:item[0].modulate=COLD if seals[int(id=="B")] else GOLD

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
 roomtone.volume_db=-12+linear_to_db(opt.amb*.01)
 for item in signs:item[0].text=t(item[1],item[2])
 annex_update()
 refresh()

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
 clear_fx()
 state="menu"
 silence()
 veil.color.a=0
 stage=0
 loose_torch.visible=false
 flash_glow.light_energy=0.
 reveal=1
 stranger.visible=false
 hunter.visible=false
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
 textlabel(menu,t("آخر من ينام     /     الجناح المنسي","THE LOST WARD"),804,213,358,37,18,GOLD)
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
 if state in ["notebook","wing","inventory","feed"]:
  close_feed()
  prev="play"
  resume()
 elif state in ["pin","fuse","memo","tape","record","archive","relay","film"]:
  prev="play"
  resume()
 elif state=="pause":resume()
 elif settings_origin=="menu":main_menu()
 else:pause_menu()

var help_text
var help_hold=""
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

func task():
 if stage==4 and not cleared():return branch_task()
 match stage:
  0:return t("التقط المصباح قرب الكرسي المكسور     E","Pick up the torch beside the broken chair     E") if not owns_light() else t("تقدّم نحو الباب","Reach the door")
  1:return t("أدر المقاعد الثلاثة نحو الكرسي المتحرّك","Turn the three seats toward the wheelchair")
  2:return t("جناح النوم    /    افحص لوحة الكهرباء الحمراء يسار الباب","Sleep ward    /    Inspect the red breaker box by the far door")
  3:return t("اقرأ الساعة على اليسار وأدخل الوقت على لوحة الباب","Read the wall clock on the left and use the keypad") if tapes else t("رتّب الشريط على المسجّل فوق طاولة اليمين","Use the tape recorder on the right-hand table")
  4:return t("سجلّات سامر","Samir’s records")+"   "+str(entries.count(true))+" / 3" if not entries.all(func(x):return x) else t("افتح خزانة المفاتيح في آخر الأرشيف","Open the safe at the end of the archive")
  5:return t("وازن ضغط الأنابيب","Balance the pipe pressure")+"    A "+str(amounts[0])+"    B "+str(amounts[1])+"    C "+str(amounts[2])
  6:return t("حرّر قفل الصندوق بجانب الباب","Release the relay case by the door")
  7:return t("ركّب البكرة وأصلح الصورة","Load the reel and repair the image")
  8:return t("اتبع ترتيب المقاعد في الظلام","Follow the seat order in darkness")+"   "+str(audience)+" / 4"
  9:return t("حرّر المزلاجين","Release the latches")+"   "+str(seals.count(true))+" / 2"
  10:return t("قرّر كيف تعبر","Choose how to cross")
 return ""


func fuse_panel():
 state="fuse"
 panel(t("لوحة التغذية","Power relay"))
 textlabel(menu,t("تلميح   H","H   Hint"),85,61,170,41,17,COLD)
 textlabel(menu,t("كل مفتاح يعكس حالته وحالة جيرانه في الصف والعمود. أضئ الجميع.","Each switch toggles itself and immediate horizontal and vertical neighbours. Light all nine."),40,136,1200,55,18)
 for i in 9:
  var on=bool(grid & (1<<i))
  btn("●" if on else "○",474+i%3*114,217+int(i/3)*102,106,94,flip.bind(i),on,34)
 btn(t("إعادة ضبط","Reset"),420,570,213,50,func():
  grid=0
  fuse_panel())
 btn(t("عودة","Back"),649,570,213,50,back)

func flip(i):
 for k in 9:
  if abs(i%3-k%3)+abs(int(i/3)-int(k/3))<=1:grid=grid^(1<<k)
 audio("click",-8,false,1.66)
 if grid==511:
  stage=3
  back()
  refresh()
  audio("Evil_Machine_Loop",-12)
  info("عادت الكهرباء. توقّفت ساعة المراقبة.","Power restored. The monitor clock has stopped.")
  save()
 else:fuse_panel()

func play_tape():
 silence()
 say(8)
 say(9)
 say(11)

func tape_panel():
 state="tape"
 panel(t("شريط ٧   /   استعادة التسلسل","Tape 7   /   Reconstruct sequence"))
 textlabel(menu,t("تقرير الممرّضة","Nurse’s report"),130,144,1020,52,21,GOLD)
 textlabel(menu,t("سمعتُ خطواته قبل أن يفتح الباب. انقطع نَفَسه حين انغلق.\nرتّب المقاطع حسب ما حدث.","I heard his steps before he opened the door. His breathing stopped when it slammed shut.\nPut the fragments in chronological order."),60,194,1160,111,20)
 var labels=[t("فتح الباب","Door opens"),t("إغلاق عنيف","Door slams"),t("خطوات","Footsteps"),t("لهاث","Gasp")]
 for i in 4:
  var prefix=str(sequence.find(i)+1)+"   /   " if i in sequence else ""
  btn(prefix+labels[i],163+i*241,350,230,92,segment.bind(i),i in sequence)
 btn(t("مسح","Clear"),390,552,240,54,func():
  sequence.clear()
  tape_panel())
 btn(t("عودة","Back"),652,552,240,54,back)

func segment(i):
 if i in sequence:return
 if is_instance_valid(preview_sound):preview_sound.queue_free()
 preview_sound=audio(["open","slam","step4","Breath_Scared"][i],-5)
 sequence.append(i)
 if sequence.size()<4:
  tape_panel()
 elif sequence==[2,0,3,1]:
  tapes=true
  refresh()
  back()
  play_tape()
  save()
 else:
  sequence.clear()
  tape_panel()
  textlabel(menu,t("التسلسل غير مطابق. حاول مجدداً.","Sequence mismatch. Try again."),100,467,1080,52,19,RED)

func lock_panel():
 state="pin"
 panel(t("وقت آخر إفاقة","Time of last awakening"))
 textlabel(menu,code+"·".repeat(4-code.length()),445,137,390,63,38,GOLD)
 for i in 12:
  var key=str(i+1) if i<9 else ["←","0","×"][i-9]
  btn(key,476+i%3*112,235+int(i/3)*83,103,75,digit.bind(key),false,26)
 btn(t("عودة","Back"),475,594,327,52,back)

func digit(key):
 if key=="×":code=""
 elif key=="←":code=code.left(-1)
 else:code+=key
 audio("click",-7,false,1.85)
 if code.length()==4:
  if code=="0317":
   back()
   stage=4
   hint_time=0
   chase_start=0
   hunter.position=V(0,0,-63)
   audio("Gate_Open",-4)
   open_gate(1)
   sequence_voice([31,32,33])
   guide_until=time+32
   save()
   return
  code=""
  audio("Bonecrack",-8)
 lock_panel()

func open_gate(i):
 var job=create_tween()
 gate_jobs[i]=job
 new_tweens.append(job)
 job.tween_property(portals[i],"rotation:y",1.61,1.15).set_trans(Tween.TRANS_SINE)
 audio("open",-1,false,.77)
 refresh()

func interact(id):
 if cooldown>0 or id=="":return
 if side_interaction(id):cooldown=.39;return
 if id.begins_with("unit"):
  station(int(id.substr(4)))
  return
 if id=="archive" and not cleared():
  if done(11) and done(23):name_panel()
  else:hint()
  return
 cooldown=.28
 if annex_interact(id):return
 if id.begins_with("seat") and stage==1:
  var i=int(id.right(1))
  spins[i]+=1
  audio("Gate_Open",-9,false,1.24,items[id][0])
  cooldown=.47
  refresh()
  if spins.all(func(v):return v%4==0):
   stage=2
   open_gate(0)
   say(7)
   save()
  return
 match id:
  "memo":
   state="memo"
   panel(t("سجلّ المناوبة    /    ١٧","Shift record    /    17"))
   textlabel(menu,t("المريض    سامر ناصر     •     اضطراب الاستيقاظ المتكرّر\n\nطلبت والدته أن نبقي كرسيها هنا حتى الصباح.\nكلّما أعدنا ترتيب الصالة، استيقظ مذعوراً.\n\nأعيدوا المقاعد المرقّمة إلى وضع المراقبة.\nيجب أن تشير الأسهم الثلاثة نحو الكرسي المتحرّك.","Patient    Samir Nasser     •     Recurrent false awakenings\n\nHis mother asked us to leave her chair here until morning.\nEvery time we rearranged the room, he woke in a panic.\n\nReturn the numbered seats to observation position.\nAll three arrows must point at the wheelchair."),100,140,1080,390,21)
   btn(t("إغلاق","Close"),480,565,320,54,back)
  "exit0","exit1":hint()
  "fuse":
   if stage==2:fuse_panel()
   elif stage>2:info("التيار مستقر","Power stable")
  "clock":
   if tapes:info("وقت الإفاقة    03  :  17","Awakening     03  :  17")
   else:info("لا توجد بيانات. أعد تركيب الشريط.","No data. Reconstruct the tape.")
  "tape":
   if stage==2:hint()
   elif stage==3:
    if tapes:play_tape()
    else:tape_panel()
  "pin":
   if stage==3 and tapes:
    code=""
    lock_panel()
   else:hint()
  "A","B":
   if stage==9:
    seals[int(id=="B")]=true
    audio("slam",-2,false,1.22)
    if seals.all(func(b):return b):
     stage=10
     hunter.visible=false
     audio("Breath_Scared",-5)
     silence()
     say(12)
     say(13)
     save()
    refresh()
  "wedge":
   if stage==10:
    chair=true
    rocking.visible=false
    audio("open",-6)
    info("يمكنك الآن تثبيت الباب","You can now wedge the door")
    save()
   else:hint()
  "end":
   if stage==10:
    finish_start()
    state="ending"
    timer=0
    events.clear()
    silence()
    if chair or ending_id==2:
     say(14)
     rocking.visible=chair
     rocking.position=V(-1.11,-.1,-89.19)
     rocking.rotation.y=.56
    else:say(17)
    open_gate(5)
   else:hint()

func _input(e):
 if e is InputEventKey and e.pressed and not e.echo:
  if state=="help" and e.physical_keycode in [KEY_H,KEY_ESCAPE]:
   leave_hint(false)
   return
  if e.physical_keycode==KEY_H and state in ["wing","tape","pin","fuse","archive","film","relay"]:
   hint()
   return
 if gear_event(e):return
 if e is InputEventMouseMotion and state=="play" and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
  var motion=e.relative*opt.sens*.000044
  facing-=motion.x
  pitch=clampf(pitch-motion.y*(1 if not opt.invert else -1),-1.42,1.42)
  lag=(lag+e.relative*.16).limit_length(48)
 if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and state=="play":
  if Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  else:interact(focus)
 if not (e is InputEventKey and e.pressed and not e.echo):return
 var k=e.physical_keycode
 if k==KEY_ESCAPE:
  if state=="done":main_menu()
  elif state=="credits":main_menu()
  elif state in ["play","intro","ending","door"]:pause_menu()
  elif state in ["wing","inventory","notebook","feed","pause","slots","memo","pin","fuse","settings","tape","record","archive","relay","film"]:back()
 elif state=="intro" and k==KEY_SPACE:wake()
 elif state=="play":
  match k:
   KEY_E:interact(focus)
   KEY_F:
    if not owns_light():hint();return
    if gear>=2:select_gear(0);flashlight=true
    else:flashlight=not flashlight
    audio("click",-9,false,1.7)
   KEY_H:hint()
   KEY_F5:
    save("slot3")
    info("تم الحفظ في الملف الثالث","Quick save   /   Slot 3")
 elif state=="archive" and k>=KEY_0 and k<=KEY_9:archive_press(str(k-KEY_0))
 elif state=="pin" and k>=KEY_0 and k<=KEY_9:digit(str(k-KEY_0))

func _exit_tree():
 stop_mic()
 for child in get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D:
   child.stop()
   child.stream=null

func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and state=="play" and not replay_test:pause_menu()

func _physics_process(dt):
 if state!="play":return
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
 player.velocity=move.normalized().rotated(Vector3.UP,facing)*(4.15 if sprint else 1.28 if crouch_want else 2.45)
 player.velocity.y=-.23 if player.is_on_floor() else -4.5
 player.move_and_slide()
 if stage==0 and not owns_light():player.position.z=maxf(4.0,player.position.z)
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
var tick
var face_refs={}
var clouded=0.0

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
 var gest=smoothstep(.7,1.6,s)*(1-smoothstep(3.7,5.15,s))
 if who==mom:
  gest=.47*smoothstep(2.83,3.79,s)*(1-smoothstep(4.87,5.64,s))
  bend(rig,"r-shoulder",V(-.45*gest,0,-.25*gest))
  bend(rig,"r-elbow",V(-.82*gest,-.15*gest,-.18*gest))
  bend(rig,"r-hand",V(.25*gest,0,.23*gest))
  bend(rig,"l-elbow",V(-.18-.10*sin(s*1.8),0,.07))
 else:
  bend(rig,"l-shoulder",V(-.21*gest,0,.12*gest))
  bend(rig,"l-elbow",V(-.83*gest,-.16*gest,.045*gest))
  bend(rig,"r-elbow",V(-.13+.05*sin(s*1.7),0,0))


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
func wake():
 state="play"
 silence()
 events.clear()
 timer=0
 reveal=0
 veil.color.a=1
 say(3)
 info("WASD   •   حركة       Shift   •   ركض       F   •   مصباح       E   •   تفاعل       H   •   تلميح","WASD   Move      Shift   Run      F   Light      E   Use      H   Hint",7)
 save()

func door_scene():
 var s=timer
 var a=clampf((s-.85)*.91,0,2.8)
 shot(return_pos.lerp(V(.24,1.61,-4.23),smoothstep(0,1.42,s)*.64),V(0,1.32,-8.7),lerpf(float(opt.fov),48,smoothstep(0,1.34,s)))
 stranger.visible=s<4.6
 pose(stranger,"Walk",a)
 portals[0].rotation.y=1.57*(smoothstep(.15,1.31,s)-smoothstep(3.43,4.24,s))
 if once("open",.2):audio("open",0,false,.9)
 if once("call",1.27):say(4)
 if once("slam",3.88):audio("slam",0,false,.72)
 if once("coat",4.55):say(5)
 if once("settle",4.33):audio("Gate_Open",-8,false,.54)
 for k in 5:
  if once("step"+str(k),.85+(.175+k*.55)/.91):step(V(0,0,-7.35-a*1.23))
 for i in 3:seats[i].position.y=2.8*(1-smoothstep(4.17,4.95+i*.27,s))
 if s>4.5:reveal=smoothstep(4.5,9.5,s)
 if s>5.3:
  cam.position=cam.position.lerp(return_pos,smoothstep(5.3,6.3,s))
  cam.fov=lerpf(48,opt.fov,smoothstep(5.3,6.3,s))
 if s>6.3:
  state="play"
  stage=1
  player.position.z=minf(-3.64,player.position.z)
  facing=0
  pitch=0
  timer=0
  save()


func find_target():
 focus=""
 var best=0.0
 for key in items:
  if not available(key):continue
  if key.begins_with("unit") and stage!=4:continue
  if key.begins_with("seat") and stage!=1:continue
  if key=="exit0" and stage!=1 or key=="exit1" and stage>=4:continue
  if key=="wedge" and chair:continue
  if key in ["A","B"] and seals[int(key=="B")]:continue
  var diff=items[key][0]-cam.position
  if diff.length()>2.78:continue
  if key in ["pass","cassette","tag"] and (diff.length()>2.24 or pitch>-.27):continue
  var aim=diff.normalized().dot(-cam.basis.z)
  if aim<.89 and (diff.length()>1.5 or aim<.59):continue
  if aim>best and (not key.begins_with("unit") or room_idx==int(key.substr(4))):
   focus=key
   best=aim
 prompt.text="[ E ]   "+t(items[focus][1],items[focus][2]) if focus!="" else ""
 dot.modulate=GOLD if focus!="" else Color.WHITE

func pursue(dt):
 if player.position.z>-68.35:
  hunter.visible=false
  return
 if not hunter.visible:
  hunter.position=V(0,0,-65.12)
  hunter.visible=true
  chase_start=0
  audio("Breath_Scared",-4)
  info("راقب خلفك. الضوء يوقفه.","Watch your back. The light stops him.",4)
 var delta=player.position-hunter.position
 delta.y=0
 hunter.rotation.y=atan2(delta.x,delta.z)
 var lit=flashlight and (-cam.basis.z).dot((hunter.position+Vector3.UP*1.38-cam.position).normalized())>.89
 scare=clampf((8-delta.length())/8,0,1)
 if not lit and delta.length()>.02:
  var speed=1.84
  var inc=dt*speed
  chase_start+=inc
  var width=.29 if hunter.position.z> -69.34 else .74
  var point=V(clampf(player.position.x,-width,width),0,player.position.z)
  hunter.position=hunter.position.move_toward(point,inc)
  hunter.rotation.y=atan2(delta.x,delta.z)
  var phase=fmod(chase_start,1.39)
  pose(hunter,"Walk",.55+phase/1.264)
  var sk=hunter.find_children("*","Skeleton3D",true,false)[0]
  var bone=sk.find_bone("hip")
  if bone>=0:
   var p=sk.get_bone_pose_position(bone)
   sk.set_bone_pose_position(bone,V(p.x,p.y,0))
  if phase<inc or (phase>.695 and phase-inc<=.695):step(hunter.position)
 if lit and chase_start==0:pose(hunter,"Rest",0)
 if delta.length()<1.33:
  audio("Bonecrack",0,false,.8)
  player.position=V(0,.05,-67.31)
  facing=0
  hunter.visible=false
  timer=0
  veil.color.a=1
  info("أوقفه بضوء المصباح. بقيت المزاليج المحرّرة مفتوحة.","Freeze him with your light. Released latches stay open.",5)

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
 prop_tick(dt)
 if not owns_light() and player.position.z<6.2 and time>=guide_until:
  guide_until=time+32
  info("تركت المصباح خلفك قرب الكرسي المكسور.","You passed the torch beside the broken chair.",5)
 if stage==0 and owns_light() and player.position.z<-3.1:
  state="door"
  events.clear()
  return_pos=cam.position
  timer=0
 annex_tick(dt)
 new_tick(dt)
 if stage==9:pursue(dt)
 else:scare=move_toward(scare,0,dt)
 if stage==2 and player.position.z<-10 and not events.has("ward"):
  events.ward=true
  info("انحنِ بزر C لتفتيش ما تحت الأسرّة. بعض المقتنيات اختيارية.","Hold C to look under beds. Some items are optional.",5)
  say(6)
 find_target()

func _process(dt):
 if not is_instance_valid(voice):return
 time+=dt
 systems(dt)
 var active=state in ["play","door","intro","ending"]
 var title=state=="menu" or (state in ["slots","settings"] and settings_origin=="menu")
 voice.stream_paused=not active
 relay_tick(dt)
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
 tick.volume_db=linear_to_db(opt.fx*.01)+(-16 if in_house or (cam.position.z<-23 and cam.position.z>-38) else -80)
 var fps=state in ["play","door"]
 var active_mask=1 if in_house else 0
 if not in_house:
  for i in 6:
   if cam.position.z>=DOORS[i]-9 and (i==0 or cam.position.z<DOORS[i-1]+9):
    active_mask|=1<<(i+1)
  if state=="ending":active_mask|=2
 if not in_house:
  active_mask=render_mask(title)
 cam.cull_mask=active_mask | (1024 if state=="play" else 0)
 spot.light_cull_mask=active_mask
 fill.light_cull_mask=active_mask
 for d in dust:
  d.visible=bool(opt.dust) and (d.position-cam.position).length()<20 and not in_house
  d.emitting=d.visible
 visibility_update(dt)
 var materialized=title or stage>0 or (state=="door" and timer>4.3)
 if state!="door" and materialized:
  for seat in seats:seat.position.y=0
 if $Central.visible!=materialized:
  $Central.visible=materialized
  for b in barriers:b.get_child(0).set_deferred("disabled",not materialized)
  for ch in seats:ch.visible=materialized
 var dark=1-reveal if not in_house else 0
 if not owns_light() and not title and not in_house:dark=.78
 env.ambient_light_energy=.185 if in_house else lerpf(.213,.046,dark)
 env.fog_enabled=opt.fog==1 or dark>.1
 env.fog_density=.006 if in_house else ([.006,.012,.020][opt.haze] if not title else .023)+dark*.083
 env.fog_sky_affect=.55
 env.fog_light_energy=.22 if in_house else .32-dark*.284
 stage_lamp.light_energy=5 if state=="door" or title else 1.5
 for i in bulbs.size():
  var b=bulbs[i]
  var on=spins[i]%4==0 if i<3 else false
  b.light_energy=reveal*(1.12 if i<3 else 2.35)
  if i<3:b.light_color=COLD if on else WARM
  if i==4 and fmod(time,9.2)>8.62:b.light_energy*=.25+.75*abs(sin(time*35))
 spot.visible=fps and flashlight and gear<=1
 spot.light_energy=3.84 if cam.position.z>-50 else 3.42
 if focus=="project":spot.light_energy=.78
 if gear==1:spot.light_energy*=1.35
 fill.visible=fps
 hand_tick(dt)
 post.material.set_shader_parameter("fear",minf(.86,scare+flash_fx) if opt.shake else 0.0)
 for r in letter:r.visible=active and state!="play"
 notice.visible=state=="play" and hint_time>0
 prompt.visible=state=="play"
 dot.visible=state=="play"
 objective.visible=state in ["play","intro"]
 objective.text=t("تخطّي     Space","Skip     Space") if state=="intro" else task()
 subtitles.visible=active
 air.volume_db=linear_to_db(opt.fx*.01)+(-18+scare*12+(4-stamina)*1.75 if fps else -75)
 machine.volume_db=linear_to_db(opt.amb*.01)+(-20 if fps and stage>=3 else -78)
 roomtone.volume_db=linear_to_db(opt.amb*.01)+(-33 if in_house else -17)- (5 if voice.playing else 0)

# The hospital extension lies between the ward and the final passage.
const GATES=[2,4,5,7,9,11]
const RECORDS=[["2014","16","06"],["2005","07","41"],["2021","23","28"]]
const RECORD_SITES=[Vector3(-4.64,0,-34.65),Vector3(4.65,0,-24.14),Vector3(1.89,0,-31.85)]
const VALVES=[Vector3(-4.43,1.48,-41.6),Vector3(4.43,1.48,-45.5),Vector3(-4.43,1.48,-49.35)]
const SEATS=[Vector3(-2.12,0,-57.2),Vector3(1.0,0,-57.2),Vector3(2.56,0,-64.7),Vector3(-.57,0,-64.7)]
const RHYTHM=[2,0,3,1,2]
const RESPONSE=[1,3,0,2]
var entries=[false,false,false]
var amounts=[0,0,0]
var wheels=[]
var needles=[]
var pressure_lights=[]
var archive_code=""
var archive_marks=[]
var memory_step=0
var recall=0.0
var beat=-1
var recall_lamps=[]
var film=[2,3,1,2]
var audience=0
var seat_lamps=[]
var projected
var projector
var film_cast
var exit_beam
var cue
var visitor
var apparitions=[]
var glimmer=0.0

var screen_light

var motor_light


func prop(n,pos,r=0.0,s=1.0,width=.8,depth=.68,h=1.05):
 var obj=model(n,pos,r,s)
 contact(V(pos.x,0,pos.z),width*1.94,depth*1.89)
 if h>0:solid(self,V(width,h,depth),V(pos.x,h*.5,pos.z))
 return obj

func service_light(x,z,col,strength):
 model("caged_hanging_light",V(x,4.32,z))
 box(self,V(x,3.75,z),V(.83,.058,.081),material("",col,1,1.86))
 return light(V(x,3.4,z),col,strength,6.8,true)

func stacks():
 architecture(12,-30.5,15,4.32,material("worn_plaster_wall",Color("cbbea1"),3.12),material("herringbone_parquet",Color("716456"),2.2))
 doorway(-38,12,4.32)
 for side in [-1,1]:
  box(self,V(5.5*side,2.1,-23),V(1.1,4.2,.3),material("grey_plaster",Color("927e65")),true)
  for row in 5:
   var z=-25.1-2.51*row
   if row==(1 if side>0 else 3) or side>0 and row==0:continue
   model("wooden_bookshelf_worn",V(5.47*side,0,z),-side*PI/2,1.29)
   solid(self,V(.89,2.53,1.79),V(5.4*side,1.23,z))
   for i in [0,2,4]:
    if (i+row)%3==0:continue
    model("cardboard_box_01",V(5.19*side,.317+i*.471,z+.22),-side*1.47,1.03)
   contact(V(5.15*side,0,z),1.68,2.68)
  for row in 3:
   var z=-26.8-3.85*row
   for k in 2:
    var x=side*(1.46+k*1.19)
    if side==1 and (row==0 or row==1 and k==0):continue
    prop("steel_frame_shelves_01",V(x,0,z),0,.108,1.19,.62,2.32)
    for h in range(3):
     if (row+h+k)%4!=0:
      model("cardboard_box_01",V(x+.24,.307+h*.519,z+.012),.04,1.14)
     if h==0:model("book_encyclopedia_set_01",V(x-.49,.11,z),0,.89)
    if row==1:model("vintage_suitcase",V(x-.45,0,z-.59),.14,.74)
  service_light(3.75*side,-29.4,WARM,1.62)
  if side>0:model("security_camera_01",V(side*3.4,3.26,-37.32),side*1.08).rotation.z=.76
 for i in 3:
  var p=RECORD_SITES[i]
  var dir=-sign(p.x)*PI/2
  prop("side_table_01",p,dir,1.64,.82,.9,.93)
  model("binder_notebook",p+V(0,.914,0),dir+.11,1.53)
  model("desk_lamp_arm_01",p+V(.03,1.0,-.28),dir,.72)
  archive_marks.append(light(p+V(-sign(p.x)*.22,1.29,0),WARM,1.02,2.67))
  var id="0"+str(i+1)
  sign3(p+Vector3.UP*1.52,"سجل  "+id,"FILE  "+id,dir,.0036)
  interactable("record"+str(i),p+Vector3.UP*1.14,"تفحّص السجل","Inspect file")
 prop("vintage_grandfather_clock_01",V(-1.85,0,-37.36),.13,1.2,.88,.71,2.7)
 prop("drawer_cabinet",V(1.98,0,-37.37),0,1.2,1.46,.74,2.27)
 sign3(V(1.97,1.73,-37.01),"خزانة المفاتيح","KEY SAFE",0,.0036)
 interactable("archive",V(1.96,1.47,-36.96),"فتح خزانة المفاتيح","Open key safe")
 light(V(1.9,1.56,-36.62),WARM,.84,3.15)
 sign3(V(0,3.57,-37.82),"غرفة المضخّات","PUMP HOUSE",0,.0044)
 sign3(V(0,2.97,-23.25),"أرشيف حالات النوم","SLEEP RECORDS",PI,.005)
 for i in 48:
  box(self,V(rng.randf_range(-4.8,4.8),.006,-rng.randf_range(24.4,37.4)),V(.207,.005,.29),material("grey_plaster",Color("bfb49a"),.29)).rotation.y=i*.72
 service_light(0,-25.1,COLD,1.33)
 service_light(0,-34.27,WARM,1.52)
 visitor=actor("samir",V(0,0,-36.3),0,1.075)
 visitor.visible=false

func pumps():
 var rust=material("rusty_painted_metal",Color("755b41"),1.54)
 var dark=material("rusty_metal_02",Color("353435"),.92)
 var red=material("rusty_metal_02",Color("f24423"),.53)
 var steel=material("rusty_metal_02",Color("beb39d"),.75)
 architecture(12,-45.5,15,4.32,material("dirty_concrete",Color("85908c"),3.35),material("metal_grate_rusty",Color("898e8c"),1.96))
 doorway(-53,12,4.32)
 for side in [-1,1]:
  for i in 3:
   var z=-41.62-i*3.86
   model("modular_industrial_pipes_01",V(side*5.45,1.83,z),-side*PI/2,1.79)
   var pos=V(side*2.39,0,z)
   cylinder(self,pos+Vector3.UP*1.51,.79,3.02,steel if i==1 else rust)
   solid(self,V(1.48,3,1.48),pos+Vector3.UP*1.5)
   for y in [.11,.24,.53,2.28,2.75,2.97]:
    cylinder(self,pos+Vector3.UP*y,.827,.069,dark)
   for k in 6:
    var a=TAU*k/6
    cylinder(self,pos+V(sin(a)*.78,3.03,cos(a)*.78),.043,.08,steel,Vector3.ZERO,6)
   contact(pos,3.75,3.75)
   tube(self,pos+V(0,3,0),pos+V(0,4.2,0),.234,rust)
   model("industrial_wall_lamp",V(side*1.59,2.18,z),-side*PI/2)
  for i in 3:
   var x=side*(1.9+i*.48)
   tube(self,V(x,3.84,-38.22),V(x,3.84,-52.86),.114+i*.026,rust)
   for k in 6:cylinder(self,V(x,3.84,-39.09-2.51*k),.198,.094,dark,V(PI/2,0,0))
  for z in [-39.23,-51.87]:
   prop("barrel_03",V(3.21*side,0,z),.87,1.11,.73,.75,1.06)
   prop("barrel_03",V(4.07*side,0,z),1.67,.96,.68,.67,.91)
 for i in 3:
  var p=VALVES[i]
  var assembly=add(self,Node3D.new(),p)
  assembly.rotation.y=-sign(p.x)*PI/2
  tube(assembly,V(0,-1.47,-.35),V(0,2.64,-.35),.14,steel)
  cylinder(assembly,V(0,0,-.21),.128,.52,rust,V(PI/2,0,0))
  var wheel=add(assembly,Node3D.new(),V(0,0,.08))
  wheels.append(wheel)
  ring(wheel,Vector3.ZERO,.307,.034,red)
  for q in 5:
   tube(wheel,Vector3.ZERO,V(sin(TAU*q/5)*.303,cos(TAU*q/5)*.303,0),.026,red)
  cylinder(wheel,V(0,0,.02),.07,.08,steel,V(PI/2,0,0),8)
  cylinder(wheel,V(0,.305,.063),.035,.13,material("rusty_metal_02",GOLD),V(PI/2,0,0))
  solid(self,V(.65,2.1,.85),V(p.x,1.03,p.z))
  var id=["A","B","C"][i]
  sign3(V(0,.91,-.16),id,id,0,.0056,GOLD,assembly)
  var needle=sign3(V(0,.581,.013),"0","0",0,.0042,GOLD,assembly)
  needles.append(needle)
  pressure_lights.append(light(p+V(-sign(p.x)*.46,.48,0),WARM,1.38,4))
  interactable("valve"+str(i),p,"تدوير صمّام  "+id,"Turn valve  "+id)
 prop("portable_generator",V(1.73,.02,-52.04),-.4,1.42,1.49,1.0,.95)
 prop("painted_wooden_table",V(-2.04,0,-52.09),.02,.92,2.22,1.14,.91)
 model("metal_toolbox",V(-1.92,.953,-52.02),.14,1.32)
 model("pipe_wrench",V(-1.47,.919,-51.92),-.65,1.12).rotation.x=PI/2
 motor_light=light(V(-1.78,1.46,-51.63),RED,1.51,4)
 interactable("case",V(-1.91,1.17,-51.93),"قفل الصندوق","Relay case")
 sign3(V(-1.94,1.77,-52.64),"منظّم الضغط","REGULATOR",0,.004)
 sign3(V(0,3.56,-52.79),"قاعة العرض","PROJECTION",0,.0044)
 for i in 4:
  var pos=V(-2.51+i*.38,1.36,-52.45)
  box(self,pos,V(.268,.397,.16),dark)
  box(self,pos+Vector3.BACK*.09,V(.156,.18,.043),material("",Color("fde4a0"),1,.41))
  recall_lamps.append(light(pos+Vector3.BACK*.2,WARM,0,1.11))
 for i in 3:
  service_light(0,-41.6-i*3.88,COLD,1.46)
 for i in 2:
  var label=sign3(V(0,1.83,-38.2-i*14.59),"A + B = 3      /      B + C = 4      /      A + C = 5","A + B = 3      /      B + C = 4      /      A + C = 5",PI if not i else 0,.0029)
  label.position.y=3.92
 for i in 2:
  box(self,V((1 if i else -1)*.86,.008,-45.5),V(.032,.009,14.4),material("rusty_metal_02",Color("eac56c"),.57))

func theater():
 architecture(12,-60.5,15,4.32,material("blue_plaster_weathered",Color("97796d"),3.1),material("dirty_carpet",Color("754b48"),3.3))
 doorway(-68,12,4.32)
 var rail=material("brown_planks_03",Color("63452c"))
 for side in [-1,1]:
  for z in [-55.6,-65.51]:
   model("industrial_wall_lamp",V(5.71*side,2.54,z),-side*PI/2)
   light(V(side*5.28,2.33,z),Color("ff6339"),1.31,4.3)
  for i in 4:
   model("modern_arm_chair_01",V(side*1.86,0,-58.56-i*1.28),-PI/2,1)
   solid(self,V(1,1.06,.87),V(1.86*side,.511,-58.56-i*1.28))
   contact(V(side*1.86,0,-58.56-i*1.28),1.97,1.81)
 for i in 4:
  var p=SEATS[i]
  prop("dining_chair_02",p,-PI/2,1.12,.62,.65,1.11)
  var id=str(i+1)
  sign3(p+V(0,1.29,0),id,id,0 if i>1 else PI,.0051)
  seat_lamps.append(light(p+Vector3.UP*1.7,WARM,1.02,2.88))
  interactable("aud"+str(i),p+Vector3.UP*.88,"المقعد  "+id,"Seat  "+id)
 for i in 16:
  var mat=material("denim_fabric",Color("693433") if i%2 else Color("4a1f23"))
  cylinder(self,V(-5.65,2.12,-54.1-i*.845),.48,4.14,mat)
 box(self,V(-5.13,2.36,-60.55),V(.129,3.46,5.08),rail)
 box(self,V(-5.052,2.36,-60.55),V(.035,3.24,4.86),material("grey_plaster",Color("817a6e"),1.1))
 projected=add(self,MeshInstance3D.new(),V(-5.012,2.36,-60.55))
 projected.rotation.y=PI/2
 projected.mesh=QuadMesh.new()
 projected.mesh.size=Vector2(4.8,3.2)
 var mat=StandardMaterial3D.new()
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.albedo_texture=preload("res://art/memory.png")
 projected.material_override=mat
 projected.visible=false
 cue=sign3(V(-4.998,1.04,-60.55),"2     4     1     3","2     4     1     3",PI/2,.0067,Color.WHITE)
 cue.outline_size=16
 cue.visible=false
 screen_light=light(V(-4.51,2.26,-60.49),WARM,.26,6)
 prop("vintage_wooden_drawer_01",V(4,0,-60.61),-PI/2,1,1.03,1.78,1.13)
 projector=model("filmstrip_projector_8mm",V(4.07,1.104,-60.6),-1.89,1.67)
 model("vintage_video_camera",V(4.25,1.09,-61.21),-PI/2,1.21)
 lantern(self,V(4.21,1.101,-59.957)).light_energy=.37
 sign3(V(4.27,2.27,-60.57),"٨ ملم","8 mm",-PI/2,.006)
 interactable("project",V(3.89,1.5,-60.55),"جهاز العرض","Film projector")
 film_cast=add(self,SpotLight3D.new(),V(3.76,1.29,-60.6))
 film_cast.look_at(V(-5,2.4,-60.55))
 film_cast.light_color=Color("f6c784")
 film_cast.spot_range=11
 film_cast.spot_angle=17
 film_cast.light_energy=3.0
 film_cast.visible=false
 exit_beam=add(self,MeshInstance3D.new(),V(-.61,1.87,-60.55))
 exit_beam.mesh=CylinderMesh.new()
 exit_beam.mesh.top_radius=2.14
 exit_beam.mesh.bottom_radius=.025
 exit_beam.mesh.height=8.87
 exit_beam.rotation.z=1.449
 var shaft=StandardMaterial3D.new()
 shaft.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 shaft.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 shaft.albedo_color=Color(.95,.82,.57,.047)
 exit_beam.material_override=shaft
 exit_beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 exit_beam.visible=false
 sign3(V(0,3.52,-67.8),"مخرج الطوارئ","FIRE EXIT",0,.004)
 for j in 3:
  var ghost=actor("samir",V(1.86,0,-58.53-j*1.28),-PI/2)
  ghost.visible=false
  apparitions.append(ghost)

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

func available(id):
 if id=="torch":return stage==0 and not owns_light()
 if id=="cassette":return not story.has("cassette")
 if id=="pass":return not story.has("pass")
 if id=="tag" or id.begins_with("odds"):return stage==4
 if id.begins_with("record") and not cleared():return false
 if id.begins_with("record") or id=="archive":return stage==4
 if id.begins_with("valve"):return stage==5
 if id=="case":return stage in [5,6]
 if id=="project":return stage==7
 if id.begins_with("aud"):return stage==8
 if id in ["A","B"]:return stage==9
 if id in ["end","wedge"]:return stage>=9
 if id in ["pin","tape","clock","fuse"]:return stage in [2,3]
 return true

func annex_update():
 for i in 3:
  needles[i].text=str(amounts[i])
  wheels[i].rotation.z=-amounts[i]*PI/2
  pressure_lights[i].light_color=COLD if stage>=6 else WARM
  archive_marks[i].light_color=COLD if entries[i] else WARM
  apparitions[i].visible=false
 motor_light.light_color=WARM if stage>=6 else RED
 projected.visible=stage>=8
 cue.visible=stage==8 and not flashlight
 film_cast.visible=stage>=8
 exit_beam.visible=stage>=8
 screen_light.light_energy=2.3 if stage>=8 else .18
 for i in 4:
  seat_lamps[i].light_color=COLD if RESPONSE.slice(0,audience).has(i) else WARM

func annex_interact(id):
 if id.begins_with("record"):
  var i=int(id.right(1))
  entries[i]=true
  state="record"
  panel(t("ملف المريض   /   سامر ناصر","Patient   /   Samir Nasser"),.93)
  var row=RECORDS[i]
  var a=[t("استيقظ خارج الجناح. كان يُغلق الأبواب وراءه، واحداً تلو الآخر.","Woke outside the ward. He was shutting doors behind him, one after another."),t("أحضرته والدته بعد أن وجدته نائماً على كرسي في الردهة.","His mother brought him in after finding him asleep in a chair in the hall."),t("يقول إنه يرى فتى في الطرف الآخر من الباب. طلب إبقاءه مفتوحاً.","He sees a boy on the other side of the door. Asked us to leave it open.")][i]
  textlabel(menu,t("سنة الدخول","Admitted")+"   "+row[0]+"        /        "+t("العمر","Age")+"   "+row[1],110,191,1060,61,24)
  textlabel(menu,t("رقم السرير","Bed number")+"      "+row[2],100,276,1080,63,29,GOLD)
  textlabel(menu,a,55,383,1170,72,20)
  btn(t("حفظ السجل والعودة","Keep record"),444,554,392,55,back,true)
  audio("click",-12,false,.7)
  if entries.count(true)==2:glimmer=4.2
  annex_update()
  save()
 elif id=="archive":
  if entries.count(true)<3:
   info("تحتاج إلى أرقام الأسرّة من السجلّات الثلاثة.","Find the bed numbers in all three files.")
  else:
   archive_code=""
   safe_panel()
 elif id.begins_with("valve"):
  var i=int(id.right(1))
  amounts[i]=(amounts[i]+1)%4
  var twist=create_tween()
  new_tweens.append(twist)
  twist.tween_property(wheels[i],"rotation:z",wheels[i].rotation.z-PI/2,.36).set_trans(Tween.TRANS_SINE)
  cooldown=.43
  needles[i].text=str(amounts[i])
  audio("Gate_Open",-5,false,.68,VALVES[i])
  info("A + B = 3      /      B + C = 4      /      A + C = 5","A + B = 3      /      B + C = 4      /      A + C = 5")
  if amounts==[2,1,3]:
   stage=6
   annex_update()
   say(25)
   audio("slam",-5,false,.63)
   save()
 elif id=="case":
  if stage==5:hint()
  else:
   start_recall()
 elif id=="project":
  film_panel()
 elif id.begins_with("aud"):
  if flashlight:
   info("الضوء يمحو الأرقام. أطفئ مصباحك.","Your light washes out the numbers. Turn it off.")
  else:
   var i=int(id.right(1))
   if i==RESPONSE[audience]:
    audience+=1
    audio("click",-2,false,.85+.15*audience)
    if audience==4:
     stage=9
     glimmer=0
     audio("Gate_Open",-4)
     open_gate(4)
     sequence_voice([92,93,94,95])
     say(28)
     say(10)
     save()
   else:
    audience=0
    glimmer=1.5
    audio("Breath_Scared",-3)
    info("أعد ترتيب المقاعد من البداية.","Start the seating order again.")
   annex_update()
 else:return false
 return true

func safe_panel():
 state="archive"
 panel(t("خزانة المفاتيح","Key safe"),.94)
 textlabel(menu,t("أدخل أرقام الأسرّة من أقدم زيارة إلى أحدثها.","Enter bed numbers from the earliest visit to the latest."),140,129,1000,51,21)
 for i in 3:
  var row=RECORDS[i]
  textlabel(menu,row[0]+"   /   "+t("سرير ","Bed ")+row[2],205+288*i,194,284,52,19,GOLD)
 textlabel(menu,archive_code+"·".repeat(6-archive_code.length()),306,246,668,75,38)
 for i in 12:
  var k=str(i+1) if i<9 else ["←","0","×"][i-9]
  btn(k,402+i%3*161,339+int(i/3)*62,153,54,archive_press.bind(k))
 btn(t("عودة","Back"),458,609,364,54,back)

func archive_press(k):
 if k=="×":archive_code=""
 elif k=="←":archive_code=archive_code.left(-1)
 else:archive_code+=k
 audio("click",-8,false,1.52)
 if archive_code.length()==6:
  if archive_code=="410628":
   back()
   stage=5
   say(23)
   say(85)
   say(86)
   open_gate(2)
   glimmer=0
   visitor.visible=false
   save()
   return
  archive_code=""
  audio("Bonecrack",-4)
 safe_panel()

func start_recall():
 memory_step=0
 recall=4.65
 beat=-1
 relay_panel(-1)

func relay_panel(current):
 state="relay"
 panel(t("المرحل   /   ذاكرة الدائرة","Relay   /   Circuit memory"),.84)
 textlabel(menu,t("راقب الأضواء الخمسة، ثم اضغط الأزرار بنفس الترتيب.","Watch five flashes. Repeat the sequence on the buttons.") if recall>0 else t("أعد التسلسل","Repeat the sequence")+"    "+str(memory_step)+" / 5",85,172,1110,60,21)
 for i in 4:
  var b=btn(str(i+1),240+i*204,299,188,144,relay_press.bind(i),current==i,41)
  if current==i:
   b.add_theme_stylebox_override("normal",style(Color("d6a461"),Color.WHITE))
   b.add_theme_color_override("font_color",Color("221813"))
  b.mouse_filter=Control.MOUSE_FILTER_IGNORE if recall>0 else Control.MOUSE_FILTER_STOP
 btn(t("تكرار","Replay"),367,535,256,57,start_recall)
 btn(t("عودة","Back"),660,535,256,57,back)

func relay_press(i):
 if recall>0:return
 if RHYTHM[memory_step]!=i:
  audio("Bonecrack",-6)
  start_recall()
  return
 audio("click",-6,false,.82+i*.22)
 memory_step+=1
 if memory_step==5:
  back()
  stage=7
  say(26)
  open_gate(3)
  save()
 else:relay_panel(i)

func film_panel():
 state="film"
 panel(t("بكرة ٨ ملم   /   مزامنة الإطارات","8 mm   /   Frame alignment"),.93)
 textlabel(menu,t("كل عجلة ترفع الشريحة بمقدار ربع إطار. أعد بناء الصورة.","Each wheel moves its strip by a quarter frame. Reconstruct the image."),45,126,1190,54,20)
 var tex=preload("res://art/memory.png")
 for i in 4:
  for h in 4:
   var patch=add(menu,TextureRect.new())
   var tile=AtlasTexture.new()
   tile.atlas=tex
   tile.region=Rect2(i*384,((h+film[i])%4)*256,384,256)
   patch.texture=tile
   patch.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
   place(patch,364+138*i,189+h*92,138,92)
  btn("◉    "+str(i+1),364+138*i,566,136,54,turn_film.bind(i))
 btn(t("عودة","Back"),490,640,300,49,back)

func turn_film(i):
 film[i]=(film[i]+1)%4
 audio("click",-4,false,1.41)
 if film==[0,0,0,0]:
  back()
  stage=8
  facing=PI/2
  pitch=.11
  say(27)
  say(30)
  info("أطفئ المصباح واقرأ ما تحت الصورة.","Turn off the light and read beneath the image.",6)
  annex_update()
  save()
 else:film_panel()

func annex_tick(dt):
 if stage==5 and player.position.z<-39.5 and once("pumps",0):say(24)
 if stage==7 and player.position.z<-55 and once("auditorium",0):say(29)
 if stage==4:
  visitor.visible=glimmer>0
  if glimmer>0:
   glimmer-=dt
   visitor.position.z=-36.3
   if abs(player.position.x)<1.05 and player.position.z<-32:visitor.visible=false
   pose(visitor,"Walk",clampf((4.2-glimmer)*.86,0,2.77))
   if glimmer<.12 and glimmer+dt>=.12:audio("step4",-8,false,.82,visitor.position)
 if stage==8:
  cue.visible=not flashlight
  if glimmer>0:glimmer-=dt
  for i in 3:
   apparitions[i].visible=glimmer>0 or (audience>i and not flashlight)
   if apparitions[i].visible:
    apparitions[i].position.x=3.12
    if apparitions[i].position.distance_to(player.position)<1.4:apparitions[i].visible=false
    apparitions[i].rotation.y=atan2(player.position.x-2.66,player.position.z-apparitions[i].position.z)
    pose(apparitions[i],"Rest",fmod(time,2.8))
 if stage>=8 and player.position.z<-53 and player.position.z>-70:
  var power=.76+.052*sin(time*24)+.022*cos(time*13)
  projected.material_override.albedo_color=Color(power,power*.94,power*.82)
  for n in projector.find_children("*spool*","MeshInstance3D",true,false):
   if "arm" not in n.name:n.rotate_x(dt*.72)

func relay_tick(dt):
 if state=="relay" and recall>0:
  recall=maxf(0,recall-dt)
  var elapsed=4.65-recall
  var id=int(elapsed/.84)
  var k=RHYTHM[id] if id<5 and fmod(elapsed,.84)<.53 else -1
  if k!=beat or recall==0:
   beat=k
   if k>=0:audio("click",-3,false,.82+k*.22)
   relay_panel(k)
 for i in 4:recall_lamps[i].light_energy=1.6 if state=="relay" and beat==i else 0

func trial():
 assert(stage==4)
 test_units()
 pitch=0
 facing=0
 veil.color.a=0
 player.position=V(0,.01,-24.3)
 await snap("archive")
 for i in 3:
  cooldown=0
  interact("record"+str(i))
  assert(state=="record")
  back()
 cooldown=0
 interact("archive")
 await snap("safe")
 for k in "410628":archive_press(k)
 assert(stage==5)
 player.position=V(0,.01,-39.2)
 await snap("plant")
 player.position=V(-3.9,.01,-39.85)
 facing=.31
 await snap("valve")
 for i in 3:
  for h in [2,1,3][i]:
   cooldown=0
   interact("valve"+str(i))
 assert(stage==6)
 cooldown=0
 interact("case")
 await snap("relay")
 relay_tick(5)
 for x in RHYTHM:relay_press(x)
 assert(stage==7)
 facing=0
 player.position=V(0,.01,-54.4)
 await snap("theater")
 player.position=V(2.57,.01,-60.6)
 facing=-PI/2
 pitch=-.17
 await snap("projector")
 cooldown=0
 interact("project")
 await snap("puzzlefilm")
 for i in 4:
  for h in [2,1,3,2][i]:turn_film(i)
 assert(stage==8)
 flashlight=false
 await snap("screen")
 for x in RESPONSE:
  cooldown=0
  interact("aud"+str(x))
 assert(stage==9)
 flashlight=true
 pitch=0
 print("NEW WING COMPLETE")

var second_hand
var gallery=[]
var curtains=[]
var targets_lit=[]
var packed_models={}
var lower_lights=[]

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

func hospital_linen(x,z):
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 var cols=39
 for i in 27:
  for j in cols:
   var u=float(j)/38
   var w=(i-13)/13.0
   var y=.637+.017*cos(u*21+w*3)+.014*sin(u*38-w*1.6)+.016*cos(w*9+u*5)
   y-=.21*smoothstep(.71,1.,abs(w))+.12*smoothstep(.9,1.,u)
   y+=.041*(1-smoothstep(0,.1,u))
   s.set_uv(Vector2(u,w))
   s.add_vertex(V(.447-u*1.46,y,w*.517+.017*sin(11*u)))
   if i and j:
    var k=i*cols+j
    for v in [k-cols-1,k,k-cols,k-cols-1,k-1,k]:s.add_index(v)
 s.generate_normals()
 var bedding=add(self,MeshInstance3D.new(),V(x,0,z))
 bedding.mesh=s.commit()
 if x<0:bedding.rotation.y=PI
 bedding.material_override=material("denim_fabric",Color("979c92"),1.07)
 bedding.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
 var metal=material("rusty_metal_02",Color("a49176"))
 var pole=V(sign(x)*3.76,0,z+.73)
 cylinder(self,pole+Vector3.UP*.075,.203,.046,metal)
 cylinder(self,pole+Vector3.UP*1.14,.015,2.24,metal)
 cylinder(self,pole+Vector3.UP*2.19,.014,.44,metal,V(0,0,PI/2))
 var glass=material("grey_plaster",Color("cdd3bf"),.45)
 cylinder(self,pole+V(-.146,1.98,0),.071,.35,glass)
 cylinder(self,pole+V(-.146,1.776,0),.03,.071,metal)
 var cable=material("",Color("474841"))
 var old=pole+V(-.146,1.75,0)
 for n in 10:
  var t0=(n+1)*.1
  var cur=old.lerp(V(x,.67,z+.25),1./(10-n))
  cur.y=lerpf(1.75,.67,t0)-.59*sin(t0*PI)
  tube(self,old,cur,.005,cable)
  old=cur
 contact(V(x,0,z),3.7,1.68)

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
  model("cardboard_box_01",V(7.99,.186,-7.55+i*.57),i*.25)
 for i in 3:
  var p=V(2.42,3.16+i*.68,-8.62)
  tube(self,p,p+V(5.5,0,0),.041,m)

func ambience_tick(dt):
 if state=="intro":second_hand.rotation.z=-5.85-floor(timer)*TAU/60
 for i in lower_lights.size():lower_lights[i].light_energy=.87*reveal
 if state in ["door","play"]:
  for i in gallery.size():
   gallery[i].rotation.y=lerp_angle(gallery[i].rotation.y,atan2(cam.position.x-gallery[i].position.x,cam.position.z-gallery[i].position.z),minf(1,dt*1.32*reveal))
  for i in curtains.size():
   var ch=curtains[i]
   ch[0].position.y=ch[1]+.14*sin(time*.61+i)
   ch[0].rotation.y+=dt*(.03+.03*sin(i+time*.36))
 if state=="play" and stage in [2,3]:
  for i in targets_lit.size():
   targets_lit[i].material_override=material("",COLD if (grid&(1<<i)) else RED,1,1.1)


func snap(name):
 for i in 2:await get_tree().process_frame
 get_viewport().get_texture().get_image().save_jpg(OS.get_environment("LAST_AWAKE_QA")+name+".jpg",.94)

func run_test():
 if args.has("annex"):
  start_run({"version":2,"stage":4,"spins":[4,4,4],"x":0,"z":-24})
  await trial()
  get_tree().quit()
  return
 await snap("title")
 menu.visible=false
 await snap("cover")
 menu.visible=true
 start_run()
 for item in [[2,"pic"],[6,"home"],[11,"son"],[15,"mom"],[19.5,"walk"],[21.44,"close"],[24,"clock"],[28,"bed"]]:
  timer=item[0]
  await snap(item[1])
 if args.has("film"):
  get_tree().quit()
  return
 wake()
 timer=3
 veil.color.a=0
 await snap("wake")
 cooldown=0
 interact("torch")
 player.position=V(0,.04,-3.5)
 await get_tree().process_frame
 timer=1.35
 await snap("ghost")
 timer=6.55
 await snap("hall")
 player.position=V(0,.04,4)
 pitch=-.22
 await snap("chairs")
 for i in 3:
  while spins[i]%4!=0:
   cooldown=0
   interact("seat"+str(i))
 assert(stage==2)
 player.position=V(0,.04,-11)
 pitch=0
 await snap("ward")
 fuse_panel()
 await snap("puzzle")
 for i in [0,2,6,8,4]:flip(i)
 print("GRID ",grid)
 assert(stage==3)
 cooldown=0
 interact("tape")
 await snap("tape")
 for k in [2,0,3,1]:segment(k)
 assert(tapes)
 cooldown=0
 interact("pin")
 for k in "0317":digit(k)
 await trial()

 print("CHASE ",stage)
 player.position=V(0,.04,-74)
 facing=PI
 await get_tree().create_timer(1.37).timeout
 await snap("chase")
 for k in ["A","B","wedge","end"]:
  cooldown=0
  interact(k)
 assert(state=="ending")
 timer=7
 await snap("end")
 silence()
 timer=23
 await snap("done")
 main_menu()
 settings(0)
 await snap("settings")
 preset(0)
 assert(opt.shadow==0 and opt.scale==75 and opt.floor==55)
 await snap("low")
 main_menu()
 await snap("lowrender")
 credits()
 await snap("credits")
 start_run({"version":2,"stage":10,"x":0,"z":-88,"spins":[4,4,4]})
 cooldown=0
 interact("end")
 silence()
 timer=26.0
 events["still"]=true
 await get_tree().process_frame
 await get_tree().process_frame
 assert(state=="done")
 print("END RETURN ",ending_id, " ",state)
 for k in [0,1,2]:
  start_run({"version":3,"stage":10,"x":0,"z":-87,"story":{"call":1 if k==2 else 2,"copy":1,"named":1},"chair":k==1})
  cooldown=0
  interact("end")
  if gate_jobs.has(5):gate_jobs[5].kill()
  portals[5].rotation.y=1.61
  timer=3.63
  await snap("door"+str(k))
  timer=9.6
  await snap("endshot"+str(k))
  silence()
  timer=22.0
  await snap("ending"+str(k))
  print("END ",ending_id, " ",state)
 print("QA DONE")
 get_tree().quit()

var curves=JSON.parse_string(FileAccess.get_file_as_string("res://curves.json"))
var ending_id=0
var record_panel
var editing_tweens=[]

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
 var span=13.98 if opt.lang==0 else 9.55
 var u=s-span
 var beat0=3.26 if opt.lang==0 else 2.64
 var beat1=6.22 if opt.lang==0 else 4.77
 var beat2=8.69 if opt.lang==0 else 5.94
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
 var mr=face_refs[mom][1]
 bend(mr,"r-shoulder",V(wave[8],.07,-.044))
 bend(mr,"r-elbow",V(wave[9],-.05,0))
 bend(mr,"l-elbow",V(wave[11],0,.05))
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
  linen_mesh.position.y=-.224*(1-cover)+.006*sin(s*1.69)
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

func finish_start():
 hunter.visible=false
 visitor.visible=false
 stranger.visible=false
 ending_id=2 if story.get("copy",0)==1 and story.get("call",0)==1 and story.get("named",0)==1 else (1 if chair else 0)
 for n in apparitions:n.visible=false
 story["end"]=ending_id
 save("before")
 room_idx=-1
 flash_fx=0.0
 stop_mic()

func ending():
 var s=timer
 var dawn_end=ending_id>0
 if s<5.4:
  shot(V(.78,1.51,-86.34-s*.19),V(0,1.38,-90.46),47)
  if dawn_end:
   stranger.visible=s>1
   stranger.position=V(.16,0,-92.48)
   stranger.rotation.y=0
   pose(stranger,"Walk",clampf((s-1)*.86,0,2.8))
   if once("take",1.94):audio("step4",-6)
   if once("another",2.57):audio("step2",-5)
  elif s>2.42:
   portals[5].rotation.y=1.61*(1-smoothstep(2.42,3.18,s))
   if once("slam",2.84):audio("slam",0)
  veil.color=Color(1,.93,.8,smoothstep(3.45,5.18,s)) if dawn_end else Color(0,0,0,smoothstep(3.15,4.75,s))
 elif dawn_end:
  stranger.visible=false
  dawn.light_energy=1.48
  son.visible=false
  mom.visible=true
  mom.position=V(-.04,0,HOME-2.63)
  mom.rotation.y=-2.46
  home_door.rotation.y=.72
  sleeper.visible=true
  pose(sleeper,"Rest",fmod(s,2.8))
  pose(mom,"Rest",fmod(s*.9,2.8))
  expression(mom,s,[103,104,109,112],.25,.04)
  linen_mesh.scale.z=1
  linen_mesh.position.z=HOME-4.316
  linen_mesh.position.y=.007*sin(s*1.6)
  if s<8.4:shot(V(-.45,1.93,HOME-4.14),V(-1.39,.96,HOME-4.39),47)
  elif s<14.5:shot(V(-2.3,1.24,HOME-4.19),V(-.01,1.36,HOME-2.67),34)
  else:shot(V(1.21,1.5,HOME-1.11),V(-1.22,1.15,HOME-3.93),43)
  veil.color.a=maxf(1-smoothstep(5.42,6.65,s),smoothstep(18.5,20.2,s))
  if once("morning",6.23):
   sequence_voice([102,103,104,105] if ending_id==2 else [109,110,111,112])
 else:
  stranger.visible=false
  shot(V(0,1.57,10.9-.28*(s-5)),V(0,1.6,-9),63)
  veil.color.a=maxf(1-smoothstep(5.41,6.35,s),smoothstep(13,14.4,s))
  reveal=0
  if once("still",6.48):sequence_voice([106,107,108])
 if s>(20.3 if dawn_end else 14.6) and not voice.playing and queue.is_empty():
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


# Connected wings. Codes run from the south stairs towards the north exit.
var cells=[]
var unit_lights=[]
var room_idx=-1
var gates_side=[]
var cell_root
var dry_glass
var fragments=[]
var staff=[]
var monitors=[]
var feeds=[]
var routes=[]
var graph=[]
var names_ar=["المقسم","حضّانة النوم","أمن ومراقبة","الاستقبال","توزيع الإشارة","التحميض","العلاج بالموسيقى","الزيارات","مختبر الوقت","الهاتف الليلي","غرفة الإرسال","خزنة الأشرطة","التبريد","المختبر","تنقية الهواء","التعقيم","الأمانات","الأشعة","المشرحة","السجلّات","ميزان الحرارة","صمام الأمان","مكتب الطبيب","ختم الخروج"]
var names_en=["Switchboard","Sleep study","Security","Reception","Patch bay","Darkroom","Music therapy","Visiting","Time lab","Night phone","Transmitter","Tape vault","Cold store","Laboratory","Air filters","Sterilization","Lost property","X-ray","Morgue","Registry","Thermometer","Isolation","Consultant","Discharge"]
var steel3
var brass3
var ivory3
var dark3
var cyan3
func tag(i):
 return ("A" if i<12 else "B")+"%02d"%(i%12+1)

func room_name(i):
 return tag(i)+"    "+t(names_ar[i],names_en[i])

func stair_port(side,width,center,depth,height,wall,trim):
 var mid=-26.5 if side>0 else -32.5
 var x=side*width*.5
 for dir in [-1,1]:
  var end=center+dir*depth*.5
  var edge=mid+dir*1.52
  var p=(edge+end)*.5
  var length=absf(edge-end)
  box(self,V(x,height*.5,p),V(.26,height,length),wall,true)
  box(self,V(x-side*.15,.54,p),V(.09,1.08,length),trim)
  for y in [.12,1.12,height-.15]:box(self,V(x-side*.16,y,p),V(.12,.13,length),trim)
  box(self,V(x-side*.11,1.56,edge),V(.38,3.12,.15),trim)
 box(self,V(x,3.53,mid),V(.28,1.37,3.2),wall,true)
 sign3(V(x-side*.18,3.35,mid),"A   /   المراقبة    +١" if side>0 else "B   /   المشرحة    −١","A    /    OBSERVATION    +1" if side>0 else "B    /    MORGUE    -1",-side*PI/2,.0038)
 var gate=add(self,Node3D.new(),V(x,0,mid))
 for k in 14:box(gate,V(0,1.45,-1.43+.22*k),V(.056,2.9,.05),trim)
 for y in [.09,1.62,2.79]:box(gate,V(0,y,0),V(.1,.12,3),trim)
 var lock_gate=solid(self,V(.28,3,3.14),V(x,1.5,mid))
 gates_side.append([gate,lock_gate,center])

func gate_check():
 for pair in gates_side:
  var closed=stage<4
  pair[0].visible=closed
  pair[1].get_child(0).set_deferred("disabled",not closed)

func stair(side,z):
 var surface=material("concrete_floor_damaged_01",Color("867c6a"),1.9)
 var coat=material("dirty_concrete",Color("697677"),2.8)
 var height=4*side
 var ramp=solid(self,V(sqrt(65.0),.16,2.93),V(10.5*side,2*side-.046,z))
 ramp.rotation.z=atan(4.0/7)
 var x0=6
 box(self,V(side*(x0+7)*.5,-.1,z),V(7-x0,.2,3.2),surface,true)
 for i in 22:
  var k=(i+.5)/22.0
  var p=V(side*(7+k*7),height*k-.135,z)
  box(self,p,V(.324,.27,2.96),surface)
  box(self,p+V(-.142,.138,0),V(.04,.009,2.88),brass3)
  if i%5==1:
   for a in [-1,1]:box(self,p+V(0,.35,a*1.44),V(.27,.076,.031),cyan3)
 for dir in [-1,1]:
  box(self,V(side*10,height*.5+1.6,z+dir*1.56),V(8.16,8.2,.22),coat,true)
  if x0==5:box(self,V(side*5.5,1.66,z+dir*1.56),V(1.05,3.4,.22),coat,true)
  var start=V(side*7,1.0,z+dir*1.3)
  var stop=V(side*14,1.0+height,z+dir*1.3)
  tube(self,start,stop,.042,brass3)
  for a in 6:
   var p=start.lerp(stop,a*.2)
   tube(self,p,p+V(0,-.12,dir*.25),.025,steel3)
 box(self,V(side*10.4,height*.5+3.68,z),V(8.4,.26,3.2),coat).rotation.z=atan(4.0/7)
 box(self,V(side*(x0+7)*.5,3.45,z),V(7-x0,.25,3.2),coat)
 light(V(side*9.5,height*.38+2.18,z),COLD if side>0 else WARM,1.96,6.42)
 for d in [1,-1]:
  sign3(V(side*10.5,height*.5+1.57,z+1.43*d),"A    + 1" if side>0 else "B    − 1","A    + 1" if side>0 else "B    − 1",PI if d==1 else 0,.0063)

# Drawing coordinates are metres from the archive spine. The two buildings have separate envelopes.
const PLAN=[
 [25,10,34,21],[14,10,25,21],[34,17,45,28],[14,21,25,32],
 [25,21,34,32],[34,6,45,17],[14,42,28,51],[14,32,28,42],
 [28,32,39,43],[39,28,49,39],[28,43,39,54],[39,39,49,54],
 [46,12,56,27],[24,15,34,27],[24,5,34,15],[24,27,34,38],
 [34,36,46,45],[24,38,34,53],[46,27,59,39],[34,27,46,36],
 [34,17,46,27],[46,39,59,49],[34,45,46,56],[46,49,59,58]
]
const LINKS=[[3,1],[1,0],[0,4],[0,5],[3,4],[4,2],[2,5],[3,7],[7,6],[7,8],[6,10],[8,10],[8,9],[9,11],[11,10],[4,8],[2,9],
 [15,13],[15,19],[15,17],[13,14],[13,20],[20,12],[20,19],[12,18],[19,16],[19,18],[16,17],[16,22],[16,21],[18,21],[21,23],[22,23],[17,22]]
var crossings={}
var exits={}
var porches=[]
var exterior
var pane
var brushed
var maroon
var bone
var placard
var unit_approach=[]
var trays=[]
var foreground=[]
var optional_props={}
var nodes_by_room=[]
var entry_for=[3,15]
var wards=[]
var lower_landing=Vector3(-19,-4,-32.5)
func plan_pt(i,x,y,z):return V(x if i<12 else -x,4+y if i<12 else -4+y,-z)
func room_from(pos):
 if absf(pos.x)<13.97:return -1
 for i in range(0 if pos.x>0 else 12,12 if pos.x>0 else 24):
  var r=PLAN[i]
  var u=absf(pos.x)
  if u>=r[0] and u<=r[2] and -pos.z>=r[1] and -pos.z<=r[3]:return i
 return -1
func side_point(i,d,s,y=0.0):
 var r=PLAN[i]
 return plan_pt(i,r[d] if d%2==0 else s,y,s if d%2==0 else r[d])
func inlet(i,d):
 return [V(1 if i<12 else -1,0,0),Vector3.FORWARD,V(-1 if i<12 else 1,0,0),Vector3.BACK][d]
func unit_length(i,d):
 var r=PLAN[i]
 return r[3-d%2]-r[1-d%2]
func door_normal(n):return atan2(n.x,n.z)
func edge_size(n,w,h,d):return V(abs(n.z)*w+abs(n.x)*d,h,abs(n.x)*w+abs(n.z)*d)
func border(p,n,l,m,b):
 if l<.008:return
 box(self,p+V(0,2,0),edge_size(n,l,4,.21),m,true)
 box(self,p+V(0,.54,0),edge_size(n,l,1.08,.246),b)
 for y in [.11,1.08,3.83]:box(self,p+V(0,y,0),edge_size(n,l,.096,.296),steel3)
func label_over(p,n,i):
 var a=door_normal(n)
 box(self,p+V(0,3.21,0)+n*.149,edge_size(n,2.52,.484,.086),placard)
 var text=sign3(p+V(0,3.22,0)+n*.202,tag(i)+"   "+names_ar[i],tag(i)+"   "+names_en[i],a,.0031,Color("d9e3cb"))
 text.outline_size=1
 box(self,p+V(0,3.48,0)+n*.192,edge_size(n,2.52,.034,.077),cyan3 if i<12 else material("",WARM,1,.95))
func threshold(p,n,from_id,to_id,w,m):
 var right=n.cross(Vector3.UP)
 var trim=material("rusty_painted_metal",Color("668789") if from_id<12 else Color("895845"),1.1)
 box(self,p+V(0,3.40,0),edge_size(n,w*2,1.20,.214),m,true)
 for j in [-1,1]:
  var a=p+right*j*w
  box(self,a+V(0,1.411,0),edge_size(n,.15,2.822,.38),trim)
  box(self,a+V(0,.37,0),edge_size(n,.171,.74,.392),brushed)
  for y in [.28,1.43,2.51]:box(self,a-right*j*.083+V(0,y,0),edge_size(n,.044,.16,.133),brass3)
 box(self,p+V(0,2.793,0),edge_size(n,w*2+.16,.167,.381),trim)
 box(self,p+V(0,.012,0),edge_size(n,w*2.08,.017,.32),brushed)
 if to_id>=0:label_over(p,n,to_id)
 else:
  var dir=p+n*.17+V(0,3.22,0)
  sign3(dir,"الأرشيف   •   خروج","EXIT   /   ARCHIVE",door_normal(n),.0035,COLD)
 label_over(p,-n,from_id)
func window_bay(p,n,w,m,b):
 var v=n.cross(Vector3.UP)
 box(self,p+V(0,.473,0),edge_size(n,w,.946,.21),b,true)
 box(self,p+V(0,3.696,0),edge_size(n,w,.608,.21),m,true)
 box(self,p+V(0,.971,0)+n*.113,edge_size(n,w+.16,.104,.53),ivory3)
 solid(self,edge_size(n,w,2.4,.15),p+V(0,2.2,0))
 var glass=box(self,p+V(0,2.2,0),edge_size(n,w,2.44,.01),pane)
 glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for u in [-.5,-.25,0,.25,.5]:
  box(self,p+v*u*w+V(0,2.19,0),edge_size(n,.072,2.44,.17),steel3)
 for y in [1.01,2.84,3.37]:
  box(self,p+V(0,y,0),edge_size(n,w,.07,.18),steel3)
 tube(self,p+V(0,3.51,0)-v*w*.514+n*.18,p+V(0,3.51,0)+v*w*.514+n*.18,.026,brass3)
 for j in 6:
  var blind=box(self,p+n*.16+V(0,3.33-.081*j,0),edge_size(n,w-.065,.031,.127),ivory3)
  blind.quaternion=Quaternion(v,.62+j*.04)
 light(p+n*.94+V(0,2.48,0),Color("83b8f1"),1.84,5.75)
 wards.append([p,n])
func wall_interval(i,d,l,r,owner,wall,base):
 var n=inlet(i,d)
 var centre=(l+r)*.5
 var pt=side_point(i,d,centre)
 var span=r-l
 if owner>=0 and owner<i:return
 if owner>=0 and owner in graph[i] or owner==-2:
  var half=1.48 if owner==-2 else 1.12 if i<12 else 1.29
  var w=span*.5-half
  for s in [-1,1]:border(side_point(i,d,centre+s*(half+w*.5)),n,w,wall,base)
  threshold(pt,n,i,owner,half,wall)
  if owner==-2:exits[i]=pt
  else:
   crossings[Vector2i(i,owner)]=pt
   crossings[Vector2i(owner,i)]=pt
 elif owner==-1 and span>6.0 and ((d==2 or d==1 or d==3) and i not in [5,11,12,18,21,23] or [i,d] in [[6,0],[17,0],[13,0],[1,0],[22,3],[9,2]]):
  var w=minf(5.65,span*.58)
  window_bay(pt,n,w,wall,base)
  for s in [-1,1]:border(side_point(i,d,centre+s*(w+span)*.25),n,(span-w)*.5,wall,base)
 else:border(pt,n,span,wall,base)
func perimeter(i,d,wall,base):
 var r=PLAN[i]
 var low=1-d%2
 var spans=[]
 for j in range(0 if i<12 else 12,12 if i<12 else 24):
  if i==j:continue
  var q=PLAN[j]
  if q[(d+2)%4]!=r[d]:continue
  var l=maxi(r[low],q[low])
  var h=mini(r[low+2],q[low+2])
  if h>l:spans.append([float(l),float(h),j])
 if i in [3,15] and d==0:spans.append([float(r[1]),float(r[3]),-2])
 spans.sort_custom(func(a,b):return a[0]<b[0])
 var prev_edge=float(r[low])
 for band in spans:
  if band[0]>prev_edge:wall_interval(i,d,prev_edge,band[0],-1,wall,base)
  wall_interval(i,d,band[0],band[1],band[2],wall,base)
  prev_edge=band[1]
 if prev_edge<r[low+2]:wall_interval(i,d,prev_edge,r[low+2],-1,wall,base)
func bridge_gallery():
 var wall=material("white_plaster_rough_01",Color("8f9690"),2.6)
 box(self,lower_landing-V(0,.124,0),V(10,.248,4.84),material("dirty_tiles",Color("799297"),2.88),true)
 box(self,lower_landing+V(0,4.11,0),V(10,.22,4.84),wall)
 for k in [-1,1]:
  var p=lower_landing+V(0,0,2.35*k)
  var n=V(0,0,-k)
  window_bay(p,n,7.46,wall,steel3)
  for j in [-1,1]:border(p+V(j*4.365,0,0),n,1.27,wall,steel3)
  border(lower_landing+V(5,0,k*1.912),Vector3.LEFT,.902,wall,steel3)
  tube(self,p+V(-4.99,.84,-k*.215),p+V(4.99,.84,-k*.215),.047,brushed)
 for j in [-1,1]:
  box(self,lower_landing+V(0,3.89,j*1.74),V(10,.181,.22),steel3)
  box(self,lower_landing+V(0,3.773,j*1.74),V(9,.04,.08),cyan3)
 model("wheelchair_01",lower_landing+V(2.94,0,-1.55),-.48)
 solid(self,V(.89,1,1),lower_landing+V(2.94,.5,-1.55))
 sign3(lower_landing+V(.42,3.08,0),"مبنى الطب الشرعي","FORENSIC MEDICINE",PI/2,.0061,Color("d3c8a9"))
 box(self,lower_landing+V(.35,3.11,0),V(.11,.75,3.84),placard)
 for j in [-1,1]:tube(self,lower_landing+V(.35,3.42,j*1.33),lower_landing+V(.35,4,j*1.33),.018,steel3)
func build_floor():
 steel3=material("rusty_metal_02",Color("66665c"),1.25)
 brass3=material("rusty_metal_02",Color("c49a68"),.65)
 ivory3=material("white_plaster_rough_01",Color("ccc5ab"),1.45)
 dark3=material("brown_leather",Color("322922"),1.36)
 cyan3=material("",Color("9ee6d7"),1,1.32)
 placard=material("",Color("102126"),1,.14)
 bone=material("dirty_tiles",Color("acc8be"),1.08)
 brushed=matte3("8c9a9e",.56,.36)
 maroon=material("brown_leather",Color("8e1919"),.22)
 pane=ShaderMaterial.new()
 pane.shader=load("res://art/rain.gdshader")
 for i in 24:
  var r=PLAN[i]
  cells.append(plan_pt(i,(r[0]+r[2])*.5,0,(r[1]+r[3])*.5))
  graph.append([])
 for edge in LINKS:
  graph[edge[0]].append(edge[1])
  graph[edge[1]].append(edge[0])
 stair(1,-26.5)
 stair(-1,-32.5)
 bridge_gallery()
 for i in 24:
  var p=cells[i]
  var h=unit_length(i,0)
  var w=unit_length(i,1)
  var clinic=i>=12
  var wall=material(["blue_plaster_weathered","worn_plaster_wall","grey_plaster","dirty_concrete"][i%4],Color("adb1a0") if not clinic else Color("91a5a7"),2.8)
  var base=material("old_wood_floor" if not clinic else "dirty_tiles",Color("66564a") if not clinic else Color("688884"),2.25)
  var floor3=material(("dirty_carpet" if i in [6,7,9] else "herringbone_parquet") if not clinic else ("dirty_tiles" if i not in [12,14,21] else "concrete_floor_damaged_01"),Color("94938a"),2.8)
  box(self,p+V(0,-.139,0),V(w,.278,h),floor3,true)
  box(self,p+V(0,4.1,0),V(w,.2,h),material("grey_plaster",Color("9c9b8c"),1.9))
  for d in 4:perimeter(i,d,wall,base)
  fit_lights(i,p,w,h,base)
 for i in 24:
  var first=get_child_count()
  install(i)
  for k in range(first,get_child_count()):
   var node=get_child(k)
   if node is Node3D:node.set_meta("sector",i)
 for i in [3,20,8]:
  var lens=cells[i]+V(-2.7,3.06,3.7)
  var eye=model("security_camera_01",lens,-.8)
  if i==8:eye.rotation.z=1.1
  else:
   box(self,lens+V(.09,-.13,-.11),V(.072,.059,.059),material("",RED,1,1.57))
   feeds.append(lens+V(.36,-.35,-.67))
   var pos=cells[i]+V(-2.18,2.51,-2.62)
   box(self,pos,V(1.38,.85,.063),placard)
   for x in [-.51,.51]:tube(self,pos+V(x,.412,0),pos+V(x,1.49,0),.017,brass3)
   var number="61" if i==3 else "84"
   sign3(pos+V(0,0,.039),number,number,0,.0105,Color.WHITE)
   light(pos+V(0,.23,.62),WARM,.89,2.1)
 dry_glass=model("antique_ceramic_vase_01",cells[4]+V(-2.38,.02,2.18),.16,2.56)
 for i in [4,19]:
  var listener=actor("doctor",cells[i],0,1.045)
  listener.visible=false
  staff.append(listener)
  conceal_orderly(listener)
  routes.append({})


func fit_lights(i,p,w,h,base):
 var colour=[Color("b1dcde"),WARM,Color("9fd5c7"),Color("f7c486")][i%4]
 if i==5:colour=Color("f35342")
 if i in [12,18,17,20]:colour=Color("88b9f4")
 if i>=12:
  for a in range(1,int(w/1.26)):
   box(self,p+V(-w*.5+a*1.26,3.966,0),V(.02,.047,h),steel3)
  for a in range(1,int(h/1.26)):
   box(self,p+V(0,3.973,-h*.5+a*1.26),V(w,.036,.027),steel3)
  for r in [-.46,.46]:
   var spot3=p+V(r*w*.68,3.56,0)
   tube(self,spot3+V(0,0,-h*.48),spot3+V(0,0,h*.48),.075,brushed)
   for dir in [-1,1]:
    var k=spot3+V(0,0,h*.26*dir)
    cylinder(self,k,.091,.22,steel3,V(PI/2,0,0))
    tube(self,k,k+V(0,.438,0),.019,steel3)
  for d in [-1,1]:
   var bar=p+V(0,3.645,1.9*d)
   box(self,bar,V(2.48,.14,.53),steel3)
   for j in [-1,1]:
    tube(self,bar+V(j*.94,0,0),bar+V(j*.94,.352,0),.019,steel3)
    tube(self,bar+V(-1.12,-.09,.12*j),bar+V(1.12,-.09,.12*j),.046,cyan3 if d==1 or i%3==0 else ivory3)
 else:
  for d in [-1,1]:
   box(self,p+V(0,3.83,d*h*.28),V(w,.28,.23),base)
  model("hanging_industrial_lamp" if i%2 else "caged_hanging_light",p+V(0,3.994,0),0,.86)
 light(p+V(0,2.88,0),colour,2.78,7.77,true)
func spot_free(i,p,radius):
 var from=cells[i]
 var links=[]
 for adj in graph[i]:links.append(crossings[Vector2i(i,adj)])
 if i in exits:links.append(exits[i])
 for q in links:
  if Geometry3D.get_closest_point_to_segment(p,from,q).distance_to(p)<radius+.63:return false
  if p.distance_to(q)<radius+1.47:return false
 for spot3 in foreground:
  if p.distance_to(spot3[0])<radius+spot3[1]+.17:return false
 return true
func fixture(i,d0,width,depth,preferred=0.):
 var p=cells[i]
 var rr=Vector2(width,depth).length()*.5
 var option
 var max_score=-10000.
 for dd in [d0,(d0+2)%4,(d0+1)%4,(d0+3)%4]:
  var n=inlet(i,dd)
  var edge=p-n*(unit_length(i,1-dd%2)*.5-.26-depth*.5)
  var allowed=unit_length(i,dd)*.5-width*.5-.38
  for s in [preferred,-preferred,-.95,.95,-.66,.66,0.]:
   var aim=edge+n.cross(Vector3.UP)*s*allowed
   if not spot_free(i,aim,rr):continue
   var score=(3 if dd==d0 else 0)-absf(preferred-s)
   for wp in wards:
    if wp[0].distance_to(aim)<2.36:score-=1.4
   if score>max_score:option=[aim,n];max_score=score
 if not option:return null
 var obj=add(self,Node3D.new(),option[0])
 obj.rotation.y=door_normal(option[1])
 foreground.append([option[0],rr])
 solid(obj,V(width,1.61,depth),V(0,.8,0))
 contact(Vector3.ZERO,width*1.44,depth*2.35,obj)
 return obj
func handle_small(parent,at,length):
 box(parent,at,V(length,.027,.037),brushed)
 for j in [-1,1]:box(parent,at+V(length*.46*j,0,-.041),V(.032,.032,.088),steel3)
func bench(obj,w,top):
 box(obj,V(0,.929,0),V(w,.093,1.0),top)
 for j in [-1,1]:
  var v=V(j*(w*.5-.286),.45,0)
  box(obj,v,V(.516,.90,.823),steel3)
  for r in 3:
   box(obj,v+V(0,.27*r-.229,.429),V(.483,.25,.056),top)
   handle_small(obj,v+V(0,.27*r-.178,.497),.22)
 box(obj,V(0,.63,-.35),V(w-.16,.52,.057),steel3)
func station_setup(i):
 var side=[1,3,2,2,0,1,1,3,2,2,0,3,0,1,1,2,2,0,3,0,2,3,3,1][i]
 var obj=fixture(i,side,2.36,1.04,[-.84,.77,.13][i%3])
 if not obj:push_error("No station "+tag(i));return
 var p=obj.position
 var n=obj.basis.z
 var top=material("wood_floor",Color("a58661"),1.25) if i<12 else brushed
 var examine=1.28
 if i in [0,4,8,10,14,20,21]:
  box(obj,V(0,1.12,-.236),V(2.03,2.24,.51),material("rusty_painted_metal",Color("6b897f"),1.3))
  box(obj,V(0,1.37,.07),V(1.83,1.35,.124),steel3)
  for x in 3:
   var a=V((x-1)*.52,1.718,.152)
   cylinder(obj,a,.176,.085,brushed,V(PI/2,0,0))
   cylinder(obj,a+V(0,0,.048),.151,.016,ivory3,V(PI/2,0,0))
   box(obj,a+V(0,0,.062),V(.014,.242,.01),maroon).rotation.z=i*.6+x
   for y in 4:
    var b=a+V(-.12+.071*y,-.417,.014)
    cylinder(obj,b,.022,.09,cyan3 if y%2==0 else maroon,V(PI/2,0,0),10)
    box(obj,b+V(0,-.185,.026),V(.034,.12,.064),brass3).rotation.x=.45 if y%2 else -.45
  for k in 4:
   tube(obj,V(-.76+k*.48,2.2,-.25),V(-.76+k*.48,3.944,-.25),.037,steel3)
  examine=1.49
 elif i==18:
  freezer(obj,2,3,1)
  examine=1.39
 else:
  bench(obj,2.36,top)
  var prop_id=["","binder_notebook","security_camera_01","vintage_radio_transceiver","","hanging_picture_frame_01","portable_cassette_player","binder_notebook","","vintage_telephone_wall_clock","","filmstrip_projector_8mm","metal_toolbox","vintage_electric_kettle","","metal_toolbox","vintage_suitcase","binder_notebook","","binder_notebook","","","binder_notebook","metal_toolbox"][i]
  if i==2:
   tv_set(obj,V(0,.976,0))
  elif i==9:
   model(prop_id,V(0,1.21,-.37),0,1.27,obj)
   box(obj,V(0,1.49,-.505),V(1.09,1,.084),top)
  elif i==17:
   radiograph(obj,V(0,1.6,-.294))
  elif i==13:
   for j in 2:
    cylinder(obj,V(j*.58-.29,1.18,0),.155-.03*j,.42,brushed)
    sign3(V(j*.58-.29,1.22,.164),["5 L","3 L"][j],["5 L","3 L"][j],0,.002,Color.WHITE,obj)
  else:model(prop_id,V(.03,.984,.046),-.12,1.48 if prop_id in ["binder_notebook","portable_cassette_player"] else .86,obj)
  model("desk_lamp_arm_01",V(-.811,.992,-.09),.78,.728,obj)
  for k in 4:box(obj,V(.71,.985+.006*k,.03),V(.254,.006,.326),ivory3).rotation.y=.19*k
 var plaque=V(0,2.563,-.412)
 box(obj,plaque,V(1.53,.39,.083),placard)
 sign3(plaque+V(0,.009,.05),tag(i),tag(i),0,.0053,GOLD,obj)
 box(obj,plaque+V(-.638,0,.059),V(.063,.21,.03),material("",WARM,1,1.32))
 unit_lights.append(light(p+n*.814+V(0,2.08,0),WARM,1.78,4.36))
 unit_approach.append(p+n*1.849+V(0,.026,0))
 interactable("unit"+str(i),p+n*.29+V(0,examine,0),"فحص    "+tag(i),"Inspect   "+tag(i))
func tv_set(obj,v):
 box(obj,v+V(0,.368,0),V(.98,.736,.64),dark3)
 box(obj,v+V(-.082,.384,.323),V(.732,.554,.044),steel3)
 var crt=box(obj,v+V(-.082,.384,.349),V(.673,.508,.024),material("",Color("162b30"),1,.58))
 for j in 2:cylinder(obj,v+V(.376,.545-.16*j,.344),.046,.058,brushed,V(PI/2,0,0),16)
 for j in 6:box(obj,v+V(.374,.107+j*.025,.33),V(.139,.012,.02),steel3)
 for d in [-1,1]:tube(obj,v+V(0,.72,0),v+V(.42*d,1.21,0),.008,brushed)
 return crt
func freezer(parent,rows,cols,ajar):
 var steel=matte3("8c999b",.48,.435)
 var w=cols*.933
 box(parent,V(0,1.18,-.34),V(w+.12,2.36,.41),steel3)
 box(parent,V(0,2.377,-.025),V(w+.23,.097,1.16),steel)
 for h in rows:
  for j in cols:
   var center=V((j-(cols-1)*.5)*.933,.463+h*.734,.158)
   box(parent,center,V(.911,.705,.57),steel)
   var shut=j+h*cols!=ajar
   if not shut:
    box(parent,center+V(0,0,.299),V(.821,.612,.055),material("",Color("0a0c0f")))
    var pull=center+V(0,-.21,.863)
    box(parent,pull,V(.746,.071,1.09),steel)
    for k in [-1,1]:box(parent,pull+V(k*.354,.068,0),V(.026,.131,1.08),brushed)
    for k in 29:
     var stain=cylinder(parent,pull+V(rng.randf_range(-.21,.17),.039,rng.randf_range(-.41,.4)),rng.randf_range(.017,.108),.0025+.0001*k,maroon,Vector3.ZERO,10)
     stain.scale.z=rng.randf_range(.45,1.5)
   var plate=center+V(0,0,.302 if shut else 1.253)
   box(parent,plate,V(.824,.612,.093),steel3)
   box(parent,plate+V(0,0,.052),V(.795,.58,.041),steel)
   handle_small(parent,plate+V(.132,.093,.141),.286)
   box(parent,plate+V(-.22,-.096,.089),V(.218,.11,.013),ivory3)
   var num=str(10+j+h*cols)
   sign3(plate+V(-.22,-.096,.098),num,num,0,.00197,Color("471d16"),parent).outline_size=0
   for k in [-1,1]:box(parent,plate+V(-.39,k*.199,.089),V(.053,.102,.049),brass3)
   if not shut:
    solid(parent,V(.82,.78,1.01),center+V(0,0,.94))
    for k in 11:
     box(parent,plate+V(.09+.016*k,-.106,.084+k*.00012),V(.012,rng.randf_range(.043,.332),.008),maroon)
    for j2 in 15:
     var pool=cylinder(parent,V(center.x+rng.randf_range(-.42,.51),.004+j2*.0004,1.78+rng.randf_range(-.27,.41)),rng.randf_range(.024,.121),.002,maroon,Vector3.ZERO,9)
     pool.scale.z=.72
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
func equip_room(i,kind,d,width=2.61,depth=1.1,s=.79):
 var obj=fixture(i,d,width,depth,s)
 if not obj:return
 var v=Vector3.ZERO
 match kind:
  "chill":freezer(obj,3,3,i%3+3)
  "gurney","autopsy":
   box(obj,V(0,.891,0),V(2.41,.12,1.02),brushed)
   box(obj,V(0,.965,0),V(2.25,.04,.89),ivory3 if kind=="gurney" else steel3)
   for x in [-1,1]:
    for z in [-1,1]:
     var c=V(.968*x,.1,.414*z)
     tube(obj,c,c+V(0,.77,0),.046,brushed)
     ring(obj,c,.087,.032,dark3)
    tube(obj,V(1.18*x,.96,-.48),V(1.18*x,.96,.48),.032,brushed)
   if kind=="autopsy":
    var b=V(.26,2.29,-.25)
    tube(obj,b,b+V(0,1.71,0),.058,steel3)
    cylinder(obj,b,.43,.112,brushed)
    for k in 6:cylinder(obj,b+V(.279*cos(k*TAU/6),-.079,.279*sin(k*TAU/6)),.111,.048,cyan3)
    cylinder(obj,V(.692,.999,0),.097,.019,dark3)
    for k in 12:cylinder(obj,V(-.33+k*.052,.993+.0007*k,.04+sin(k*.56)*.084),.136,.008,maroon)
    model("pipe_wrench",V(-.74,.989,.15),.53,.73,obj)
   else:
    box(obj,V(0,1.046,0),V(1.97,.112,.778),bone)
    box(obj,V(-.71,1.169,0),V(.47,.153,.721),ivory3)
    tube(obj,V(.903,.96,-.422),V(.903,2.39,-.422),.019,brushed)
    box(obj,V(.895,2.16,-.421),V(.13,.239,.088),ivory3)
  "filing","personal","supplies":
   for x in [-.64,.64]:
    model("wooden_bookshelf_worn",V(x,0,-.28),0,1.12,obj)
    for h in 4:
     model("vintage_suitcase" if kind=="personal" and h==0 else "cardboard_box_01" if kind=="supplies" or h==2 else "book_encyclopedia_set_01",V(x-.17,.13+.427*h,-.18),h*.026,.79,obj)
  "vent","disinfect":
   for x in [-.73,0,.73]:
    cylinder(obj,V(x,1.32,0),.331,2.62,bone if kind=="disinfect" else steel3)
    for h in [.22,2.39]:cylinder(obj,V(x,h,0),.354,.094,brushed)
    tube(obj,V(x,2.6,0),V(x,3.96,0),.094,brass3)
    ring(obj,V(x,1.39,.37),.147,.022,maroon)
    box(obj,V(x,1.39,.37),V(.31,.03,.021),maroon)
  "booth","piano":
   bench(obj,2.38,material("wood_floor",Color("744f37")))
   box(obj,V(0,1.36,-.31),V(2.32,.834,.226),dark3)
   for j in 24:
    box(obj,V(-1.049+.089*j,1.018,.16),V(.083,.068,.47),ivory3)
    if j%7 in [1,2,4,5,6]:box(obj,V(-1.092+.089*j,1.074,.039),V(.043,.057,.27),dark3)
   model("binder_notebook",V(.19,1.806,-.31),0,1.2,obj)
  "sofa","family":
   model("modern_arm_chair_01",V(.797,0,0),-.35,.91,obj)
   model("modern_arm_chair_01",V(-.797,0,0),.37,.91,obj)
   model("side_table_01",V(0,0,.097),0,.86,obj)
   model("antique_ceramic_vase_01",V(0,.487,0),0,.92,obj)
  "bench":
   for x in [-.83,0,.83]:model("dining_chair_02",V(x,0,0),x*.12,1.08,obj)
  "signal","security":
   bench(obj,2.39,steel3)
   tv_set(obj,V(-.561,.98,0))
   tv_set(obj,V(.558,.98,0))
   if i==2:tv_set(obj,V(0,1.74,0))
  "xr":radiograph(obj,V(0,1.7,-.43));model("wheelchair_01",V(.42,0,0),-.57,.92,obj)
  "lab","sinks":
   bench(obj,2.44,bone)
   for j in [-.69,0,.69]:
    cylinder(obj,V(j,.992,.08),.254,.026,steel3)
    tube(obj,V(j,1,-.28),V(j,1.33,-.28),.026,brushed)
    tube(obj,V(j,1.33,-.28),V(j,1.33,.012),.026,brushed)
    cylinder(obj,V(j+.181,1.123,-.25),.059,.297,maroon)
  "engine":
   model("portable_generator",V(.331,0,0),0,1.16,obj)
   model("metal_toolbox",V(-.83,0,0),.14,.91,obj)
  "film","photo":
   bench(obj,2.36,dark3)
   model("filmstrip_projector_8mm",V(.51,.983,0),0,1.1,obj)
   for j in 5:box(obj,V(-.64+.052*j,1.012+.014*j,.123),V(.24,.026,.29),ivory3).rotation.y=j*.27
   tube(obj,V(-1.08,2.41,-.33),V(1.08,2.41,-.33),.009,steel3)
   for j in 6:
    box(obj,V(j*.341-.866,2.211,-.33),V(.267,.369,.012),dark3)
    box(obj,V(j*.341-.866,2.211,-.319),V(.211,.298,.012),ivory3)
  "time":
   model("vintage_grandfather_clock_01",V(0,0,-.15),0,1.21,obj)
   for k in [-1,1]:model("wall_clock",V(.789*k,1.87,-.57),0,1.39,obj)
  "radio","work","phone":
   bench(obj,2.35,dark3)
   model("vintage_radio_transceiver",V(-.47,.983,0),0,1.3,obj)
   model("vintage_electric_kettle",V(.68,.982,0),0,1.41,obj)
   model("portable_cassette_player",V(.26,.985,.18),-.31,1.47,obj)
# Freestanding bays leave a clear line from every door to the central circulation zone.
func island(i,idx):
 var p=cells[i]
 var w=unit_length(i,1)
 var h=unit_length(i,0)
 var side=1 if i<12 else -1
 var rr=1.15 if idx==0 else .76
 var a=Vector3.ZERO
 var merit=-100.
 for z in range(-5,6):
  for x in range(-5,6):
   var offset=V(x*.74,0,z*.74)
   if offset.length()<2.45 or absf(offset.x)+rr+.44>w*.5 or absf(offset.z)+rr+.44>h*.5:continue
   var where=p+offset
   if i in [3,20,8] and offset.distance_to(V(-2.56,0,2.88))<1.78:continue
   if i==4 and offset.distance_to(V(-2.38,0,2.18))<1.5:continue
   if i==8 and offset.distance_to(V(2.84,0,1.94))<1.71:continue
   if i==18 and offset.distance_to(V(-1.85,0,1.804))<1.25:continue
   var work=unit_approach[i]
   work.y=p.y
   if Geometry3D.get_closest_point_to_segment(where,p,work).distance_to(where)<rr+.9:continue
   if not spot_free(i,where,rr):continue
   var value=sin(atan2(offset.x,offset.z)+i*2.35)-absf(offset.length()-3.04)*.35
   if value>merit:a=where;merit=value
 if merit< -80:return
 var obj=add(self,Node3D.new(),a)
 var aim=(p-a).normalized()
 obj.rotation.y=atan2(aim.x,aim.z)+(.047 if idx==0 else -.18)
 foreground.append([a,rr])
 contact(Vector3.ZERO,rr*2.8,rr*2.24,obj)
 if idx==1:
  if i%4==0:
   model("wheelchair_01",Vector3.ZERO,.21,.97,obj)
   solid(obj,V(.91,1.16,1.16),V(0,.58,0))
  elif i%4==1:
   model("vintage_suitcase",Vector3.ZERO,-.42,.85,obj)
   model("cardboard_box_01",V(.341,.03,.456),.15,.84,obj)
   solid(obj,V(.83,.63,.89),V(0,.31,0))
  else:
   cart(obj,i)
  return
 if i in [1,7,17,18,22,12]:
  # Folding privacy screen: alternate the angle of the fabric and give it real depth.
  var fabric=material("denim_fabric",Color("729c93") if i>=12 else Color("bba79b"),.87)
  solid(obj,V(1.91,1.92,.56),V(0,.961,0))
  for j in [-1,0,1]:
   var piece=add(obj,Node3D.new(),V(j*.62,0,abs(j)*.103))
   piece.rotation.y=-j*.33
   for y in [.41,1.85]:
    tube(piece,V(-.32,y,0),V(.32,y,0),.023,brushed)
   for k in 9:
    var pleat=box(piece,V(-.275+k*.069,1.14,.021*sin(k*2.01)),V(.085,1.379,.015),fabric)
    pleat.rotation.y=.47*sin(.77+k*2.1)
   tube(piece,V(.31,.09,0),V(.31,1.88,0),.024,brushed)
   tube(piece,V(.31,.087,-.236),V(.31,.087,.236),.023,steel3)
   for k in [-1,1]:ring(piece,V(.31,.069,k*.211),.053,.014,dark3)
   tube(piece,V(-.31,.41,0),V(-.31,1.88,0),.019,brushed)
 elif i in [2,3,9,16,19,23]:
  var wood=material("brown_planks_03",Color("745235"),1.41)
  solid(obj,V(2.11,1.191,.871),V(0,.596,0))
  box(obj,V(0,.544,0),V(2.06,1.09,.79),wood)
  box(obj,V(0,1.131,0),V(2.18,.086,.924),ivory3)
  for j in 17:box(obj,V(-.96+.12*j,.559,.411),V(.041,.862,.037),brass3)
  for j in [-1,1]:tube(obj,V(j*.976,1.21,-.202),V(j*.976,2.425,-.202),.024,brushed)
  box(obj,V(0,1.925,-.202),V(1.927,.957,.024),pane)
  box(obj,V(0,2.43,-.202),V(2.03,.047,.061),brushed)
  model("binder_notebook",V(.341,1.186,.088),.165,1.35,obj)
  model("desk_lamp_arm_01",V(-.585,1.195,.021),1.16,.727,obj)
  for j in 4:model("book_encyclopedia_set_01",V(-.071+j*.182,1.174,-.34),.03,.35,obj)
  light(a+obj.basis.z*.41-obj.basis.x*.59+V(0,1.69,0),WARM,1.126,3.21)
 elif i in [0,4,10,14,20,21]:
  solid(obj,V(1.364,2.12,1.32),V(0,1.06,0))
  box(obj,V(0,2,0),V(.91,4,.91),bone if i>=12 else ivory3)
  for k in [0,PI/2,PI,3*PI/2]:
   var mount=add(obj,Node3D.new())
   mount.rotation.y=k
   for j in [-1,1]:tube(mount,V(.31*j,0,.49),V(.31*j,3.98,.49),.042,brass3)
   box(mount,V(0,1.607,.51),V(.443,.754,.21),steel3)
   for r in 5:box(mount,V(0,1.36+r*.073,.624),V(.316,.029,.035),dark3)
   cylinder(mount,V(.107,1.867,.639),.044,.023,cyan3,V(PI/2,0,0))
 else:
  cart(obj,i)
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
func morgue_detail():
 for i in [12,18,21]:
  var p=cells[i]
  var a=items["unit"+str(i)][0]
  var dir=p-a
  dir.y=0
  var perp=dir.normalized().cross(Vector3.UP)
  for j in 27:
   var bloodspot=p-dir.normalized()*(j*.099-.96)+perp*(rng.randf_range(-.253,.189)+.33*sin(j*.46))
   var rad=.012+.064*pow(absf(sin(.37*j)),4)
   var blot=cylinder(self,bloodspot+V(0,.009+.00012*j,0),rad,.002,maroon,Vector3.ZERO,10)
   blot.scale.z=rng.randf_range(.51,1.82)
  for k in [-1,1]:
   for j in 4:
    var drain=box(self,p+V(.155*k,.006,-.04*j),V(.236,.003,.021),steel3)
    drain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func install(i):
 foreground.clear()
 station_setup(i)
 var list=[
 ["radio","signal","time"],["gurney","gurney","xr"],["security","filing","work"],["bench","sofa","filing"],["engine","signal","vent"],["film","lab","photo"],
 ["piano","bench","radio"],["family","bench","time"],["time","signal","gurney"],["phone","family","personal"],["signal","engine","radio"],["photo","filing","film"],
 ["chill","chill","gurney"],["lab","sinks","supplies"],["vent","engine","vent"],["sinks","disinfect","supplies"],["personal","filing","bench"],["xr","gurney","xr"],
 ["chill","autopsy","chill"],["filing","work","filing"],["lab","vent","supplies"],["engine","disinfect","vent"],["work","family","filing"],["bench","filing","phone"]
 ][i]
 for j in 3:
  var is_cold=list[j]=="chill"
  equip_room(i,list[j],(i+j)%4,3.05 if is_cold else 2.64,1.58 if is_cold else 1.17,.93 if j%2==0 else -.95)
 if i in [3,7,12,16,18,22,23]:equip_room(i,"gurney" if i in [12,18] else "personal",(i+1)%4)
 if i in [3,6,9,17,20,23]:
  var q=fixture(i,1,1.21,1.09)
  if q:
   model("drawer_cabinet",Vector3.ZERO,0,.92,q)
   model("alarm_clock_01",V(0,1.61,0),0,1.02,q)
 island(i,0)
 if i in [1,3,5,7,9,11,12,13,14,15,16,17,18,19,21,22,23]:island(i,1)
 for j in 7:
  var pt=cells[i]+V(rng.randf_range(-3.31,3.26),.005+j*.00048,rng.randf_range(-3.67,3.67))
  var sheet=box(self,pt,V(.194,.003,.258),ivory3 if j%3 or i<12 else maroon)
  sheet.rotation.y=rng.randf_range(-PI,PI)
  sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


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
  var p=V(-18,-6.51,-18-i*28)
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


var story={}
var pending=-1
var board=[]
var input3=""
var active_end=false
var gear=0
var light_color=Color("ffefd1")
var flash_fx=0.0
var noise=0.
var tone_player
var feed_view
var feed_cam
var channel_index=0
var danger=0.0
var chased=0.0
var active_listener=-1
var door_msg
var last_room=-1
var artifact
var status_bar
var performance
var tube_source
var hostile=false
var new_tweens=[]
var last_clue=""
var text_hint
var tower_from=-1
const REQUIRES={0:[3,1],2:[4],4:[3],5:[2],6:[7],8:[1,7],9:[0,8],10:[4,6],11:[9,10,5],12:[20],13:[15],14:[13],16:[19],17:[15],18:[17,16],20:[15],21:[14,12],22:[18,19],23:[22,21]}
const VISIT=[[41],[39,40],[38],[34],[44],[116,117],[57,58],[47,48],[120],[35],[122],[52,53],[65],[66],[81],[36],[67],[71],[72],[74,75],[46],[83],[76],[127]]
const HEARD=[[42],[43],[54],[41],[45],[59,60],[50],[51],[123,124],[],[61],[64],[70],[73],[82],[37],[68,69],[55,56],[126],[49],[118,119],[84],[],[77,78]]
const CODES={0:"963",2:"6184",8:"0310",12:"573",16:"2314",18:"14",23:"0717"}
var notes_ar=[
 "تردد المناوبة مخبّأ في دراسة النوم. أدخل الأرقام الثلاثة من اليسار إلى اليمين.",
 "سجلّ الممرضة   ٩٦٫٣   FM\nعلى الوسادة الثانية أثر رأس صغير. لم نطلب قطّ سريراً آخر.",
 "كاميرتان تعملان والثالثة محطمة. صِل رقمي اللّوحتين حسب ترتيب البث.",
 "المستقبِل المحمول على الطاولة. الصمت بين المحطات يخفي صوتاً ثانياً.",
 "أوصل التيار من اليسار إلى اليمين عبر كل الصفوف. أدر كل وصلة لتتطابق الأطراف.",
 "صورة لم تُطبع قط. بدّل مواضع القصاصات حتى ترى الصورة كاملة.",
 "علبة موسيقى نادر. أعد اللحن كما سمعته. كل مفتاح يضيء عند سماع نغمته.",
 "سجلّ الزيارات   03:17\nساعة الجناح متقدّمة بسبع دقائق. أمي تدخل مرتين، وتخرج وحدها.",
 "اضبط الوقت الحقيقي للزيارة بأربع خانات. راجع سجلّ الزيارات.",
 "خط المنزل يرن منذ أكثر من عشرين عاماً. إذا أجبت سيتوقف التنبيه هنا.",
 "انقل حلقات الهوائي إلى العمود الثالث. لا تضع الكبيرة فوق الصغيرة.",
 "تحت طبقة الغبار شريط أصلي. تأكد من إصلاح المقسم والوصلات وعلبة الموسيقى.",
 "أدخل درجات البرادات دون إشارة السالب، بالترتيب من الأول إلى الثالث.",
 "تحتاج العينة أربعة لترات في الوعاء الكبير. اسكب حتى يمتلئ الوعاء الآخر أو يفرغ الأول.",
 "حرّك الصفوف والأعمدة لتتجمّع فتحات الهواء على القطر من أعلى اليسار.",
 "المصباح البنفسجي يكشف حبر الأساور. استعمله في غرفة الأشعة وعند الميزان.",
 "رتّب بطاقات الأمانات حسب أوقات تسليمها في السجلّات. أدخل أرقامها بالترتيب.",
 "الأشعة تكشف كتابة على سوارين. درج نادر يساوي فرق العددين.",
 "اختر رقم الدرج من 10 إلى 18. راجع كتابة السوارين في غرفة الأشعة.",
 "سجلّ الأمانات\n01  معطف  02:50      02  حذاء  00:28\n03  ظرف   01:14      04  مفتاح  03:02",
 "ثلاث علامات على زجاج الميزان. يظهر تدريجها بالضوء البنفسجي.",
 "افصل خط الضغط الأحمر عن المضخات. اعزل كل الخلايا، كل مفتاح يغيّر جيرانه.",
 "الطلب مرفوض. ستُتلف النسخة الوحيدة بعد الفجر. ماذا تفعل بالملف؟",
 "قفل الطبيب. دقيقتان من سجلّين. راجع الزيارات A08. فرق التوقيت ثم دقائق الزيارة. أربع خانات."
]
var notes_en=[
 "The Sleep study log has the three digits of the night frequency.",
 "Nurse's log   96.3 FM\nA small headprint on the second pillow. We never requested another bed.",
 "Two cameras work. The third is broken. Join both wall codes in feed order.",
 "A portable receiver. There's a second voice between stations.",
 "Turn the connectors so the current runs through every row. Match every end.",
 "An undeveloped photograph. Swap the pieces to restore the original.",
 "Nadir’s music box. Repeat the melody. Each note lights its key.",
 "Visitor log    03:17\nWard clock seven minutes fast. Mum enters twice, leaves alone.",
 "Enter the actual visit time as four digits. Check the visitor log.",
 "Home has been ringing for twenty years. Answering will silence this alarm.",
 "Move every antenna ring to the third pole. Bigger rings cannot go over smaller ones.",
 "An original reel under the dust. Check the switchboard, patch bay and music box.",
 "Enter cooler temperatures from one to three. Leave out the minus signs.",
 "Get four litres in the large flask. Pour until empty or until the other flask is full.",
 "Shift rows and columns. Put the vents on the diagonal from top left.",
 "A UV torch for wristband ink. Use in X-ray and by the thermometer.",
 "Sort the property tags by arrival time in Registry. Enter the tag numbers in order.",
 "Two wristbands. The difference between their numbers is Nadir’s drawer.",
 "Select a drawer from 10 to 18. Check the ink on the two wristbands in X-ray.",
 "Property register\n01  Coat  02:50       02  Shoe  00:28\n03  Letter  01:14     04  Key  03:02",
 "Three marks on the glass. Violet light reveals the scale.",
 "Isolate the red pressure line. Switch off all cells. Each switch toggles its neighbours.",
 "Request denied. The only copy will be destroyed at dawn. What do you do?",
 "Doctor’s seal. Clock drift then visit minutes from A08. Four digits."
]
const SIGNAL=[3,0,1,3,2,1,0]
const PIPE=[0,0,1,3,0,2,2,0,0]
var tune_play=0.0
var tune_note=-1
var note_lamps=[]
func cleared():
 return done(11) and done(23) and story.has("named")
func done(i):
 return bool(story.get("ok"+str(i),false))
func viewed(i):
 return bool(story.get("s"+str(i),false))
func details(i):
 var desc=t(notes_ar[i],notes_en[i])
 if i==17 and (done(17) or gear==1 and flashlight):desc+="\n     41     /     27"
 if i==20 and (done(20) or gear==1 and flashlight):desc+="\n     I    −5        II    −7        III    −3"
 return desc
func needs(i):
 var need=[]
 for n in REQUIRES.get(i,[]):
  if not done(n):need.append(tag(n))
 return need
func progress3():
 var count=0
 for i in 24:
  if done(i):count+=1
 return count
var guide_until=0.
var beacon
var hint_origin=""
var hint_at=-1
var hint_step=0
var save_age=0.
var saved_mark
var mark_until=0.
var last_location=-1
var hint_banner
var bag_row=0
const WALK_THROUGH=[3,1,0,4,2,5,7,6,8,9,10,11,15,20,12,13,14,19,16,17,18,21,22,23]
func goal_room():
 if stage!=4 or done(11) and done(23):return -1
 if room_idx>=0 and not done(room_idx) and needs(room_idx).is_empty():return room_idx
 var lower=room_idx>=12 or player.position.x< -6
 for same in [true,false]:
  for i in WALK_THROUGH:
   if ((i>=12)==lower)==same and not done(i) and needs(i).is_empty():return i
 return -1
func next_point(i):
 if i<0:
  if room_idx>=0:
   var entry=3 if room_idx<12 else 15
   if room_idx==entry:return exits[entry]+V(0,1.52,0)
   return crossings[Vector2i(room_idx,bfs(room_idx,entry))]+V(0,1.5,0)
  if player.position.x< -6 or player.position.x>6:return V(0,1.4,-32.5 if player.position.x<0 else -26.5)
  return items.archive[0]
 if room_idx>=0:
  if room_idx==i:return items["unit"+str(i)][0]
  if (room_idx<12)!=(i<12):return next_point(-1)
  return crossings[Vector2i(room_idx,bfs(room_idx,i))]+V(0,1.5,0)
 if i<12:
  if player.position.x< -6:return next_point(-1)
  if player.position.x>5:return cells[3]+V(0,1.34,0)
  return V(5.96,1.64,-26.5)
 if player.position.x>6:return next_point(-1)
 if player.position.x< -6:return cells[15]+V(0,1.35,0)
 return V(-5.96,1.62,-32.5)
func branch_task():
 var next_id=goal_room()
 if next_id<0:return t("عُد إلى خزانة الأرشيف بجانب الساعة","Return to the archive safe beside the clock")
 var now=tag(room_idx) if room_idx>=0 else t("الأرشيف","Archive") if absf(player.position.x)<6.1 else t("الممر","Passage")
 var verb=t("افحص","Inspect") if room_idx==next_id else t("اتجه إلى","Find")
 if room_idx<0:
  verb=t("اصعد إلى","Go up to") if next_id<12 else t("انزل إلى","Go down to")
  if player.position.z> -22.9:return t("اعبر الباب إلى الأرشيف، ثم اتبع لافتة المراقبة","Enter the archive and follow the Observation sign")
 if room_idx>=0 and next_id!=room_idx and (next_id<12)==(room_idx<12):
  var near=bfs(room_idx,next_id)
  if near!=next_id:verb=t("عبر","Via")+"  "+tag(near)+"    •    "+verb
 return now+"    /    "+verb+"   "+room_name(next_id)+"    ·    "+str(progress3())+" / 24"
func clue_point():
 var pos=player.position
 match stage:
  0:return items.torch[0] if not owns_light() else V(0,1.6,-8.7)
  1:
   for j in 3:
    if spins[j]%4:return items["seat"+str(j)][0]
  2:return items.fuse[0]
  3:return items.pin[0] if tapes else items.tape[0]
  4:
   if not cleared():return next_point(goal_room())
   if room_idx>=0 or abs(pos.x)>6:return next_point(-1)
   for i in 3:
    if not entries[i]:return items["record"+str(i)][0]
   return items.archive[0]
  5:
   for i in 3:
    if amounts[i]!=[2,1,3][i]:return VALVES[i]
  6:return items.case[0]
  7:return items.project[0]
  8:return SEATS[RESPONSE[mini(audience,3)]]+V(0,.84,0)
  9:return items.B[0] if seals[0] else items.A[0]
  10:return items.end[0]
 return V(0,1,-9)
func clue_tick(dt):
 beacon.visible=false
 saved_mark.visible=state=="play" and time<mark_until and not voice.playing
 if state!="play":return
 save_age+=dt
 if save_age>22. and stage!=9 and player.is_on_floor() and danger<.19 and not replay_test:
  save()
 if time>guide_until:return
 var pos=clue_point()
 var dims=get_viewport().get_visible_rect().size
 var v=cam.to_local(pos)
 var screen=cam.unproject_position(pos) if v.z<-.01 else Vector2(dims.x if v.x>=0 else 0,dims.y*.5)
 var edge=screen.clamp(Vector2(102,95),dims-Vector2(102,132))
 var mark="◇"
 if v.z>=0 or screen.distance_to(edge)>50:mark="◀" if v.x<0 else "▶"
 beacon.text=mark+"   "+str(ceili(pos.distance_to(cam.position)))+" m"
 beacon.position=edge-Vector2(66,21)
 beacon.visible=true
func hint():
 if state=="help":leave_hint(false);return
 if not state in ["play","wing","fuse","tape","pin","archive","film","relay"]:return
 hint_origin=state
 hint_at=pending if state=="wing" else goal_room()
 if state=="wing" and pending<0:hint_at=-1
 hint_step=0
 open_hint()
func leave_hint(guide):
 if guide:guide_until=time+32
 if guide or hint_origin=="play":
  state="wing"
  back()
  return
 state=hint_origin
 match state:
  "wing":
   if pending==-2:name_panel()
   else:draw_station()
  "tape":tape_panel()
  "fuse":fuse_panel()
  "pin":lock_panel()
  "film":film_panel()
  "archive":safe_panel()
  "relay":start_recall()
  _:state="wing";back()
func solution(i):
 if i in CODES:return t("الرمز من اليسار إلى اليمين","Enter from left to right")+"     "+CODES[i]
 match i:
  3:return t("خذ المستقبِل. اختره بالزر 3 في المقسم بعد زيارة غرفة دراسة النوم.","Take the receiver. Equip it with 3 at the switchboard after Sleep Study.")
  4:return t("بعد إعادة الضبط، اضغط حسب الصفوف من اليسار. عدد الدورات لكل قطعة","Reset, then click each tile this many times, from left to right")+"\n1   1   2      /      1   1   1      /      2   1   1"
  5:return t("بعد الإعادة، رقّم الخانات من أعلى اليسار وبدّل الأزواج بالترتيب.","Reset. Number the squares from top left and swap these pairs in order.")+"\n1–2     2–8     3–4     4–9     5–9     7–8     8–9"
  6:return "4    1    2    4    3    2    1"
  9,22:return t("اختر ما تراه مناسباً. كلا الخيارين يفتح الطريق، لكن قرارك يؤثّر في النهاية.","Both choices allow progress. This decision changes the ending.")
  10:return t("رقّم الأعمدة من اليسار. بعد الإعادة انقل الحلقة العليا من عمود إلى آخر.","Reset. Count from the left. Move the top ring between these posts.")+"\n1→2   1→3   2→3   1→2   3→1   3→2   1→2   1→3\n2→3   2→1   3→1   2→3   1→2   1→3   2→3"
  13:return t("أعد الضبط. املأ الكبير وصبّ في الصغير. أفرغ الصغير ثم صبّ الباقي فيه.\nاملأ الكبير مرة ثانية وصبّ منه في الصغير حتى يمتلئ.","Reset. Fill the large flask, pour across, empty the small one.\nPour the remainder into the small one. Refill the large flask and pour across.")
  14:return t("بعد الإعادة، حرّك الصف الأول لليمين 3 مرات، والثاني مرتين، والثالث مرتين، والرابع مرة.","Reset. Shift rows right by 3, 2, 2 and 1 from top to bottom.")
  15:return t("خذ مصباح الأشعّة، اختره بالزر 2 ثم افحص B06 و B09.","Take the UV torch. Equip with 2 before inspecting B06 and B09.")
  17,20:return t("اختر مصباح الأشعة بالزر 2، شغّله ثم افحص المحطة واحفظ الدليل.","Select UV with 2, switch it on, inspect the station and collect evidence.")
  21:return t("بعد الإعادة رقّم الأزرار من أعلى اليسار، صفاً صفاً، ثم اضغط","Reset and number the squares from top left in reading order. Press")+"\n1    3    6    8    10    11    15"
 return t("افحص القطعة تحت رقم الغرفة واضغط زر أخذ الدليل في الوسط.","Inspect the object under the room number. Use the centre button to collect it.")
func hint_lines():
 var i=hint_at
 if stage==4 and not cleared():
  if i<0:return [t("اخرج من الجناح وارجع للأرشيف. الخزانة عند الباب بين الساعة وملفّات المرضى.","Return to the archive. Look for the key safe by the grandfather clock."),t("افتح الخزانة وحدّد اسم المريض. سيبقى اختيارك للنهاية.","Open the safe and choose a patient name. The choice carries into the ending.")]
  var line=details(i)
  if i!=room_idx:
   if room_idx>=0 and (room_idx<12)==(i<12):
    line=t("اعبر الباب المكتوب عليه","Pass through the doorway marked")+"   "+room_name(bfs(room_idx,i))+"\n"+t("اتبع لافتات الأبواب حتى تصل إلى","Follow the door signs to")+"   "+room_name(i)
   else:line=t("في الأرشيف اتجه إلى الدرج الأيمن قرب المدخل، ثم اصعد إلى الاستقبال.","Take the right stair near the archive entrance to Reception.") if i<12 else t("ارجع للأرشيف. قرب آخره يساراً درج ينزل إلى ممر زجاجي. اعبره إلى مبنى المشرحة.","Take the left stair near the far end of the archive and cross the glazed walkway.")
  elif i==0:line+=t("\nاختر المستقبِل بالزر 3.","\nEquip the receiver with 3.")
  elif i in [17,20]:line+=t("\nتحتاج لمصباح الأشعة من التعقيم. اختره بالزر 2.","\nUse the UV torch from Sterilization. Equip it with 2.")
  return [line,solution(i)]
 match stage:
  0:
   if not owns_light():return [t("انظر إلى الأرض أمامك. فيه ضوء ضعيف بين قطع الخشب.","Look down ahead of you. There is a faint glimmer in the wreckage."),t("تقدّم نحو الكرسي المكسور على اليمين. وجّه النقطة للمصباح واضغط E.","Approach the broken chair on the right, aim at the torch and press E.")]
   return [t("اقترب من الباب البعيد في آخر الصالة.","Move to the distant door."),t("تجاوز الكراسي في المنتصف حتى يخرج أحد من الباب.","Walk past the middle seats to trigger the visitor.")]
  1:return [t("وجّه أسهم المقاعد الثلاثة إلى الكرسي المتحرّك. الضوء الأزرق يعني أن الاتجاه صحيح.","Turn all three seat arrows toward the wheelchair. Blue means correct."),t("اقترب من كل مقعد ذي سهم برتقالي واضغط E حتى يتحوّل الضوء لأزرق.","Press E by each amber chair until its light turns blue.")]
  2:return [t("ادخل جناح النوم. لوحة الكهرباء الحمراء يسار الباب في آخر الغرفة.","In the sleep ward, look left of the far door for a red electrical panel."),t("أعد ضبط اللوحة ثم اضغط الأركان الأربعة والوسط مرة لكلّ منها.","Reset the panel and press each of the four corners, then the centre.")]
  3:
   if tapes:return [t("اقرأ الساعة المقابلة للمسجّل وأدخل الوقت على لوحة يمين الباب.","Read the clock across from the recorder. Use the keypad right of the door."),"0     3     1     7"]
   return [t("افحص المسجّل على طاولة اليمين ورتّب الأصوات مثل ما وصفتها الممرضة.","Inspect the recorder on the right. Reorder the sounds in the nurse’s report."),t("خطوات، فتح الباب، لهاث، إغلاق عنيف.","Footsteps, door opens, gasp, door slams.")]
  4:return [t("اجمع السجلات الثلاثة المضاءة بالأرشيف. رتّب أرقام الأسرّة من أقدم سنة.","Collect all three lit files. Sort the bed numbers by admission year, oldest first."),"41    06    28"]
  5:return [t("طابق الصمامات مع المعادلات فوق باب المضخات.","Use the equations above the pump door."),"A = 2      B = 1      C = 3"]
  6:return [t("عند آخر المضخّات صندوق. احفظ ترتيب ومضاته الخمس.","Inspect the case near the far door and repeat the five flashes."),"3    1    4    2    3"]
  7:return [t("جهاز العرض على اليمين. أدِر الشرائح حتى تتصل الصورة.","Turn the strips at the projector on the right to restore the picture."),t("من اليسار اضغط الشرائح بهذا العدد من المرّات","Clicks per strip from the left")+"    2    1    3    2"]
  8:return [t("أطفئ المصباح واقرأ أسفل شاشة السينما.","Turn the light off and read the bottom of the screen."),"2    4    1    3"]
  9:return [t("سلّط الضوء عليه لتوقفه. ابحث عن مزلاجين على الجانبين.","Hold the beam on him. Look for two latches along the walls."),t("المزلاج A يساراً، ثم B يميناً. أبقِ المصباح في يده.","A is on the left, B on the right. Keep the torch equipped.")]
 return [t("تذكّر طلب أمّك عندما تمنّت لك ليلة طيبة.","Remember what Mum asked before bed."),t("عند آخر الباب كرسي هزّاز يصلح لإسناده. قرار استخدامه لك.","You can use the rocking chair by the far door as a wedge. It is your choice.")]
func open_hint():
 state="help"
 panel("",.82)
 rect(menu,198,112,884,486,Color("101c20f9"))
 rect(menu,198,112,884,3,GOLD)
 textlabel(menu,t("تلميح","Hint") if hint_step==0 else t("الحل","Solution"),241,142,798,63,34,GOLD,1,true)
 textlabel(menu,room_name(hint_at) if hint_at>=0 else task(),224,207,832,49,20,COLD)
 var tips=hint_lines()
 var body=textlabel(menu,tips[hint_step],245,257,790,176,21)
 body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 btn(t("متابعة","Resume"),243,485,232,57,leave_hint.bind(false))
 btn(t("أرشدني للمكان","Guide me"),491,485,292,57,leave_hint.bind(true),true)
 btn(t("اكشف الحل","Reveal solution") if hint_step==0 else t("التلميح","Hint"),799,485,235,57,func():hint_step=1-hint_step;open_hint())
 textlabel(menu,t("الإرشاد يتتبّع الباب التالي لمدة ٣٢ ثانية","Guidance marks the next doorway for 32 seconds"),247,546,786,40,15,Color("91a6a6"))
func unit_note(i):
 state="notebook"
 panel(room_name(i),.94)
 textlabel(menu,details(i),35,173,1210,132,19)
 textlabel(menu,t("تم حفظ الدليل","Evidence collected"),32,329,1216,70,21,GOLD)
 if done(i) and HEARD[i].size():btn(t("إعادة الصوت","Replay memory"),444,434,392,49,func():back();silence();sequence_voice(HEARD[i]))
 btn(t("الحقيبة","Inventory"),240,559,370,54,inventory)
 btn(t("العودة","Back"),666,559,370,54,back,true)


func station(i):
 if stage!=4 or room_idx!=i:return
 if done(i):
  if i==2:camera_screen(0);return
  state="notebook"
  unit_note(i)
  return
 if needs(i).size():
  info("قبل ذلك افحص    "+"    ".join(needs(i)),"First inspect    "+"    ".join(needs(i)),5)
  return
 if i==0 and gear!=2:
  info("اختر المستقبِل بالزر 3","Equip the receiver with 3",4)
  return
 if i in [17,20] and (gear!=1 or not flashlight):
  info("اختر مصباح الأشعّة بزر 2. يضيء تلقائياً.","Select UV with 2. It switches on automatically.")
  if not voice.playing:say(125)
  return
 pending=i
 state="wing"
 input3=""
 tower_from=-1
 tune_play=0
 board=[]
 match i:
  4:board=[1,1,3,2,1,1,0,1,1]
  5:board=[6,0,4,2,7,5,8,1,3]
  6:board=[]
  10:board=[[4,3,2,1],[],[]]
  13:board=[0,0]
  14:board=[0,1,0,0,0,0,0,1,1,0,0,0,0,0,1,0]
  21:
   board=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
   for n in [0,2,5,7,9,10,14]:cross_flip(n)
 draw_station()
func draw_station(msg=""):
 var i=pending
 state="wing"
 panel(room_name(i),.946)
 textlabel(menu,t("تلميح   H","H   Hint"),85,61,170,41,17,COLD)
 textlabel(menu,details(i),46,129,1188,98,19,Color("dcdcd4"))
 if msg!="":textlabel(menu,msg,90,557,1100,45,17,Color("f8a080"))
 if i in CODES:
  var n=CODES[i].length()
  textlabel(menu,input3+"–".repeat(n-input3.length()),386,218,508,70,35,GOLD)
  if i==2:
   btn(t("المراقبة","View feeds"),172,336,216,62,camera_screen.bind(0),true)
  for k in 12:
   var label=str(k+1) if k<9 else ["×","0","←"][k-9]
   btn(label,454+k%3*126,297+int(k/3)*62,113,54,enter_code.bind(label))
 elif i in [9,22]:
  if not story.has("call") and not story.has("copy"):save("turn")
  textlabel(menu,t("لن تستطيع تغيير هذا القرار خلال هذه الليلة.","This decision will stay with you tonight."),30,282,1220,59,20,GOLD)
  btn(t("الرد على أمّي","Answer Mum") if i==9 else t("آخذ النسخة","Take the copy"),198,385,421,76,solve.bind(1),true)
  btn(t("قطع الخط","Hang up") if i==9 else t("أتركها هنا","Leave it here"),655,385,421,76,solve.bind(2))
 elif i==5:
  var tex=load("res://art/memory.png")
  for k in 9:
   var j=board[k]
   var b=btn("",453+k%3*126,222+int(k/3)*111,122,108,swap_pic.bind(k),tower_from==k)
   var tile=add(b,TextureRect.new())
   var atlas=AtlasTexture.new()
   atlas.atlas=tex
   var w=tex.get_width()/3.
   var h=tex.get_height()/3.
   atlas.region=Rect2(w*(j%3),h*int(j/3),w,h)
   tile.texture=atlas
   tile.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
   tile.mouse_filter=Control.MOUSE_FILTER_IGNORE
   place(tile,6,6,110,96)
 elif i==4:
  for k in 9:
   var x=472+(k%3)*114
   var y=225+int(k/3)*112
   var b=btn("",x,y,107,105,pipe_turn.bind(k))
   for a in range(2):
    var end=[[1,3],[1,3],[3,2],[1,2],[1,3],[0,3],[0,1],[1,3],[1,3]][k][a]
    var off=Vector2.RIGHT.rotated((end-1+board[k]-PIPE[k])*PI/2)
    var patch=rect(b,53+off.x*26-(30 if abs(off.x)>.5 else 6),52+off.y*26-(30 if abs(off.y)>.5 else 6),60 if abs(off.x)>.5 else 12,60 if abs(off.y)>.5 else 12,Color("caad78"))
    patch.mouse_filter=Control.MOUSE_FILTER_IGNORE
  rect(menu,422,271,50,12,COLD)
  rect(menu,804,495,50,12,COLD)
 elif i==6:
  btn(t("استمع","Listen"),468,233,344,49,melody,true)
  note_lamps.clear()
  for k in 4:
   var b=btn(str(k+1),288+k*177,328,163,144,sound_key.bind(k))
   note_lamps.append(b)
  textlabel(menu,"●  ".repeat(board.size())+"○  ".repeat(7-board.size()),130,484,1020,62,24,GOLD)
 elif i==10:
  for k in 3:
   var column=board[k]
   var b=btn(str(k+1),219+k*287,258,263,275,move_ring.bind(k),tower_from==k)
   b.text=""
   rect(b,129,33,6,220,Color("6d8080")).mouse_filter=Control.MOUSE_FILTER_IGNORE
   for num in column.size():
    var width=column[num]*48
    rect(b,132-width/2,219-num*40,width,31,GOLD.lerp(COLD,column[num]*.2)).mouse_filter=Control.MOUSE_FILTER_IGNORE
 elif i==13:
  for k in 2:
   var x=334+326*k
   textlabel(menu,"%d / %d L"%[board[k],5 if k==0 else 3],x,232,288,54,32,GOLD)
   btn(t("ملء","Fill"),x,311,288,53,pour.bind(k,0))
   btn(t("تفريغ","Empty"),x,382,288,53,pour.bind(k,1))
   btn(t("صبّ في الآخر","Pour across"),x,453,288,53,pour.bind(k,2),true)
 elif i in [14,21]:
  for k in 16:
   btn("●" if board[k] else "·",484+k%4*77,240+int(k/4)*75,72,70,slide.bind(k),board[k],26).disabled=i==14
  if i==14:
   for k in 4:
    btn("→",395,240+k*75,71,70,slide.bind(16+k))
    btn("↓",484+k*77,542,71,41,slide.bind(20+k))
 else:
  var claim=t("حفظ الدليل","Keep evidence")
  if i==3:claim=t("أخذ المستقبِل","Take receiver")
  if i==15:claim=t("أخذ مصباح الأشعّة","Take UV torch")
  if i==11:claim=t("استرجاع الصورة","Recover picture")
  btn(claim,395,352,490,70,solve,true)
 if i in [4,5,6,10,13,14,21]:
  btn(t("إعادة","Reset"),282,610,239,53,station.bind(i))
 btn(t("رجوع","Back"),546,610,371,53,back)

func enter_code(label):
 if label=="×":input3=""
 elif label=="←":input3=input3.left(-1)
 else:input3+=label
 if input3==CODES[pending]:solve();return
 if input3.length()>=CODES[pending].length():
  input3=""
  audio("Bonecrack",-15,false,.87)
  draw_station(t("غير مطابق. اضغط H لتلميح.","Mismatch. Press H for a hint."))
 else:draw_station()
func cross_flip(n):
 for k in 16:
  if abs(n%4-k%4)+abs(int(n/4)-int(k/4))<=1:board[k]=1-board[k]
func slide(k):
 if pending==21:
  cross_flip(k)
  if board.count(1)==0:solve();return
 else:
  var line=[]
  for j in 4:line.append((k-16)*4+j if k<20 else k-20+4*j)
  var tmp=board[line[3]]
  for n in [3,2,1]:board[line[n]]=board[line[n-1]]
  board[line[0]]=tmp
  if board[0]+board[5]+board[10]+board[15]==4:solve();return
 draw_station()
func pipe_turn(k):
 board[k]=(board[k]+1)%4
 for j in 9:
  if (board[j]-PIPE[j])%(2 if j in [0,1,4,7,8] else 4)!=0:draw_station();return
 solve()
func pour(k,op):
 if op==0:board[k]=[5,3][k]
 elif op==1:board[k]=0
 else:
  var n=mini(board[k],[3,5][k]-board[1-k])
  board[k]-=n
  board[1-k]+=n
 if board[0]==4:solve()
 else:draw_station()
func move_ring(k):
 if tower_from<0:
  if board[k].size():tower_from=k
 elif tower_from==k:tower_from=-1
 else:
  if board[k].size()==0 or board[k].back()>board[tower_from].back():
   board[k].append(board[tower_from].pop_back())
  tower_from=-1
 if board[2].size()==4:solve()
 else:draw_station()
func swap_pic(k):
 if tower_from<0:tower_from=k
 else:
  var n=board[k]
  board[k]=board[tower_from]
  board[tower_from]=n
  tower_from=-1
 if board==range(9):solve()
 else:draw_station()
func melody():
 board=[]
 tune_play=5.61
 tune_note=-1
 draw_station()
func note_sound(k):
 audio("key",-8,false,[1.0,1.18921,1.49831,1.78179][k])
func sound_key(k):
 if tune_play>0:return
 note_sound(k)
 if SIGNAL[board.size()]!=k:
  board=[]
  draw_station(t("نغمة خاطئة. ابدأ من جديد.","Wrong note. Try again."))
  return
 board.append(k)
 if board.size()==7:solve()
 else:draw_station()
func solve(decision=0):
 var i=pending
 story["ok"+str(i)]=true
 if i==9:story["call"]=decision
 if i==22:story.copy=decision
 if i==15:select_gear(1)
 if i==3:select_gear(2)
 if i==9:say(62 if decision==1 else 63)
 if i==22:say(79 if decision==1 else 80)
 if i==11 or i==23:select_gear(0)
 sequence_voice(HEARD[i])
 audio("Gate_Open",-15,false,1.32)
 unit_lights[i].light_color=Color("79f6d4")
 back()
 pending=-1
 info("تم تسجيل الدليل    "+tag(i),"Evidence logged    "+tag(i),3)
 save()
func name_panel():
 state="wing"
 pending=-2
 panel(t("نسخة الممرّضة","The nurse's carbon copy"),.94)
 textlabel(menu,t("كان على المعصم سواران. سجلّ المشرحة مختوم باسم الزائر.\nقبل فتح الخزانة، أيّ اسم تترك في خانة المريض؟","There were two wristbands. The morgue form carries the visitor’s name.\nBefore opening the safe, whose name do you leave under patient?"),50,193,1180,151,23)
 btn(t("نادر ناصر","Nadir Nasser"),200,403,420,72,name_patient.bind(1),true)
 btn(t("سامر ناصر","Samir Nasser"),658,403,420,72,name_patient.bind(2))
 btn(t("رجوع","Back"),455,578,365,45,back)
func name_patient(k):
 story.named=k
 back()
 sequence_voice([98,99,100,101] if k==1 else [87,88,89,90,91])
 save()


var handles=[]
var arm
var hud_item
var tool_timer=0.0
var show_gear=0
var item_lens
var meter_dial
var palm_fill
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
func gear_name(k):
 return [t("مصباح","Flashlight"),t("فوق بنفسجي","Ultraviolet"),t("مستقبِل","Receiver")][k]
var loose_torch
var flash_glow
var cassette
var lost_key
var extra_screen
var extra_time=0.
var door_note
var moving_tray
var spare_lamp
var held_display
var dispatch
var rig_shadows=[]
var body_voice=JSON.parse_string(FileAccess.get_file_as_string("res://roles.json"))
func owns_light():return story.get("torch",false) or stage>0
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
 interactable("torch",p+V(-.06,.04,0),"التقاط المصباح","Pick up flashlight")
func bed_box(x,z):
 for j in [-1,1]:
  solid(self,V(.182,.84,.917),V(x+.853*j,.42,z))
 solid(self,V(1.93,.171,.917),V(x,.517,z))
func secrets():
 var steel=material("rusty_metal_02",Color("736d6b"),1.23)
 # A mislabelled staff cassette is partly tucked under the first bed.
 var p=V(-2.87,.059,-10.64)
 cassette=add(self,Node3D.new(),p)
 box(cassette,Vector3.ZERO,V(.186,.08,.314),dark3)
 box(cassette,V(0,.044,0),V(.143,.008,.258),ivory3)
 for k in [-1,1]:cylinder(cassette,V(0,.055,.067*k),.034,.009,steel)
 cassette.rotation.y=.37
 interactable("cassette",p+V(.05,.042,0),"شريط تحت السرير","Cassette under the bed")
 var monitor=add(self,Node3D.new(),V(4.33,0,-18.132))
 monitor.rotation.y=-PI/2
 solid(monitor,V(.99,1.43,.748),V(0,.717,0))
 model("side_table_01",Vector3.ZERO,0,1.64,monitor)
 extra_screen=tv_set(monitor,V(0,.947,0))
 model("portable_cassette_player",V(.155,1.69,0),0,1.46,monitor)
 interactable("spare",V(4.058,1.429,-18.132),"تلفاز العاملين","Staff television")
 sign3(V(4.78,2.262,-18.115),"استراحة العاملين","STAFF BREAK",-PI/2,.00295)
 var v=V(2.77,.091,-20.306)
 lost_key=add(self,Node3D.new(),v)
 box(lost_key,Vector3.ZERO,V(.254,.034,.142),ivory3)
 for j in 3:box(lost_key,V(.084,.022,-.041+.042*j),V(.054,.01,.021),maroon)
 lost_key.rotation.y=-.22
 interactable("pass",v,"بطاقة مثنية","Bent staff card")
 var locker=add(self,Node3D.new(),V(-4.42,0,-18.14))
 locker.rotation.y=PI/2
 box(locker,V(0,1.14,0),V(1.18,2.28,.6),steel)
 box(locker,V(0,1.36,.312),V(.89,1.01,.04),dark3)
 solid(locker,V(1.24,2.28,.64),V(0,1.14,0))
 moving_tray=add(locker,Node3D.new(),V(0,.976,.33))
 box(moving_tray,V(0,0,-.256),V(.87,.098,.52),steel)
 box(moving_tray,V(0,.202,0),V(.898,.484,.085),steel)
 handle_small(moving_tray,V(0,.206,.109),.384)
 for k in 4:model("binder_notebook",V(.076,.056+k*.048,-.231),.162*k,.97,moving_tray)
 interactable("locker",V(-4.06,1.44,-18.14),"درج المناوبة","Shift drawer")
func hospital_extra():
 var c=cells[18]+V(-1.85,0,1.804)
 var label=box(self,c+V(0,.012,0),V(.238,.015,.142),ivory3)
 label.rotation.y=.36
 interactable("tag",c+V(0,.08,0),"بطاقة نقل","Transfer tag")
 for x in [7,11,16,19,21]:
  var pin=cells[x]+V(.732,.114,-1.47)
  model("binder_notebook",pin-V(0,.11,0),x*.918,1.04)
  interactable("odds"+str(x),pin,"تفحّص الورقة","Inspect paper")
func reset_props():
 loose_torch.visible=not owns_light()
 flash_glow.light_energy=0 if owns_light() else 1.94
 cassette.visible=not story.has("cassette")
 lost_key.visible=not story.has("pass")
 moving_tray.position.z=.86 if story.has("tray") else .33
 extra_screen.material_override=placard
 extra_time=0
 guide_until=0
 crouch=0.
 crouch_want=false
 save_age=0
 mark_until=0
func side_interaction(id):
 if id.begins_with("odds"):
  var a=[7,11,16,19,21].find(int(id.substr(4)))
  info(["إيصال مقصف. شايان، وكوب آخر فارغ.","تكلفة تحميض الصور تخصم من الراتب.","مفقودات. فردة حذاء سوداء، مقاس ٣٢.","تم رفض طلب الإجازة للمرة الثانية.","تشغيل المضخات يغطّي صوت الأقدام."][a],["Canteen receipt. Two teas, one empty cup.","Film development costs deducted from wages.","Lost. One black shoe, size 32.","Leave request denied for a second time.","The pumps mask footsteps."][a],5)
  audio("click",-16,false,.49)
  return true
 match id:
  "torch":
   story.torch=true
   flash_glow.light_energy=0
   loose_torch.visible=false
   guide_until=0.
   select_gear(0)
   info("أخذت المصباح. استخدم F ثم اتّجه إلى الباب.","Flashlight found. Use F and head for the door.",4)
  "cassette":
   story.cassette=true
   cassette.visible=false
   info("شريط استراحة العاملين. جرّبه على التلفاز مقابل الدرج.","Staff tape. Try it on the TV opposite the drawer.",5)
  "pass":
   story["pass"]=true
   lost_key.visible=false
   info("بطاقة موظّف. عليها رسم درج معدني.","Staff card with a metal drawer stamped on it.")
  "spare":
   if not story.has("cassette"):
    info("شريط مفقود. سمعت شيئاً يسقط تحت أول سرير على اليسار.","Tape missing. Something fell under the first bed on the left.")
    return true
   extra_time=6.55
   story.played=true
   silence()
   sequence_voice([129,130])
   audio("click",-7)
  "locker":
   if not story.has("pass"):
    info("يحتاج بطاقة الموظف. ابحث تحت السرير قرب الباب الأخير.","Needs a staff card. Search under the bed near the far door.")
    return true
   if story.has("tray"):story.erase("tray")
   else:story.tray=true
   var motion=create_tween()
   new_tweens.append(motion)
   motion.tween_property(moving_tray,"position:z",.86 if story.has("tray") else .33,.55).set_trans(Tween.TRANS_SINE)
   audio("Gate_Open",-11,false,1.23)
   cooldown=.57
   if story.has("tray"):info("دفتر صيانة. آخر فحص للساعة كان قبل سبع دقائق من الإفاقة.","Maintenance log. Clock checked seven minutes before wake-up.",6)
  "tag":
   silence()
   say(131)
   say(132)
  _:return false
 audio("key",-13)
 save()
 return true
func prop_tick(dt):
 if not owns_light():flash_glow.light_energy=1.67+.27*sin(time*4)
 if extra_time>0:
  extra_time-=dt
  extra_screen.material_override=cyan3 if sin(time*13)>.05 else bone
  if extra_time<=0:extra_screen.material_override=placard
func unlocked_gear(k):
 return owns_light() if k==0 else done(15 if k==1 else 3)
func select_gear(k):
 if not unlocked_gear(k):return
 gear=k
 flashlight=k!=2
 tool_timer=.45
 audio("click",-12,false,.82)
func item_view(i):
 var vv=add(menu,SubViewportContainer.new())
 place(vv,548,184,555,206)
 vv.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var sub=add(vv,SubViewport.new())
 sub.transparent_bg=true
 sub.size=Vector2i(555,206)
 sub.own_world_3d=true
 sub.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 var lens=add(sub,Camera3D.new(),V(.0,.075,.56))
 lens.look_at(V(0,.022,0))
 lens.fov=35
 lens.current=true
 var pivot=add(sub,Node3D.new())
 held_display=pivot
 var prop3=add(pivot,handles[i].duplicate(),V(-.042,-.015,.026))
 prop3.visible=true
 prop3.rotation.y=1.13
 prop3.rotation.z=-.131
 prop3.scale=Vector3.ONE*1.69 if i!=2 else Vector3.ONE*1.18
 for j in [-1,1]:
  var k=add(sub,DirectionalLight3D.new())
  k.rotation=V(-.51,j*1.,0)
  k.light_color=WARM if j==1 else COLD
  k.light_energy=2.52
func inventory(idx=-1):
 state="inventory"
 bag_row=gear if idx<0 else idx
 panel("",.91)
 rect(menu,105,63,1070,590,Color("101c20f5"))
 rect(menu,105,63,1070,3,GOLD)
 textlabel(menu,t("حقيبة سامر","Samir’s bag"),702,76,402,69,34,GOLD,2,true)
 textlabel(menu,t("اختر أداة لتفحّصها","Select an item to inspect"),162,92,470,40,17,COLD,0)
 rect(menu,159,153,950,1,Color("567272"))
 for i in 3:
  var caption=gear_name(i) if unlocked_gear(i) else t("غير موجود","Not found")
  btn("0%d    /    "%(i+1)+caption,161,188+i*74,330,63,inventory.bind(i),bag_row==i)
 var key=bag_row
 var has=unlocked_gear(key)
 rect(menu,544,183,563,213,Color("081115"))
 if has:item_view(key)
 else:textlabel(menu,"—   ?   —",556,226,536,117,43,Color("6d827e"))
 var desc=[t("الضوء يوقف المطارد في الممر الأخير. المفتاح F للتشغيل.","F toggles the light. The beam stops the pursuer in the last hall."),t("يكشف حبر الأساور وتدريج التبريد عند تسليطه عليهما.","Reveals invisible ink on wristbands and temperature scales."),t("اختره قبل إدخال التردد في المقسم A01.","Equip it before entering the frequency at A01.")][key]
 var where=[t("عند الكرسي المكسور في أول صالة","By the broken chair in the first hall"),t("التعقيم   B04","Sterilization   B04"),t("الاستقبال   A04","Reception   A04")][key]
 var lab=textlabel(menu,desc if has else where,516,403,616,73,17,Color.WHITE)
 lab.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 var equip=btn(t("استخدام","Equip") if has else t("مفقود","Missing"),161,418,330,51,func():select_gear(bag_row);back(),has)
 equip.disabled=not has
 var bits=[]
 if story.has("cassette"):bits.append(t("شريط العاملين","Staff tape"))
 if story.has("pass"):bits.append(t("بطاقة","Staff ID"))
 if tapes:bits.append(t("شريط ٧","Tape 7"))
 if done(11):bits.append(t("سالب فيلم","Negative"))
 if story.get("copy")==1:bits.append(t("نسخة رسمية","Report"))
 if chair:bits.append(t("كرسي","Chair"))
 rect(menu,159,493,950,1,Color("567272"))
 textlabel(menu,"     /     ".join(bits) if bits.size() else t("لا مقتنيات إضافية","No keepsakes yet"),160,502,952,50,17,GOLD)
 btn(t("الأدلّة المحفوظة","Collected clues")+"    ·    "+str(progress3()),162,566,449,53,evidence.bind(0))
 btn(t("متابعة","Resume"),646,566,457,53,back,true)
func evidence(pg=0):
 state="notebook"
 panel(t("الأدلّة المحفوظة","Collected clues"),.97)
 var ids=[]
 for i in 24:
  if done(i):ids.append(i)
 for j in range(pg*8,mini(pg*8+8,ids.size())):
  var i=ids[j]
  btn(room_name(i),192+(j%2)*452,179+int((j%8)/2)*82,438,73,unit_note.bind(i))
 if ids.is_empty():textlabel(menu,t("عند جمع دليل يظهر هنا لتراجعه.","Collected clues will appear here."),170,240,940,180,22,COLD)
 if pg>0:btn("◀",217,550,93,50,evidence.bind(pg-1))
 if pg*8+8<ids.size():btn("▶",967,550,93,50,evidence.bind(pg+1))
 btn(t("العودة للحقيبة","Back to bag"),437,551,404,58,inventory,true)


func gear_event(e):
 if e is InputEventKey and e.pressed and not e.echo:
  var key=e.physical_keycode
  if state in ["notebook","inventory"] and key==KEY_TAB:
   back()
   return true
  if state=="wing" and pending in CODES and key>=KEY_0 and key<=KEY_9:
   enter_code(str(key-KEY_0))
   return true
  if state!="play":return false
  if key==KEY_M:
   info("استعمل H للتلميح أو Tab للأدوات والأدلة","H for a hint or Tab for tools and evidence.")
   return true
  if key==KEY_TAB:inventory();return true
  if key in [KEY_1,KEY_2,KEY_3]:
   select_gear(key-KEY_1)
   return true
 if state=="play" and e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
  for n in range(1,4):
   var k=posmod(gear+(1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -1)*n,3)
   if unlocked_gear(k):select_gear(k);break
  return true
 return false
func hand_tick(dt):
 var live=state=="play"
 hand.visible=live and owns_light()
 hud_item.visible=live
 status_bar.visible=live and status_bar.text!=""
 palm_fill.visible=live and owns_light()
 performance.visible=live and opt.meter
 if not live:return
 tool_timer=move_toward(tool_timer,0,dt)
 if tool_timer<.236:show_gear=gear
 for i in 3:handles[i].visible=i==show_gear
 var drop=sin(PI*tool_timer/.45)
 var w=float(opt.sway)*.01
 var d=clampf(tan(deg_to_rad(cam.fov*.5))/.727,.72,1.34)
 var pos=V(.222*d,-.176*d,-.354)
 if show_gear==2:pos+=V(.016,-.016,-.053)
 hand.position=pos+V(.006*sin(gait)*w-lag.x*.00035,-.246*drop+w*(.004*cos(gait*2)+.003*sin(time*1.95)+lag.y*.00051),.052*drop)
 hand.rotation=V(-.01-drop*.68+.013*cos(gait)*w+lag.y*.002,.24+.018*sin(time*1.54)+lag.x*.002,-.34+.03*sin(gait)*w)
 if show_gear==2:hand.rotation.z=-.09
 spot.light_color=Color("8673ff") if gear==1 else light_color
 spot.spot_angle=36 if gear==1 else 28
 palm_fill.light_energy=1.39 if flashlight else .77
 meter_dial.position.x=.018*sin(time*2.7)+.005*sin(time*22)
 var item_txt=gear_name(gear) if owns_light() else t("يد فارغة","Empty")
 hud_item.text=item_txt+t("       Tab   الحقيبة     H   تلميح","       Tab   Bag     H   Hint")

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
var warning
var phase_glass=0
var glass_time=0.0
var mirror_chair
var chair_seen=false
var shard_parent
var area_nodes=[]
var active_shadows=[]
var audio_line
var note_event=false
var gate_jobs={}
# Bake fixed trim, panels and pipework once, in small spatial bins. Keep colliders,
# glass, live items, rigged actors and lighting nodes independent.
var batch_count=0
var geometry_in=0
func group_solids(first,last):
 var batches={}
 for i in range(first,last):
  var top=get_child(i)
  if not (top is Node3D):continue
  if top in staff or top in [mirror_chair,dry_glass,exterior]:continue
  var todo=[top]
  while todo.size()>0:
   var n=todo.pop_back()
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


func build_new():
 var total=get_child_count()
 build_floor()
 hospital_extra()
 morgue_detail()
 night_site()
 mirror_chair=model("Rockingchair_01",cells[8]+V(2.84,-.08,1.94),-.75)
 group_solids(total,get_child_count())
 for j in range(total,get_child_count()):
  var n=get_child(j)
  if not n is Node3D:continue
  if n is StaticBody3D or n is Light3D:continue
  var visuals=n.find_children("*","VisualInstance3D",true,false)
  if n is VisualInstance3D:visuals.append(n)
  for mesh in visuals:mesh.layers=128
  if n in staff or n==dry_glass or n==mirror_chair:continue
  if not n.has_meta("batched") and abs(n.position.x)>14 and n!=exterior and not (n is MeshInstance3D and n.mesh is BoxMesh and n.mesh.size.length()>3):
   world_items.append(n)
 for l in local_lights:
  l.layers=255
  l.light_cull_mask=128 if abs(l.position.x)>15 else 1 if l.position.z>25 else 254
  l.shadow_bias=.094
  l.shadow_reverse_cull_face=true
  l.shadow_normal_bias=1.33
 spot.layers=255
 fill.layers=255
 make_grip()
 make_meter()
 beacon=textlabel(ui,"",0,0,132,42,19,Color("fce8a8"))
 beacon.add_theme_constant_override("outline_size",6)
 beacon.text_direction=Control.TEXT_DIRECTION_LTR
 saved_mark=textlabel(hud,"",495,651,290,38,14,Color("9abab9"))
 score=audio("overture",-32,true)
 under=audio("pulse",-36,true)
 warning=audio("Ambience_Hell",-58,true,.77)
 for p in [score,under,warning]:p.volume_db=-65
 shard_parent=add(self,Node3D.new())
 for i in [3,20]:
  sign3(cells[i]+V(-2.18,3.11,-2.61),"◈","◈",0,.004,GOLD).layers=128
 reset_new({})
func reset_new(d):
 story=d.get("story",{}).duplicate(true)
 gear=int(d.get("gear",0))
 show_gear=gear
 tool_timer=0
 if d.get("stage",0)>=5 and not story.has("named"):
  for i in 24:story["ok"+str(i)]=true
  story.named=2
 for i in 24:unit_lights[i].light_color=Color("79f6d4") if done(i) else WARM
 room_idx=-1
 pending=-1
 last_room=-1
 close_feed()
 stop_mic()
 clear_fx()
 mom.position=V(1.47,0,HOME+1.57)
 mom.rotation=V(0,-1.16,0)
 son.rotation=V(0,1.85,0)
 son.position=V(0,0,HOME+2.07)
 linen_mesh.position=V(-1.4,0,HOME-4.316)
 linen_mesh.scale=Vector3.ONE
 rocking.rotation.y=-.78
 for q in 2:
  var id=[4,19][q]
  routes[q]={"cell":id,"next":id,"dist":0.0,"goal":id,"pause":.6,"prev":-1,"alert":0.0}
  staff[q].position=cells[id]
  staff[q].visible=false
 scene_origin=V(999,999,999)
func clear_fx():
 for job in new_tweens:
  if job and job.is_valid():job.kill()
 new_tweens.clear()
 for n in fragments:
  if is_instance_valid(n):n.queue_free()
 fragments.clear()
 phase_glass=0
 glass_time=0
 dry_glass.visible=true
 dry_glass.position.y=4.02
 dry_glass.rotation.x=0
 mirror_chair.rotation.z=0
 mirror_chair.position.y=3.92
 chair_seen=false
 flash_fx=0
 danger=0
 chased=0
 loud_time=0
 hold_alert=0
 noise=0
 tune_play=0
 for n in staff:n.visible=false
 for n in apparitions:n.visible=false
 visitor.visible=false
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
  feed_cam.look_at(cells[[3,20][k]]+V(-1.97,1.92,-3.43))
  var screen=add(menu,TextureRect.new())
  screen.texture=feed_view.get_texture()
  screen.modulate=Color(.74,1,.87)
  place(screen,224,132,832,416)
  textlabel(menu,"REC   ●    0"+str(k+1),254,143,156,46,16,Color("d8d0b1"),0)
  for h in 100:rect(menu,224,134+4*h,832,1,Color(0,0,0,.12))
 for j in 3:btn("CAM   0"+str(j+1),218+j*209,585,195,55,camera_screen.bind(j),j==k)
 btn(t("رجوع","Back"),851,585,200,55,func():
  close_feed()
  if pending==2:draw_station()
  else:back())
 scene_origin=V(999,999,999)
func close_feed():
 if is_instance_valid(feed_view):
  feed_view.queue_free()
  feed_view=null
  scene_origin=V(999,999,999)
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
var readout
var calibration=0.
var last_device=""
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
 var listen=state=="play" and stage==4 and room_idx>=0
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
func listener_tick(dt,wing):
 var obj=staff[wing]
 var r=routes[wing]
 obj.visible=true
 var loud=(opt.mic and heard_db> -opt.threshold) or (noise>.62 and room_idx!=21)
 loud_time=clampf(loud_time+dt*(1.0 if loud else -2.4),0,.41)
 hold_alert=maxf(0,hold_alert-dt)
 if loud_time>.165 and hold_alert<=0:
  r.goal=room_idx
  r.sample=player.position
  r.alert=12.
  r.pause=0.
  hold_alert=.73
  loud_time=0.
 r.alert=maxf(0,r.alert-dt)
 var focused=r.alert>0
 var here=room_idx==room_from(obj.position)
 var speed=2.61 if focused else .924
 var dist=player.position.distance_to(obj.position)
 r.pause=maxf(0,r.pause-dt)
 if r.next==r.cell and r.pause<=0:
  if focused:r.next=bfs(r.cell,r.goal)
  else:
   var branch=graph[r.cell].duplicate()
   if branch.size()>1:branch.erase(r.prev)
   r.next=branch[rng.randi_range(0,branch.size()-1)]
  r.leg=0
 var where=cells[r.next]
 if r.cell!=r.next and r.get("leg",0)==0:
  where=crossings[Vector2i(r.cell,r.next)]
  if obj.position.distance_to(where)<.06:r.leg=1
 if focused and r.cell==r.next and r.goal==r.cell:
  var diff=r.get("sample",cells[r.cell])-where
  diff.y=0
  where+=diff.limit_length(1.71)
 var next=where-obj.position
 if next.length()>.025 and r.pause<=0:
  obj.rotation.y=lerp_angle(obj.rotation.y,atan2(next.x,next.z),minf(1,dt*6))
  var change=minf(speed*dt,next.length())
  obj.position=obj.position.move_toward(where,change)
  var last_stepbeat=int(r.dist/.63)
  r.dist+=change
  if last_stepbeat!=int(r.dist/.63) and dist<14:audio("step4",-6,false,.75,obj.position)
  pose(obj,"Walk",.19+fmod(r.dist,1.28)/1.164)
  var sk=obj.find_children("*","Skeleton3D",true,false)[0]
  var hip=sk.find_bone("hip")
  var loc=sk.get_bone_pose_position(hip)
  sk.set_bone_pose_position(hip,V(0,loc.y,0))
  bend(sk,"chest",V(.19,0,.06))
  bend(sk,"head",V(.16,-.16,-.23))
  if obj.position.distance_to(cells[r.next])<.055 and r.cell!=r.next:
   r.prev=r.cell
   r.cell=r.next
   r.pause=.08 if focused else rng.randf_range(2.6,6.65)
 else:
  pose(obj,"Rest",fmod(time,2.8))
  var rig=obj.find_children("*","Skeleton3D",true,false)[0]
  bend(rig,"head",V(.055,.56*sin(time*1.53),.011))
  if focused and r.goal==r.cell and r.cell==r.next:r.alert=minf(r.alert,3.8)
 chased=clampf(chased+dt*(1.0 if focused and here and (dist<1.46 or (loud and dist<3.86)) else -1.32),0,1.38)
 danger=clampf((1-dist/13)*.58+chased*.56,0,1) if focused or here else 0
 if chased>1.3:
  var enter=3+wing*12
  player.position=cells[enter]-V(2.64*(1 if wing==0 else -1),-.04,0)
  var reset_id=8 if not wing else 21
  obj.position=cells[reset_id]
  r.cell=reset_id
  r.next=reset_id
  r.alert=0.
  r.pause=5.
  loud_time=0
  chased=0
  hold_alert=2.
  flash_fx=.8
  veil.color=Color.BLACK
  audio("Breath_Scared",-5)
  info("سمعك. امشِ بهدوء وابتعد عن مكان الصوت.","He heard you. Walk quietly away from the sound.",5)
  return
 status_bar.text=t("الدكتور يتفقّد مكان الصوت","The doctor is checking the noise") if focused else (t("خطوات قريبة","Footsteps nearby") if here else "")
 status_bar.modulate=RED if focused else GOLD


func bfs(start,end):
 var q=[start]
 var path={start:-1}
 while q.size():
  var at=q.pop_front()
  if at==end:
   while path[at]!=start and path[at]!=-1:at=path[at]
   return at
  for nxt in graph[at]:
   if not path.has(nxt):
    q.append(nxt)
    path[nxt]=at
 return start

func glass_tick(dt):
 var p=dry_glass.position
 if phase_glass==0 and room_idx==4 and player.position.distance_to(p)<5.4 and cam.is_position_in_frustum(p+V(0,.33,0)):
  phase_glass=1
  audio("glass",-7,false,.88,p)
  flash_fx=.5
  dry_glass.visible=false
  for n in 17:
   var frag=add(shard_parent,RigidBody3D.new(),p+V(rng.randf_range(-.12,.12),.44+.045*n,rng.randf_range(-.09,.09)))
   frag.mass=.07
   frag.collision_layer=0
   frag.collision_mask=1
   var hull=add(frag,CollisionShape3D.new())
   hull.shape=BoxShape3D.new()
   hull.shape.size=V(.096,.028,.11)
   var m=box(frag,Vector3.ZERO,V(rng.randf_range(.05,.13),.017,rng.randf_range(.044,.109)),brass3 if n%4==0 else ivory3)
   m.layers=128
   frag.linear_velocity=V(rng.randf_range(-1.4,1.4),1.42,rng.randf_range(-1.5,1.5))
   frag.angular_velocity=V(n,3,7)
   fragments.append(frag)
 if phase_glass==1:
  glass_time+=dt
  if glass_time>1.86 and not cam.is_position_in_frustum(p+V(0,.35,0)):
   for n in fragments:n.queue_free()
   fragments.clear()
   phase_glass=2
   dry_glass.rotation.x=PI
   dry_glass.position.y=7.92
   dry_glass.visible=true
   audio("click",-9,false,.51)
 if room_idx==8:
  if cam.is_position_in_frustum(mirror_chair.position):chair_seen=true
  elif chair_seen:
   chair_seen=false
   mirror_chair.rotation.z=PI-mirror_chair.rotation.z
   mirror_chair.position.y=7.94 if mirror_chair.rotation.z>1 else 3.92
   audio("Gate_Open",-18,false,.6,mirror_chair.position)
func new_tick(dt):
 room_idx=room_from(player.position)
 noise=move_toward(noise,0,dt*1.12)
 flash_fx=move_toward(flash_fx,0,.39*dt)
 status_bar.text=""
 if player.position.y< -5.7:
  player.position=V(0,.045,-29.3)
  veil.color=Color.BLACK
 if room_idx>=0 and stage==4:
  if not viewed(room_idx):
   story["s"+str(room_idx)]=true
   sequence_voice(VISIT[room_idx])
   if room_idx in [4,8,19,21]:
    flash_fx=.4
    audio("Blood_Drip",-8,false,.67,cells[room_idx]+V(-2,1,-1))
   save()
  if last_room!=room_idx:
   last_room=room_idx
   if room_idx in [3,15]:info("الركض يلفت انتباه الدكتور. امشِ بهدوء.","Running alerts the doctor. Walk quietly.",5)
  var wing=int(room_idx>=12)

  listener_tick(dt,wing)
  staff[1-wing].visible=false
  glass_tick(dt)
  scare=maxf(scare,danger)
 else:
  for obj in staff:obj.visible=false
  danger=0.
  loud_time=0.
  chased=0.
  if is_instance_valid(mic):stop_mic()
func render_mask(title):
 if title:return 2
 var mask=0
 var z=cam.position.z
 var x=absf(cam.position.x)
 var radius=[24,40,65][opt.draw]
 if (z< -14 and z> -44 and stage>=4) or x>5:mask|=128
 if x>18 and state!="ending":return 128
 for i in 6:
  var back=14 if not i else DOORS[i-1]
  var far=DOORS[i]
  var distance=maxf(0,maxf(z-back,far-z))
  if distance>radius:continue
  if z>back+.2 and i and stage<GATES[i-1] and state!="door" and x<6:continue
  if z<far-.5 and distance>radius*.62:continue
  mask|=1<<(i+1)
 if state=="ending":mask|=2|64
 return mask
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
  var on=d<minf(dist,26.) and (abs(center.x)>7 or abs(light3.position.x)<15) and (light3.position.z>25)==(center.z>25)
  light3.visible=on
  if on and budget and light3 in lights and d<16:ranked.append([d,light3])
 ranked.sort_custom(func(a,b):return a[0]<b[0])
 var selected=[]
 for i in mini(budget,ranked.size()):selected.append(ranked[i][1])
 for light3 in lights:light3.shadow_enabled=light3 in selected
 for item in world_items:
  var delta=item.position.distance_squared_to(center)
  var show=delta<dist*dist and (abs(center.x)>5 or center.z< -21 and center.z> -38)
  if item.visible!=show:item.visible=show
func systems(dt):
 if state=="inventory" and is_instance_valid(held_display):held_display.rotation.y=sin(time*.88)*.54
 clue_tick(dt)
 meter_tick(dt)
 if state=="feed" and is_instance_valid(feed_view) and frame_count%5==0:feed_view.render_target_update_mode=SubViewport.UPDATE_ONCE
 if state=="wing" and pending==6 and tune_play>0:
  tune_play=maxf(0,tune_play-dt)
  var n=int((5.61-tune_play)/.80)
  if n!=tune_note and n<SIGNAL.size():
   tune_note=n
   note_sound(SIGNAL[n])
  for k in 4:
   note_lamps[k].modulate=Color(1.9,1.37,.64) if n<7 and k==SIGNAL[n] and fmod(5.61-tune_play,.80)<.53 else Color.WHITE
 var music_gain=linear_to_db(opt.music*.01)
 var loud=state in ["play","door","ending"]
 var duck=6 if voice.playing else 0
 score.volume_db=move_toward(score.volume_db,clampf(music_gain+(-13 if state in ["menu","ending"] else -22 if loud and abs(player.position.x)>12 else -48)-duck,-78,0),dt*21)
 under.volume_db=move_toward(under.volume_db,clampf(music_gain+(-17 if loud and player.position.y< -1.6 else -72)-duck,-78,0),dt*28)
 warning.volume_db=move_toward(warning.volume_db,clampf(music_gain-62+danger*50,-74,0),dt*76)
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


func inspect_game():
 await snap("title")
 start_run()
 var u=13.82
 for item in [[1.5,"pic"],[4.2,"home"],[6.51,"son"],[9.22,"mother"],[u+1.23,"walk"],[u+3.1,"reach"],[u+4.05,"close"],[u+6.6,"step"],[u+9.44,"sit"],[u+10.75,"lie"],[u+14.9,"bed"]]:
  timer=item[0]
  await snap(item[1])
 wake()
 timer=3
 veil.color.a=0
 await snap("wake")
 cooldown=0
 interact("torch")
 start_run({"version":3,"stage":4,"story":{"ok3":true,"ok15":true},"x":0,"z":-13.5})
 veil.color.a=0
 facing=-PI/2
 await snap("stairs")
 player.position=V(9,1.21,-13.5)
 await snap("up")
 for k in [3,0,2,4,8,7,15,18,20,19]:
  player.position=cells[k]+V(.1,.04,2.1)
  facing=-.36
  pitch=-.05
  if k==0:select_gear(2);tool_timer=.01
  if k==2:select_gear(0);tool_timer=.01
  if k==15:select_gear(1);tool_timer=.01
  await snap(tag(k))
  if k==2:
   camera_screen(0)
   await snap("feed0")
   camera_screen(1)
   await snap("feed1")
   back()
  if k==4:
   station(4)
   await snap("wires")
   back()
   inventory()
   await snap("bag")
   back()
 if args.has("inspect"):
  print("INSPECT DONE")
  get_tree().quit()

func test_ring(depth,a,b):
 if depth==0:return
 var aux=3-a-b
 test_ring(depth-1,a,aux)
 move_ring(a)
 move_ring(b)
 test_ring(depth-1,aux,b)
func test_units():
 for id in [3,1,0,4,2,5,7,6,8,9,10,11,15,20,12,13,14,19,16,17,18,21,22,23]:
  player.position=cells[id]+V(2.98,.02,-2.14)
  room_idx=id
  story["s"+str(id)]=true
  if id==0:select_gear(2)
  if id in [17,20]:select_gear(1)
  station(id)
  if pending!=id:
   print("FAILED TO OPEN ",id)
   return
  if id in CODES:
   for c in CODES[id]:enter_code(c)
  elif id==4:
   for k in 9:
    for m in posmod(PIPE[k]-board[k],2 if k in [0,1,4,7,8] else 4):pipe_turn(k)
  elif id==5:
   for k in 9:
    if board[k]!=k:
     var swap=board.find(k)
     swap_pic(k)
     swap_pic(swap)
  elif id==6:
   for k in SIGNAL:sound_key(k)
  elif id==10:test_ring(4,0,2)
  elif id==13:
   for k in [[0,0],[0,2],[1,1],[0,2],[0,0],[0,2]]:pour(k[0],k[1])
  elif id==14:
   for k in [16,16,16,17,17,18,18,19]:slide(k)
  elif id==21:
   for k in [0,2,5,7,9,10,14]:slide(k)
  elif id in [9,22]:solve(1)
  else:solve()
  if not done(id):print("FAILED PUZZLE ",id," ",board);return
  silence()
  print("STATION OK ",tag(id))
 name_panel()
 name_patient(1)
 print("ALL PUZZLES ",progress3()," / ",cleared())

