shader_type canvas_item;
uniform float left;
uniform float width;
uniform bool reverse;
void fragment(){
 float t=clamp((SCREEN_UV.x-left)/max(.001,width),0.,1.);
 COLOR.a*=smoothstep(.015,.96,reverse?t:1.-t);
}
