shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never;
void fragment(){
 float edge=pow(clamp(length((UV-.5)*vec2(1.34,1.46)),.0,1.),3.);
 ALBEDO=vec3(.014,.035,.056);
 ALPHA=.25+edge*.29;
}
