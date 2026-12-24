shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform vec2 strike=vec2(.47,.44);
void fragment(){
 vec2 d=(UV-strike)*vec2(4.35,1.95);
 float r=length(d);
 float a=atan(d.y,d.x);
 float edge=.264+.073*sin(a*7.)+.047*cos(a*15.);
 if(r<edge)discard;
 float spokes=abs(sin(a*6.5+.55*sin(a*3.)+sin(r*53.)*.13+.043*cos(r*123.)))*max(.1,r);
 float m=(1.-smoothstep(.004,.016,spokes))*(1.-smoothstep(.51,1.49,r));
 float rim=1.-smoothstep(.0,.032,r-edge);
 float web=(1.-smoothstep(.006,.036,abs(sin(29.*r+sin(7.*a)*.74))))*(1.-smoothstep(.34,.69,r));
 ALBEDO=mix(vec3(.014,.035,.056),vec3(.78,.89,.92),m+rim+web);
 ALPHA=.4+.96*clamp(m+rim+web,0.,1.);
}
