extends CanvasLayer

var curtain=ColorRect.new()
var progress=ColorRect.new()
var caption=Label.new()
var emblem=TextureRect.new()
var active=false
var amount=0.
var _fade

func _ready():
 layer=40
 add_child(curtain)
 curtain.color=Color("05090c")
 curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 curtain.add_child(emblem)
 emblem.texture=preload("res://art/emblem.svg")
 emblem.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 emblem.set_anchors_preset(Control.PRESET_CENTER)
 emblem.position=curtain.size*.5-Vector2(45,99)
 emblem.size=Vector2(90,90)
 var track=ColorRect.new()
 curtain.add_child(track)
 track.set_anchors_preset(Control.PRESET_CENTER)
 track.position=curtain.size*.5+Vector2(-147,38)
 track.size=Vector2(294,2)
 track.color=Color("272524")
 track.add_child(progress)
 progress.color=Color("c64037")
 curtain.add_child(caption)
 caption.set_anchors_preset(Control.PRESET_CENTER)
 caption.size=Vector2(800,55)
 caption.position=curtain.size*.5+Vector2(-400,58)
 caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 caption.add_theme_color_override("font_color",Color("d8cbb5"))
 caption.add_theme_font_override("font",preload("res://art/arabic.ttf"))
 caption.add_theme_font_size_override("font_size",19)
 visible=false

func show_load(txt):
 if _fade and _fade.is_valid():_fade.kill()
 curtain.modulate.a=1.
 visible=true
 active=true
 caption.text=txt
 amount=0.
 progress.size=Vector2(1,2)

func advance(value):
 amount=clampf(value,0.,1.)
 progress.size=Vector2(maxf(1,294*amount),2.)

func _process(_dt):
 if visible:emblem.modulate.a=.89+.11*sin(Time.get_ticks_msec()*.004)

func finish():
 advance(1.)
 _fade=create_tween()
 _fade.tween_property(curtain,"modulate:a",0.,.32).set_trans(Tween.TRANS_SINE)
 await _fade.finished
 visible=false
 active=false
