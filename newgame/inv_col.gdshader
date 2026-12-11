shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
void fragment() {
	vec4 c = textureLod(screen_texture,SCREEN_UV,0.0).rgba;
	c.r = 1.0 - c.r;
	c.g = 1.0 -c.g;
	c.b = 1.0 - c.b;
	COLOR.rgba=c;
}

//void light() {
	// Called for every pixel for every light affecting the CanvasItem.
	// Uncomment to replace the default light processing function with this one.
//}
