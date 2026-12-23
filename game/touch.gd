extends Control
# Every contact owns one action until lift. Menus use Godot's normal GUI path.
var game
var held={}
var points={}
var origin=Vector2.ZERO
var stick=Vector2.ZERO
var sprint=false
var crouch=false
var buttons={}
var mode=""
var locale=-1
var extent=Vector2.ZERO
var flash=false
var ready_to_use=false
const INK=Color("061016a5")
const EDGE=Color("c4d2cc99")
const ACTIVE=Color("f1c179")
const WHITE=Color("eeeee5")

func attach(host):
 game=host
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 sync()

func cancel():
 held.clear()
 points.clear()
 stick=Vector2.ZERO
 queue_redraw()

func button(id,x,y,rad,ar,en):
 buttons[id]=[Vector2(x,y),rad,game.t(ar,en)]

func sync():
 var dims=get_viewport_rect().size
 var next=game.state
 if next=="play":
  if game.closeup:next="paper"
  elif game.kick_age>=0:next="kick"
 var focus=game.focus!=""
 if focus!=ready_to_use or flash!=game.flashlight:
  ready_to_use=focus
  flash=game.flashlight
  queue_redraw()
 if next==mode and extent==dims and locale==game.opt.lang:return
 cancel()
 extent=dims
 locale=game.opt.lang
 mode=next
 visible=mode in ["intro","door","play","paper","ending"]
 if not visible:return
 buttons.clear()
 var w=dims.x
 var h=dims.y
 var pad=84.
 if OS.get_name()=="Android":
  var safe=DisplayServer.get_display_safe_area()
  var window=DisplayServer.window_get_size()
  if safe.size.x>0:pad=maxf(pad,maxf(safe.position.x,window.x-safe.end.x)*w/maxi(1,window.x)+46.)
 if mode=="paper":
  button("lower",w-pad,h-95,54,"إعادة","Lower")
  return
 button("pause",pad,74,40,"Ⅱ","Ⅱ")
 if mode=="intro":button("skip",w-pad,74,47,"تخطّي","Skip")
 if mode!="play":return
 button("hint",pad+100,74,40,"تلميح","Hint")
 button("bag",w-pad,h-89,48,"حقيبة","Bag")
 button("light",w-pad-117,h-89,48,"ضوء","Light")
 button("use",w-pad-35,h-235,67,"تفاعل","Use")
 button("duck",pad+213,h-85,44,"انحنِ","Duck")
 button("run",pad+213,h-192,44,"ركض","Run")
 origin=Vector2(pad+55,h-148)

func lit(id):
 return held.values().has(id) or (id=="run" and sprint) or (id=="duck" and crouch) or (id=="light" and flash) or (id=="use" and ready_to_use)

func _draw():
 if not visible:return
 if mode=="play":
  draw_circle(origin,85,Color("07121853"))
  draw_arc(origin,85,0,TAU,64,EDGE,1.9,true)
  draw_circle(origin+stick*57,33,Color("adbabf66"))
  draw_arc(origin+stick*57,33,0,TAU,40,ACTIVE if stick.length()>.08 else EDGE,2.,true)
 for id in buttons:
  var b=buttons[id]
  var p=b[0]
  var r=b[1]
  var live=lit(id)
  draw_circle(p,r,Color("332314bb") if live else INK)
  draw_arc(p,r,0,TAU,60,ACTIVE if live else EDGE,2.4 if live else 1.4,true)
  if id=="use" and game.pry_id!="":
   draw_arc(p,r-5,-PI*.5,-PI*.5+TAU*game.pry_age,60,ACTIVE,3.,true)
  if id=="pause":
   for x in [-9,4]:draw_rect(Rect2(p+Vector2(x,-11),Vector2(5,22)),WHITE)
  else:
   var fs=27 if id=="use" else 21
   var font=game.font
   var y=(font.get_ascent(fs)-font.get_descent(fs))*.5
   draw_string(font,p+Vector2(-r,y),b[2],HORIZONTAL_ALIGNMENT_CENTER,2*r,fs,ACTIVE if live else WHITE)

func action(id):
 match id:
  "hint":game.direction_hint()
  "use":game.interact(game.focus)
  "light":
   if game.owns_light():
    game.flashlight=not game.flashlight
    if game.flashlight:game.equip("torch")
    game.audio("click",-14,false,1.51)
  "pause":game.pause_menu()
  "bag":game.inventory()
  "run":
   sprint=not sprint
   if sprint:crouch=false
  "duck":
   crouch=not crouch
   if crouch:sprint=false
  "lower":game.closeup=false;game.paper_view.visible=false
  "skip":game.wake()

func touch_slot(p):
 if not game.bag_ui.visible:return false
 for n in 5:
  var tile=game.belt[n][0]
  if not tile.visible or not tile.get_global_rect().has_point(p):continue
  var count=mini(5,game.bag.size())
  var start=clampi(game.bag.find(game.held_id())-2,0,game.bag.size()-count)
  var id=game.bag[start+n]
  game.equip(id)
  if id in game.records:game.read_page(id)
  return true
 return false

func handle(e):
 var i=e.index
 var p=e.position
 if e is InputEventScreenTouch and (not e.pressed or e.canceled):
  var old=held.get(i,"")
  if old=="walk":stick=Vector2.ZERO
  held.erase(i)
  points.erase(i)
  queue_redraw()
  return old!=""
 sync()
 if mode=="hint":
  if e is InputEventScreenTouch:
   game.prev="play"
   game.resume()
  return true
 if not visible:return mode=="kick"
 if e is InputEventScreenTouch:
  if game.pry_id!="":return true
  for id in buttons:
   var b=buttons[id]
   if p.distance_to(b[0])>b[1]+6:continue
   if not held.values().has(id):
    held[i]=id
    action(id)
    queue_redraw()
   return true
  if mode=="paper":
   held[i]="paper"
   points[i]=p
  if mode!="play" or touch_slot(p):return true
  if p.x<extent.x*.4 and not held.values().has("walk"):
   held[i]="walk"
   origin=p
   stick=Vector2.ZERO
   queue_redraw()
  elif not held.values().has("look"):held[i]="look"
  return true
 if game.pry_id!="":return true
 match held.get(i,""):
  "walk":
   var delta=p-origin
   stick=delta.limit_length(86.)/86.
   if stick.length()<.09:stick=Vector2.ZERO
   queue_redraw()
  "look":
   var motion=e.relative*game.opt.sens*.000081
   game.facing-=motion.x
   game.pitch=clampf(game.pitch-motion.y*(1 if not game.opt.invert else -1),-1.42,1.42)
   game.lag=(game.lag+e.relative*.16).limit_length(48)
  "paper":
   if points.size()==2:
    var other=points[points.keys()[0] if points.keys()[0]!=i else points.keys()[1]]
    game.page_scale=clampf(game.page_scale+(p.distance_to(other)-points[i].distance_to(other))*.003,1.05,1.85)
   else:
    game.paper_view.rotation.y=clampf(game.paper_view.rotation.y+.003*e.relative.x,-.61,.61)
    game.paper_view.rotation.x=clampf(game.paper_view.rotation.x+.003*e.relative.y,-.56,.56)
   points[i]=p
 return true
