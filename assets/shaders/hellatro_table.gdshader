shader_type canvas_item;
// Procedural liquid paint: a low-resolution, domain-warped field with no textures.
uniform vec4 deep_color : source_color = vec4(0.055,0.23,0.20,1.0);
uniform vec4 paint_color : source_color = vec4(0.15,0.43,0.32,1.0);
uniform vec4 light_color : source_color = vec4(0.28,0.52,0.37,1.0);
uniform float flow_time = 0.0;
uniform float score_pulse : hint_range(0.0,1.0) = 0.0;
vec2 rotate_paint(vec2 p,float angle) {
 float s=sin(angle);
 float c=cos(angle);
 return vec2(c*p.x-s*p.y,s*p.x+c*p.y);
}
void fragment() {
 vec2 pixels=vec2(480.0,313.0);
 vec2 uv = (floor(UV*pixels)+0.5)/pixels;
 float t=flow_time;
 vec2 p = (uv-vec2(0.52,0.49))*vec2(1.53,1.0);
 float radius = length(p);
 vec2 flow=rotate_paint(p,radius*2.7+t*0.055+sin(t*0.13)*0.26)*4.4;
 flow*=1.0-score_pulse*0.035;
 for (int i=0;i<5;i++) {
  float f=float(i);
  flow+=0.38*vec2(sin(flow.y*1.35+t*0.21+f*1.6),cos(flow.x*1.23-t*0.17-f*1.1));
  flow=rotate_paint(flow,0.14*sin(t*0.08+f*1.4));
 }
 float ribbon=sin(flow.x*1.9+flow.y*0.65+sin(flow.y*2.6+t*0.18)*0.9)*0.5+0.5;
 float band=smoothstep(0.15,0.85,ribbon);
 // Stepped ink boundaries keep the paint visibly pixelated beneath the CRT.
 band=mix(band,floor(band*7.0)/7.0,0.72);
 vec3 color=mix(deep_color.rgb,paint_color.rgb,band);
 color=mix(color,light_color.rgb,smoothstep(0.88,0.995,ribbon)*0.42);
 float grain=fract(sin(dot(floor(uv*pixels),vec2(12.9898,78.233)))*43758.5453)-0.5;
 float edge=1.0-smoothstep(0.3,1.05,radius)*0.27;
 color=(color+grain*0.013)*edge;
 color*=1.0+score_pulse*0.12;
 COLOR=vec4(color,1.0);
}
