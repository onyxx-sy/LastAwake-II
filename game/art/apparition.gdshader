shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
varying vec3 world;
varying float height;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 height=VERTEX.y;
 VERTEX.x+=.016*sin(TIME*2.7+world.y*16.)*(1.-smoothstep(.12,1.58,height));
}
void fragment(){
 float rim=pow(1.-abs(dot(normalize(NORMAL),normalize(VIEW))),2.3);
 float ripple=.5+.5*sin(world.y*13.+TIME*2.61+sin(world.x*24.+TIME));
 ALBEDO=mix(vec3(.006,.026,.034),vec3(.31,.58,.61),rim*.79+ripple*.09);
 ALPHA=(.58+.29*rim+.09*ripple)*smoothstep(.12,1.13,height+ripple*.15);
}
