shader_type canvas_item;
render_mode unshaded;
uniform sampler2D source_art : source_color, filter_nearest, repeat_disable;
uniform float age = 0.0;
uniform vec4 glow_color : source_color = vec4(1.0,0.8,0.3,1.0);
void fragment() {
    vec4 art = texture(source_art, UV);
    float sweep = mod(age * 0.24, 1.8) - 0.4;
    float diagonal = UV.x * 0.55 + UV.y * 0.75;
    float shine = exp(-pow((diagonal-sweep)/0.07, 2.0));
    vec3 pearl = 0.5 + 0.5*cos(vec3(0.0,2.1,4.2) + diagonal*7.0 + age*0.5);
    // Keep dark voucher lettering dark; only the paper catches the foil light.
    float paper = smoothstep(0.20,0.7,dot(art.rgb,vec3(0.299,0.587,0.114)));
    vec3 rgb = mix(art.rgb, mix(vec3(1.0),pearl,0.28), shine*paper*0.40);
    rgb += glow_color.rgb * shine * (0.03 + paper*0.04);
    COLOR = vec4(rgb,art.a);
}
