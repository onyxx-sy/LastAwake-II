shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx,cull_back;
uniform sampler2D skin:source_color,filter_linear_mipmap;
uniform sampler2D bumps:hint_normal,filter_linear_mipmap;
uniform sampler2D transfer:source_color,filter_linear_mipmap;
uniform sampler2D crust:filter_linear_mipmap;
uniform sampler2D drops:source_color,filter_linear_mipmap;
void fragment(){
 vec2 q=(UV-vec2(.5,.304))*vec2(2.84,2.52);
 vec4 spray=texture(transfer,q*.94+vec2(.41,.44));
 vec4 clot=texture(transfer,vec2(-q.y,q.x)*.58+vec2(.66,.38));
 float flake=texture(crust,UV*3.4).r;
 float mask=1.-smoothstep(.23,.61,length((q-vec2(.13,.042))*vec2(1.46,.88)));
 float edge=texture(drops,(q-vec2(.12,.076))*1.38+.5).a;
 float trail=texture(transfer,q*vec2(1.25,.36)+vec2(.28,.29)).a;
 float stain=clamp(spray.a*.91+clot.a*.71+edge*.87+trail*.41,.0,1.)*mask;
 vec3 dry=mix(vec3(.174,.006,.003),vec3(.044,.002,.001),flake);
 ALBEDO=mix(texture(skin,UV).rgb*vec3(.69,.61,.53),dry,stain);
 NORMAL_MAP=texture(bumps,UV).rgb;
 ROUGHNESS=mix(.67,.14+flake*.26,stain);
 SPECULAR=.33+.22*stain;
}
