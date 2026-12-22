extends SceneTree
# Original stills, exposed in the game world from the viewpoint of a second
# visitor. Writes ten JPEGs into an existing LAST_AWAKE_QA output directory.
var g
func _initialize():call_deferred("test")
func frame(i,eye,at,angle):
 g.shot(eye,at,angle)
 g.visibility_update(1.)
 for k in 3:await process_frame
 root.get_texture().get_image().save_jpg(OS.get_environment("LAST_AWAKE_QA")+"reel%d.jpg"%i,.96)
func test():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.replay_test=true
 g.opt.aa=0
 g.opt.lang=1
 g.apply_settings()
 root.size=Vector2i(640,450)
 g.start_run()
 g.wake()
 g.silence()
 g.set_process(false)
 g.set_physics_process(false)
 g.ui.visible=false
 g.cam.cull_mask=128|2|256
 g.spot.visible=false
 g.env.ambient_light_energy=.42
 g.hall_ghost.visible=true
 g.hall_ghost.position=Vector3(-10.93,0,-16.73)
 g.hall_ghost.rotation.y=-1.24
 await frame(0,Vector3(-7.3,1.51,-13),Vector3(-11,1.31,-15.86),26)
 g.hall_ghost.visible=false
 await frame(1,Vector3(1.37,1.77,-22.82),Vector3(2.51,1.57,-24.76),22)
 await frame(2,Vector3(-7.6,5.25,-15.2),Vector3(-6.43,5.19,-18.68),32)
 await frame(3,Vector3(-10.13,5.55,-16.46),Vector3(-10.34,4.87,-17.32),23)
 await frame(4,Vector3(-8.87,9.74,-20.56),Vector3(-7.41,8.84,-17.5),39)
 await frame(5,Vector3(-3.1,10.3,-32.79),Vector3(-2.01,8.87,-35.81),31)
 await frame(6,Vector3(2.17,9.55,-18),Vector3(1.,9.26,-21),42)
 var key=Node3D.new()
 g.add_child(key)
 key.position=Vector3(1.577,9.0,-20.761)
 g.item_shape(key,"key")
 key.rotation=Vector3(.32,-PI*0.5,0)
 key.scale=Vector3.ONE*1.65
 for n in key.find_children("*","VisualInstance3D",true,false):n.layers=128
 g.pull_handle(g.doors.mortuary.leaf,1.)
 await frame(7,Vector3(2.23,9.21,-20.41),Vector3(1.56,9.044,-20.79),35)
 key.visible=false
 g.doors.mortuary.leaf.rotation.y=1.48
 g.doctor.visible=true
 g.doctor.position=Vector3(1,8,-21.68)
 g.doctor.rotation.y=.07
 await frame(8,Vector3(1.,9.48,-18.92),Vector3(.92,9.53,-21.84),21)
 g.doctor.visible=false
 await frame(9,Vector3(1.,9.48,-18.92),Vector3(.92,9.53,-21.84),21)
 g.free()
 await process_frame
 quit()
