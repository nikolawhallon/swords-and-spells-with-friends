shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform float size = 40.0; // the Light rect's size in px

// blue -> purple
const vec3 src0 = vec3(0.114, 0.169, 0.325); // #1D2B53
uniform vec3 pal0 : source_color = vec3(0.494, 0.145, 0.325); // #7E2553
// purple -> red
const vec3 src1 = vec3(0.494, 0.145, 0.325); // #7E2553
uniform vec3 pal1 : source_color = vec3(1.0, 0.0, 0.302); // #FF004D

void fragment() {
	// the cart's lighten_circle: radius 16 px, flickering by 2 (sin(f/64): one wave every 64 frames at 30 fps)
	float radius = 16.0 + 2.0 * sin(TIME * TAU * 30.0 / 64.0);
	if (distance(UV * size, vec2(size / 2.0)) > radius) {
		discard;
	}

	// each original colour has its own replacement - anything else is left alone
	vec4 c = texture(screen_texture, SCREEN_UV);
	if (distance(c.rgb, src1) < 0.01) {
		COLOR = vec4(pal1, 1.0);
	} else if (distance(c.rgb, src0) < 0.01) {
		COLOR = vec4(pal0, 1.0);
	} else {
		discard;
	}
}
