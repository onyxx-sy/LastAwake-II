shader_type sky;
uniform sampler2D city : source_color,filter_linear_mipmap,repeat_enable;
void sky(){
 vec3 d=normalize(EYEDIR);
 vec2 p=vec2(atan(d.x,-d.z)*.15915494+.182,.5-asin(d.y)*.31831);
 vec3 c=texture(city,p).rgb;
 c=mix(c,vec3(dot(c,vec3(.21,.72,.07))),.25);
 COLOR=c*vec3(.104,.173,.279)+vec3(.004,.009,.021);
}
