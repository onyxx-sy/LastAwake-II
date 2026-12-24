shader_type spatial;
render_mode unshaded,depth_draw_never,cull_disabled;
uniform sampler2D chart:filter_linear;
uniform vec3 origin;
uniform vec3 axis;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 to_ink=world-origin;
 float beam=smoothstep(.855,.965,dot(normalize(to_ink),axis));
 ALPHA=texture(chart,UV).a*beam*(1.-smoothstep(4.,8.,length(to_ink)));
 ALBEDO=vec3(.69,.94,1.)*1.3;
}
