shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;
uniform sampler2D skin : source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D portrait : source_color,filter_linear_mipmap_anisotropic;
uniform float center = 409.0;
void fragment(){
 vec2 uv=UV2;
 vec2 p=uv*vec2(1536.,1024.);
 vec2 eye=(vec2(abs(p.x-center),p.y)-vec2(115.,435.))/vec2(60.,27.);
 float ed=length(eye);
 float w=smoothstep(.71,1.27,ed);
 vec3 tint=texture(skin,UV).rgb*vec3(.67,.52,.45);
 vec3 c=texture(portrait,uv).rgb;
 float k=smoothstep(.0,.97,COLOR.r)*w;
 ALBEDO=mix(tint,c*.73,k);
 ROUGHNESS=.62+clamp(.17*(1.-c.g),0.,.17);
 SPECULAR=.29;
 RIM=.095;
 RIM_TINT=.54;
}
