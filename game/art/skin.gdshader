shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;
uniform sampler2D skin : source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D portrait : source_color,filter_linear_mipmap_anisotropic;
uniform float center = 409.0;
uniform bool wounded = false;
float noise_cell(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void fragment(){
 vec2 uv=UV2;
 vec2 p=uv*vec2(1536.,1024.);
 vec2 eye=(vec2(abs(p.x-center),p.y)-vec2(115.,435.))/vec2(60.,27.);
 float ed=length(eye);
 float w=smoothstep(.71,1.27,ed);
 vec3 tint=texture(skin,UV).rgb*vec3(.68,.56,.49);
 vec3 c=texture(portrait,uv).rgb;
 float k=smoothstep(.0,.97,COLOR.r)*w;
 ALBEDO=mix(tint,c*vec3(.72,.76,.78),k);
 ROUGHNESS=.62+clamp(.17*(1.-c.g),0.,.17);
 SPECULAR=.29;
 if(wounded && k>.01){
  vec2 q=(p-vec2(center,475.0))/vec2(273.,358.);
  float fleck=noise_cell(floor(p*.47));
  float ridges=sin(q.y*32.+sin(q.x*29.))*0.05+sin(q.y*12.)*.07;
  float trauma=1.-smoothstep(.26,.39,length((q-vec2(.45,.095))*vec2(.93,.65))+ridges+fleck*.083);
  float cut=1.-smoothstep(.012,.036,abs(q.x+.34-.26*q.y+.029*sin(q.y*22.)));
  float streak=step(.02,q.y)*step(q.y,.68)*smoothstep(.48,.96,cos(q.x*71.+q.y*.87))*smoothstep(.0,.27,q.x);
  float area=max(max(trauma,cut*.72),streak*.62)*k;
  ALBEDO=mix(ALBEDO*vec3(.76,.71,.67),vec3(.145,.006,.003)*(.19+fleck*.83),area);
  ROUGHNESS=mix(ROUGHNESS,.21,area);
 }
 RIM=.046;
 RIM_TINT=.54;
}
