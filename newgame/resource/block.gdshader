shader_type canvas_item;
render_mode unshaded;
uniform vec3 first_color;
uniform vec3 second_color ;
uniform float only_green;

vec2 rgb_to_hsv(vec3 rgb) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(rgb.bg, K.wz), vec4(rgb.gb, K.xy), step(rgb.b, rgb.g));
	vec4 q = mix(vec4(p.xyw, rgb.r), vec4(rgb.r, p.yzx), step(p.x, rgb.r));
	
	float d = q.x - min(q.w, q.y);
	float f = 1.0e-10;
	return vec2(abs(q.z + (q.w - q.y) / (6.0 * d + f)),q.x);
}

void fragment() {
	vec2 hs = rgb_to_hsv(COLOR.rgb);
	vec4 result=vec4(mix(first_color,second_color,hs.x*3.0)*hs.y,COLOR.a);
	COLOR=vec4(mix(result.x,0.0,only_green),result.y,mix(result.z,0.0,only_green),result.a);
}
