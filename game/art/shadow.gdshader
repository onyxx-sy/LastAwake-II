shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
varying float height;
varying vec3 world;
void vertex(){
 height=clamp((VERTEX.y+69.)/110.,0.,1.);
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 float t=TIME*3.3;
 float veil=sin(world.x*31.+sin(world.y*11.+t))+cos(world.z*27.+world.y*16.-t);
 float edge=pow(1.-abs(dot(normalize(VIEW),normalize(NORMAL))),2.1);
 ALBEDO=mix(vec3(.002,.006,.009),vec3(.39,.75,.73),edge*.75+.06*veil+.08*height);
 ALPHA=smoothstep(.0,.27,height+.04*veil)*(.91+.04*veil);
}
