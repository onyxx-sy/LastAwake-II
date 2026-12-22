shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx,cull_disabled;
void fragment(){
 vec2 q=UV2*2.-1.;
 float r=length(q);
 float ray=sin(atan(q.y,q.x)*35.+r*5.)*.17+.92;
 vec3 iris=mix(vec3(.069,.032,.011)*ray,vec3(.014,.007,.004),smoothstep(.72,.96,r));
 iris=mix(vec3(.003,.002,.001),iris,smoothstep(.33,.51,r));
 float h=(1.-smoothstep(.10,.18,distance(q,vec2(.31,.28))));
 ALBEDO=mix(iris,vec3(.32,.23,.214),smoothstep(.9,1.08,r))*clamp(1.-abs(q.y)*.48,.24,1.);
 EMISSION=vec3(.62,.57,.45)*h;
 ROUGHNESS=.39;
 SPECULAR=.18;
}
