shader_type spatial;
render_mode cull_front, unshaded, fog_disabled, depth_draw_never;
uniform sampler2D city : source_color,filter_linear_mipmap,repeat_enable;
varying vec3 dir;
void vertex(){dir=VERTEX;}
void fragment(){
 vec3 d=normalize(dir);
 vec2 p=vec2(atan(d.x,-d.z)*.15915494+.182,.5-asin(d.y)*.31831);
 vec3 c=texture(city,p).rgb;
 c=mix(c,vec3(dot(c,vec3(.21,.72,.07))),.25);
 ALBEDO=c*vec3(.225,.31,.405)+vec3(.008,.019,.032);
}
