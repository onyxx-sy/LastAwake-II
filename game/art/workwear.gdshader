shader_type spatial;
render_mode cull_disabled;
uniform sampler2D fabric : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D weave : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D seams : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D folds : filter_linear_mipmap;
uniform float tailoring = 1.;
uniform vec3 dye : source_color = vec3(1.);
void fragment() {
 float crease = mix(1.,texture(folds,UV).r,tailoring*.56);
 vec3 fine=texture(weave,UV*4.).xyz;
 vec3 n=texture(seams,UV).xyz;
 NORMAL_MAP=mix(fine,n,.72*tailoring);
 NORMAL_MAP_DEPTH=.47;
 float fleck=dot(texture(fabric,UV*3.).rgb,vec3(.22,.55,.23));
 ALBEDO=COLOR.rgb*dye*(1.03+.7*fleck)*crease;
 ROUGHNESS=.86;
}
