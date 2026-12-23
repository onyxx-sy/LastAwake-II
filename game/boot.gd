extends Node
# Preload the imported resources in bounded batches. Keep references until all
# instances are attached, including when running from an embedded Windows pack.
var retained=[]
var cover
func _ready():
 cover=preload("res://transition.gd").new()
 add_child(cover)
 var prefs="user://II24-config.json"
 var config=JSON.parse_string(FileAccess.get_file_as_string(prefs)) if FileAccess.file_exists(prefs) else {}
 var english=config is Dictionary and config.get("lang",0)==1
 cover.show_load("Opening the ward" if english else "فتح الجناح")
 await get_tree().process_frame
 await get_tree().process_frame
 var paths=JSON.parse_string(FileAccess.get_file_as_string("res://preload.json"))
 var waiting=[]
 var batch_size=1 if DisplayServer.get_name()=="headless" else 6
 var n=0
 var count=paths.size()
 while n<count or not waiting.is_empty():
  while n<count and waiting.size()<batch_size:
   var p=paths[n]
   n+=1
   if p.ends_with("_close.gltf"):continue
   if ResourceLoader.has_cached(p):continue
   if ResourceLoader.load_threaded_request(p)==OK:waiting.append(p)
  for p in waiting.duplicate():
   var status=ResourceLoader.load_threaded_get_status(p)
   if status==ResourceLoader.THREAD_LOAD_IN_PROGRESS:continue
   if status==ResourceLoader.THREAD_LOAD_LOADED:retained.append(ResourceLoader.load_threaded_get(p))
   waiting.erase(p)
  cover.advance(.83*(n-waiting.size())/float(count))
  await get_tree().process_frame
 cover.caption.text="Waking up" if english else "قبل الاستيقاظ"
 cover.advance(.88)
 await get_tree().process_frame
 var game=load("res://main.tscn").instantiate()
 add_child(game)
 retained.clear()
 cover.advance(.98)
 await get_tree().process_frame
 await get_tree().process_frame
 await cover.finish()
 cover.queue_free()
