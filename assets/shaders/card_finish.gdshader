shader_type canvas_item;
render_mode unshaded;
uniform int finish = 0;
uniform sampler2D source_art : filter_nearest;
uniform sampler2D print_art : filter_linear_mipmap;
uniform bool detailed_print = false;
uniform vec2 art_pixel_size = vec2(0.015625);
uniform bool key_blue = false;

vec4 art_sample(vec2 uv) {
	if (uv.x<0.0 || uv.y<0.0 || uv.x>1.0 || uv.y>1.0) return vec4(0.0);
	vec4 art=detailed_print ? texture(print_art,uv) : texture(source_art,uv);
	if (key_blue && art.b>0.45 && art.b>max(art.r,art.g)*1.6) return vec4(0.0);
	return art;
}

vec3 spectrum(float hue) {
	return clamp(abs(fract(hue+vec3(0.0,0.666667,0.333333))*6.0-3.0)-1.0,0.0,1.0);
}

void fragment() {
	vec2 p=floor(UV*vec2(128.0,192.0))/vec2(128.0,192.0);
	float t=TIME;
	float ripple=sin(p.x*10.0+t*0.48)+sin(p.y*13.0-t*0.37)+sin((p.x+p.y)*8.0+t*0.29);
	float glint=pow(max(0.0,sin((p.x*0.65+p.y)*11.0-t*1.4+ripple*0.3)),12.0);
	vec3 ink;
	float alpha;
	if (finish==0) {
		float rings=pow(max(0.0,sin(length((p-0.5)*vec2(1.0,0.7))*56.0-t*0.8)),16.0);
		ink=mix(vec3(0.16,0.40,0.88),vec3(0.9,1.0,1.0),max(glint,rings*0.7));
		alpha=0.18+max(glint,rings*0.6)*0.64;
	} else if (finish==1) {
		float grid=pow(max(0.0,cos((p.x+p.y)*58.0)*cos((p.x-p.y)*58.0)),10.0);
		ink=mix(spectrum(ripple*0.12+t*0.045+p.y*0.25),vec3(1.0),grid*0.6+glint*0.3);
		alpha=0.32+grid*0.32+glint*0.3;
	} else if (finish==2) {
		ink=spectrum(ripple*0.19+p.x*0.24+t*0.07)*0.8+vec3(0.2);
		ink=mix(ink,vec3(1.0),glint*0.5);
		alpha=0.64+glint*0.25;
	} else if (finish==3) {
		ink=mix(vec3(0.03,0.06,0.1),vec3(0.54,0.93,0.87),glint);
		alpha=0.7;
	} else if (finish==4) {
		vec4 art=art_sample(UV);
		// A slow spectral wipe reveals the original art between Void phases.
		ink=mix(vec3(1.0)-art.rgb,vec3(0.36,0.85,0.86),0.12);
		ink=mix(ink,vec3(0.94,0.79,1.0),glint*0.14);
		float phase=sin(t*0.78);
		float edge=phase*1.35+0.5;
		float wave=UV.y+sin(UV.x*13.0+t*1.4)*0.065;
		float void_amount=smoothstep(wave-0.13,wave+0.13,edge);
		float seam=(1.0-abs(void_amount*2.0-1.0))*0.32;
		ink=mix(art.rgb,ink,void_amount)+vec3(0.25,0.12,0.45)*seam;
		alpha=art.a;
	} else if (finish==5) {
		float edge=pow(abs(p.x-0.5)*2.0,5.0);
		float tongues=0.16+0.12*sin(p.x*27.0+t*4.0)+0.08*sin(p.x*53.0-t*6.0);
		float flame=smoothstep(0.0,0.06,p.y-(0.96-tongues-edge*0.4));
		float flicker=sin(p.y*24.0+t*7.0+sin(p.x*38.0+t))*0.5+0.5;
		ink=mix(vec3(0.85,0.06,0.01),vec3(1.0,0.83,0.18),pow(p.y,3.0));
		alpha=flame*(0.45+flicker*0.5)*smoothstep(0.0,0.08,1.0-p.y);
	} else if (finish==6) {
		float cross=max(1.0-smoothstep(0.015,0.035,abs(p.x-p.y)),1.0-smoothstep(0.015,0.035,abs(p.x+p.y-1.0)));
		ink=mix(vec3(0.03,0.02,0.04),vec3(0.96,0.16,0.22),cross);
		alpha=0.32+cross*0.52;
	} else if (finish==7) {
		vec4 art=art_sample(UV);
		float gray=dot(art.rgb,vec3(0.3,0.59,0.11));
		ink=mix(vec3(gray),art.rgb,0.16)*0.57;
		alpha=art.a*0.65;
	} else if (finish==8 || finish==9) {
		float oil=sin(p.x*17.0+p.y*9.0+t*0.65+sin(p.y*16.0-t*0.8)*2.0);
		ink=finish==8 ? spectrum(oil*0.22+t*0.025)*0.7+vec3(0.16,0.23,0.3) : mix(vec3(0.32,0.46,0.73),vec3(1.0,0.86,0.48),oil*0.5+0.5);
		alpha=pow(abs(oil),4.0)*0.6+glint*0.32;
	} else if (finish==10) {
		vec2 q=(p-0.5)*vec2(1.0,1.0);
		float radius=length(q);
		float spiral=sin(atan(q.y,q.x)*4.0-radius*38.0+t*2.2);
		ink=mix(vec3(0.18,0.04,0.4),vec3(0.12,0.95,0.83),spiral*0.5+0.5);
		alpha=pow(max(0.0,spiral),3.0)*0.55*(1.0-smoothstep(0.20,0.5,radius));
	} else if (finish==11) {
		vec2 q=p-0.5;
		float radius=length(q);
		float smoke=sin(atan(q.y,q.x)*3.0-radius*21.0+t*0.9+sin(p.y*15.0+t))*0.5+0.5;
		ink=mix(vec3(0.09,0.13,0.23),vec3(0.48,0.26,0.67),smoke);
		alpha=smoke*0.65*(1.0-smoothstep(0.18,0.52,radius));
	} else if (finish==12) {
		float radius=length((p-0.5)*vec2(1.0,1.0));
		float ray=pow(max(0.0,cos(atan(p.y-0.5,p.x-0.5)*8.0)),20.0);
		ink=vec3(1.0,0.97,0.84);
		alpha=(exp(-radius*11.0)+ray*0.12)*(1.0-smoothstep(0.12,0.5,radius));
	} else {
		vec2 pad=art_pixel_size*2.0;
		vec2 uv=UV*(vec2(1.0)+pad*2.0)-pad;
		vec4 art=art_sample(uv);
		float edge=art.a;
		for (int y=-1;y<=1;y++) {
			for (int x=-1;x<=1;x++) {
				edge=max(edge,art_sample(uv+vec2(float(x),float(y))*art_pixel_size).a);
			}
		}
		ink=art.a>0.01 ? art.rgb : vec3(0.025,0.03,0.025);
		alpha=edge;
	}
	COLOR=vec4(ink,alpha);
}
