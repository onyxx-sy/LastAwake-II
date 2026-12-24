shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D rubber:source_color,filter_linear_mipmap;
uniform sampler2D relief:hint_normal,filter_linear_mipmap;
uniform sampler2D wear:filter_linear_mipmap;
uniform vec3 first;
uniform vec3 second;
uniform vec3 end_point;
uniform vec3 guide;
uniform float radius;
uniform vec3 dye:source_color;
void vertex(){
 float t=clamp(VERTEX.y,0.,1.);
 vec3 a=mix(vec3(0.),first,t);
 vec3 b=mix(first,second,t);
 vec3 c=mix(second,end_point,t);
 vec3 ab=mix(a,b,t),bc=mix(b,c,t);
 vec3 along=normalize(bc-ab);
 vec3 side=normalize(cross(along,guide));
 vec3 front=cross(side,along);
 vec3 radial=normalize(side*VERTEX.x+front*VERTEX.z);
 VERTEX=mix(ab,bc,t)+radius*radial;
 NORMAL=radial;
 TANGENT=along;
 BINORMAL=normalize(cross(radial,along));
}
void fragment(){
 vec3 grain=texture(rubber,UV).rgb;
 ALBEDO=dye*(.58+grain*1.65);
 ROUGHNESS=clamp(texture(wear,UV).r,.29,.72);
 NORMAL_MAP=texture(relief,UV).rgb;
 NORMAL_MAP_DEPTH=.65;
}
