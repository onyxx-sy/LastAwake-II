shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D video : filter_linear, repeat_disable;
uniform bool offline;
uniform bool tuning;
void fragment() {
 vec2 uv=UV-.5;
 float edge=dot(uv,uv);
 vec2 p=uv*(.985+.06*edge)+.5;
 float noise=fract(sin(dot(floor(p*vec2(244.,145.)),vec2(31.333,84.521))+floor(TIME*9.))*1421.773);
 vec3 c=texture(video,p).rgb;
 float level=dot(c,vec3(.21,.72,.07));
 float signal=offline ? .048+.10*noise : .042+min(.9,pow(level,.74)*1.46)+.037*noise;
 signal*=1.-edge*.72;
 signal*=1.-(.08+.08*cos(p.y*718.))*(1.-smoothstep(.004,.016,fwidth(p.y)));
 ALBEDO=tuning ? vec3(.08+.45*noise) : vec3(.72,1.,.92)*signal;
}
