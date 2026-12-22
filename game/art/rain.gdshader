shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never;
float hash(vec2 q){
 return fract(51.9261*fract(dot(q,vec2(.06711056,.00583715))));
}
void fragment(){
 vec2 uv=UV*vec2(57.,29.);
 vec2 id=floor(uv);
 float key=hash(id);
 vec2 dr=fract(uv)-vec2(.15+.7*key,.5);
 dr.y+=sin(TIME*(.06+.19*key)+key*50.)*.29;
 float s=length(dr*vec2(1.,.72));
 float drop=(1.-smoothstep(.032,.096,s))*step(.77, key);
 float edge=pow(clamp(length((UV-.5)*vec2(1.34,1.46)),.0,1.),3.);
 ALBEDO=vec3(.11,.23,.31)+vec3(.22,.31,.4)*drop;
 ALPHA=.06+edge*.285+drop*.52;
}
