import bpy,json,math
from pathlib import Path
from math import radians
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene;sc.render.fps=30
# Cinematic pose controls in local bone space. Keys are seconds and angles in degrees.
clips={
 'Sit':[
 (0,0,0,90,0,0,0,0,0,0,0,0,0,0),
 (.35,-.05,-.08,86,0,21,-24,14,-10,-20,-17,0,-12,0),
 (.96,-.24,-.14,81,0,28,-80,73,-17,-26,-48,-.01,-32,-25),
 (1.33,-.28,-.135,76,0,10,-86,86,-7,4,-21,-.03,-36,-13),
 (1.95,-.30,-.13,55,-16,10,-77,66,2,14,-26,-.003,-49,-9),
 (2.54,-.54,-.02,19,-52,17,-53,51,9,29,-36,.02,-43,-6),
 (3.15,-.72,.016,2,-81,7,-24,27,17,9,-14,0,-24,-4),
 (3.82,-.78,.008,0,-90,0,0,0,7,0,-10,0,-9,0),
 (4.85,-.78,.008,0,-90,0,0,0,0,0,-6,0,-7,0)],
 'Goodnight':[(0,0,0,0,0,0,0,0,0,0,0,0,0,0),(1,.011,0,0,0,1,0,0,3,-7,-24,.005,-6,0),(2,-.01,0,0,0,2,0,0,5,-11,-31,.011,-10,-2),(3.1,-.005,0,0,0,1,0,0,-4,1,-17,0,-12,0),(4,0,0,0,0,0,0,0,0,0,0,0,0,0)],
 'Release':[(0,0,0,0,0,0,0,0,0,0,0,0,0,0),(.17,.008,0,-3,0,0,0,0,3,-10,-14,.008,-5,0),(.66,0,0,0,0,0,0,0,-2,-2,-1,.005,0,0),(1,0,0,0,0,0,0,0,0,0,0,0,0,0)]
}
track={}
for name,keys in clips.items():
 ctl=bpy.data.objects.new(name,None);sc.collection.objects.link(ctl)
 for key in keys:
  for i,val in enumerate(key[1:]):
   prop=['x','y','yaw','recline','spine','thigh','knee','neck','shoulder','elbow','z','L_elbow','yawChest'][i]
   ctl[prop]=float(val if i in (0,1,10) else radians(val))
   ctl.keyframe_insert(data_path='["'+prop+'"]',frame=round(key[0]*30))
 action=ctl.animation_data.action;action.name=name
 for fc in action.fcurves:
  for k in fc.keyframe_points:k.interpolation='BEZIER';k.handle_left_type=k.handle_right_type='AUTO_CLAMPED'
 track[name]=[[round(fc.evaluate(i),6) for fc in action.fcurves] for i in range(round(keys[-1][0]*30)+1)]
sc.frame_end=146
bpy.ops.wm.save_as_mainfile(filepath='Performance.blend')
Path('../game/curves.json').write_text(json.dumps(track))
