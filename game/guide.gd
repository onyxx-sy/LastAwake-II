extends Node2D
# The cells come from the same player capsule and floor-ray test as routes.gd.
# Door leaves move during play. Keep their aperture in the baked floor plan.
const PITCH=.34
const AREA=Rect2i(-54,-113,109,156)
var task=""
var waypoint=Vector3.ZERO
var grids={}
var age=0.
var arrow=Vector2.ZERO
var ink=Color("f7ce77")
var cells={}
var destination=""
const TARGETS={"cover":"insert","extracted":"insert","door":"start","entered":"start","footage":"tv1","vent":"echo1","power":"switch","call":"phone","cipher":"safe","violet":"chart","cord":"pull0","second":"pull2","mount":"projector","kicked":"observe","examined":"xray","unsealed":"register","matched":"register","certified":"register","copy":"register","named":"register","departure":"release","print":"projector","amend":"terminal","callback":"phone"}

func grid(y):
 if grids.has(y):return grids[y]
 if cells.is_empty():cells=JSON.parse_string(FileAccess.get_file_as_string("res://waypoints.json"))
 var map=AStarGrid2D.new()
 map.region=AREA
 map.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 map.update()
 map.fill_solid_region(AREA,true)
 for i in cells[str(y)]:map.set_point_solid(AREA.position+Vector2i(int(i)%109,int(i)/109),false)
 grids[y]=map
 return map

func nearest(map,point):
 var scaled=Vector2(point.x,point.z)/PITCH
 var k=Vector2i(scaled.round())
 var best=k
 var score=INF
 for r in 11:
  for dx in range(-r,r+1):
   for dz in range(-r,r+1):
    if maxi(absi(dx),absi(dz))!=r:continue
    var c=k+Vector2i(dx,dz)
    if not AREA.has_point(c) or map.is_point_solid(c):continue
    var d=scaled.distance_squared_to(c)
    if d<score:score=d;best=c
  if score<INF:return best
 return null

func choose_target(g,key):
 if key=="escape":return g.nearest_locker()
 if key=="recover":return g.missing_item()
 if key=="fork":return g.START_POINTS[maxi(g.suggestion,0)]
 if key=="night_call":return "pull"+str([3,1,0][clampi(int(g.story.get("echo_step",0)),0,2)])
 if key in g.STEPS:return g.STEPS[key]
 match key:
  "seats":
   for i in 3:
    if not g.aligned(i):return "seat"+str(i)
   return "start"
  "spares":
   var object="fuse" if g.story.has("badge") else "badge"
   var slot=g.compartment(object)
   return slot if g.drawers[slot].f<.65 else object
  "nails":
   for i in 4:
    if not g.story.has("nail"+str(i)):return "nail"+str(i)
  "sync":return "projector"
  "developed":return "bath"+str([1,2,0][clampi(int(g.story.get("bath",0)),0,2)])
  "key","tag":
   var slot=g.compartment(key)
   return slot if g.drawers[slot].f<.65 else key
  "seal":
   if not g.story.has("answer7"):return "echo7"
   return "labdrawer" if g.drawers.labdrawer.f<.65 else "seal"
  "pair":return "tv0" if g.signal_for(0)!=0 else "tv1"
 return TARGETS.get(key,key)

func route(g):
 destination=choose_target(g,task)
 var obj=g.targets[destination]
 var goal=obj[0].to_global(obj[1])
 var p=g.player.position
 var target_y=4*floori((goal.y+.24)/4.)
 var y=4*roundi(p.y/4.)
 if p.x>7.7 and p.z> -21. and p.z< -13.:
  # Ascending flight is on the south side. Descending flight is north.
  var south=p.z> -17.
  var from_y=4*roundi((p.y-(p.x-8.)*.5)/4.) if south else 4*roundi((p.y-4.+(p.x-8.)*.5)/4.)
  var up=target_y>from_y
  var lane=-19. if up else -15.
  if south==up:
   if p.x<12.54:return Vector3(13.13,from_y+2.86,-15 if south else -19)
   return Vector3(13.11,from_y+2.86,lane)
  if p.x>12.5 and absf(p.z-lane)>.81:return Vector3(13.11,from_y+2.86,lane)
  return Vector3(6.86,from_y+(4.9 if up else .9),lane)
 if target_y!=y:
  goal=Vector3(7.46,y+.86,-15. if target_y>y else -19.)
  if p.distance_to(goal)<1.76:return Vector3(11.62,y+(2.67 if target_y>y else -1.02),goal.z)
 if p.distance_to(goal)<2.78 and g.visible_to(g.cam.position,goal,[g.player.get_rid()]):return goal
 var nav=grid(y)
 var a=nearest(nav,p)
 var b=nearest(nav,goal)
 if a==null or b==null:return goal
 var path=nav.get_id_path(a,b)
 var aim=goal
 for i in range(1,mini(12,path.size())):
  var cell=path[i]
  var probe=Vector3(cell.x*PITCH,y+.88,cell.y*PITCH)
  if not g.visible_to(g.cam.position,probe,[g.player.get_rid()]):
   # Aim at the obstacle itself at arm's length, usually a closed door.
   if i<6:aim=probe+Vector3.UP*.38
   break
  aim=probe
 return aim

func follow(g,dt):
 visible=task!="" and g.dot.visible
 if not visible:return
 if task!=g.current_lead():task="";visible=false;return
 age-=dt
 if age<=0.:
  waypoint=route(g)
  age=.14+g.scheduler.pressure*.014 if g.walking else .22+g.scheduler.pressure*.04
 var dims=get_viewport_rect().size
 var center=dims*.5
 var p=g.cam.to_local(waypoint)
 var offset=g.cam.unproject_position(waypoint)-center if p.z<-.08 else Vector2(1 if p.x>=0 else -1,0)*dims.x
 var lim=Vector2(dims.x*.335,dims.y*.244)
 var scale_down=maxf(absf(offset.x)/lim.x,absf(offset.y)/lim.y)
 arrow=offset.normalized() if scale_down>1 else Vector2.ZERO
 position=center+offset/maxf(1,scale_down)
 queue_redraw()

func _draw():
 draw_circle(Vector2.ZERO,11,Color("060909bf"),true,-1,true)
 draw_arc(Vector2.ZERO,10,0,TAU,32,ink,1.6,true)
 if arrow.is_zero_approx():draw_circle(Vector2.ZERO,3.8,ink,true,-1,true)
 else:
  var normal=arrow.orthogonal()
  draw_polyline(PackedVector2Array([-arrow*3+normal*5,arrow*4,-arrow*3-normal*5]),ink,2.4,true)
