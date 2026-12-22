extends SceneTree
var g
func _initialize():call_deferred("test")
func shot(label,p,q):
 g.player.position=p+Vector3.UP*.021
 var dir=q-(p+Vector3.UP*1.6)
 g.facing=atan2(-dir.x,-dir.z)
 g.pitch=asin(dir.normalized().y)
 g.veil.color.a=0
 g.hint_time=0
 g.guide_until=0
 g.scene_origin=Vector3(999,999,999)
 await g.snap(label)
 print("DRAW ",label," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
func test():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.replay_test=true
 g.opt.aa=0
 g.opt.vsync=0
 g.opt.limit=0
 g.opt.lang=0
 g.apply_settings()
 root.size=Vector2i(992,558)
 await g.snap("title")
 g.start_run({"version":3,"stage":0,"z":10.9})
 await shot("torch",Vector3(0,0,10.775),Vector3(.66,.83,8.38))
 g.interact("torch")
 await shot("light",Vector3(0,0,7.23),Vector3(.5,0,-1.47))
 g.start_run({"version":3,"stage":4,"story":{"torch":true,"ok3":true,"ok15":true},"z":-26.5})
 g.veil.color.a=0
 await shot("stairs",Vector3(0,0,-25),Vector3(6,1.9,-26.5))
 await shot("bridge",Vector3(-14.55,-4,-32.5),Vector3(-25,-2.62,-32.5))
 await shot("window",Vector3(-17.25,-4,-32.44),Vector3(-19,-1.84,-25.5))
 for i in [3,20,12,18,6,7,5,17,21,0]:
  var p=g.cells[i]
  var near=g.unit_approach[i]
  var dir=g.items["unit"+str(i)][0]-p
  dir.y=0
  var rot=dir.normalized()
  await shot(g.tag(i),p-rot*2.83,p+rot*2+Vector3.UP*1.33)
  if i==18:
   for j in g.foreground:print(j)
   await shot("autopsy",p-Vector3(1.38,0,1.26),p+Vector3(3.55,1.27,2.1))
  if i in [12,18]:await shot(g.tag(i)+"-b",p+rot*1.45,p-rot*1.89+Vector3.UP*1.12)
  if i==6:
   g.hint()
   await g.snap("h")
   g.hint_step=1
   g.open_hint()
   await g.snap("sol")
   g.leave_hint(true)
   await g.snap("point")
   g.inventory()
   await g.snap("bag")
   g.inventory(2)
   await g.snap("bag2")
   g.back()
  if i==3:
   g.camera_screen(0)
   await g.snap("feed0")
   g.camera_screen(1)
   await g.snap("feed1")
   g.back()
 g.pause_menu()
 g.settings(4)
 await g.snap("opt")
 g.opt.mic=1
 g.settings(5)
 await g.snap("mic")
 print("SCENES DONE")
 quit()

