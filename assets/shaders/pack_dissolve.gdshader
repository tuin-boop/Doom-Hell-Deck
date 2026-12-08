shader_type canvas_item;
render_mode unshaded;
uniform sampler2D source_art : source_color, filter_nearest;
uniform sampler2D noise_grid : filter_linear, repeat_disable;
uniform vec4 source_region = vec4(0.0,0.0,1.0,1.0);
uniform float cutoff = -0.08;
uniform vec4 edge_color : source_color = vec4(1.0,0.8,0.3,1.0);
void fragment() {
    vec4 art=texture(source_art,source_region.xy+UV*source_region.zw);
    float field=texture(noise_grid,(UV*vec2(24.0,36.0)+vec2(0.5))/vec2(25.0,37.0)).r;
    float distance=field-cutoff;
    float gold=1.0-smoothstep(0.0,0.045,distance);
    float white=1.0-smoothstep(0.0,0.012,distance);
    vec3 rgb=mix(art.rgb,edge_color.rgb,gold*0.8);
    rgb=mix(rgb,vec3(1.0,0.98,0.91),white);
    COLOR=vec4(rgb,art.a*smoothstep(-0.003,0.003,distance));
}
