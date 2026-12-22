shader_type spatial;
render_mode unshaded;
varying vec3 site;
void vertex(){site=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float layer(vec2 a){return fract(sin(dot(a,vec2(44.598,-17.17)))*4123.103);}
void fragment(){
 vec2 cell=vec2((site.x+site.z)/2.36,site.y/3.);
 float k=layer(floor(cell));
 vec2 p=fract(cell);
 float frame=step(abs(p.x-.5),.318)*step(abs(p.y-.52),.26)*step(.029,abs(p.x-.5));
 vec3 base=vec3(.008,.015,.022)*(.52+.3*k);
 vec3 c=mix(vec3(.26,.41,.62),vec3(.85,.51,.22),step(.893,k));
 ALBEDO=base+frame*(.013+step(.781,k)*k*.86)*c;
}
