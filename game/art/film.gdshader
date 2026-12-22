shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D frame : source_color, filter_linear_mipmap;
void fragment() {
 float beat=floor(TIME*11.);
 vec2 uv=UV+vec2(.0006*cos(beat),.0014*sin(beat));
 vec3 raw=texture(frame,uv).rgb;
 float luma=dot(raw,vec3(.30,.59,.11));
 vec2 v=uv-.5;
 float falloff=1.-1.21*dot(v,v);
 float grain=fract(52.982*fract(dot(FRAGCOORD.xy+beat,vec2(.06711056,.00583715))))-.5;
 float scratch=step(.998,fract(sin(floor(uv.x*480.)+floor(beat*.35))*4532.));
 ALBEDO=vec3(1.,.872,.694)*(.047+pow(luma,.65)*1.8)*falloff*(1.+.037*cos(beat))+grain*.062+scratch*.105;
}
