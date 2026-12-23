"""Convert selected Scopia units, running Blender in the asset staging folder."""
import bpy,zipfile
from pathlib import Path
art=Path('../game/art/supply').resolve()
for f in 'cup keys basic_camera bague ceiling-lamp desk_lamp1 desk_lamp2 tubular_chair phone coffee_machine clothes-basket intercom_with_screen clothes-rack clothes-horse paperTowelHolder water_cooler foldedNewspaper newspapersPile office_chair medicoscopia_box medicoscopia_bottle penbox electricWheelchair step-ladder-metal open-cardboard-box inkjet_and_scanner_printer door glass_door'.split():
 d=Path('stage')/f
 with zipfile.ZipFile('props/'+f+'.zip') as z:
  for i in z.namelist():
   if Path(i).name==i:z.extract(i,d)
 bpy.ops.wm.read_factory_settings(use_empty=True)
 bpy.ops.wm.obj_import(filepath=str(next(d.glob("*.obj")).resolve()),forward_axis='NEGATIVE_Z',up_axis='Y')
 if f in ['door','glass_door']:
  print('DOOR',f,[(o.name,list(o.dimensions)) for o in bpy.context.scene.objects])
  for o in list(bpy.context.scene.objects):
   if 'opening' not in o.name or 'handle' in o.name:bpy.data.objects.remove(o,do_unlink=True)
  if not bpy.context.scene.objects:continue
 bpy.ops.export_scene.gltf(filepath=str(art/(f+'.glb')),export_format='GLB',export_image_format='AUTO',export_yup=True,export_animations=False)
