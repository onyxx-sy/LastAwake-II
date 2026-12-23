shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
uniform sampler2D shape : filter_linear_mipmap;
uniform sampler2D grit : filter_linear_mipmap,repeat_enable;
void fragment(){
 float wear=texture(grit,UV*1.72).r;
 float a=texture(shape,UV).a;
 ALBEDO=mix(vec3(.016,.004,.003),vec3(.113,.012,.007),wear);
 ROUGHNESS=.39+.56*wear;
 SPECULAR=.15;
 ALPHA=smoothstep(.03,.44,a)*(.45+.53*wear);
}
