shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform float size = 64.0;

// floor: dark blue -> warm grey
const vec3 src0 = vec3(0.114, 0.169, 0.325); // #1D2B53
uniform vec3 pal0 : source_color = vec3(0.635, 0.533, 0.475); // #A28879
// rug: dark purple -> yellow
const vec3 src1 = vec3(0.494, 0.145, 0.325); // #7E2553
uniform vec3 pal1 : source_color = vec3(1.0, 0.925, 0.153); // #FFEC27

void fragment() {
	float radius = 28.0 - 2.0 * sin(TIME * TAU * 30.0 / 64.0);
	if (distance(UV * size, vec2(size / 2.0)) > radius) {
		discard;
	}

	vec4 c = texture(screen_texture, SCREEN_UV);
	if (distance(c.rgb, src1) < 0.01) {
		COLOR = vec4(pal1, 1.0);
	} else if (distance(c.rgb, src0) < 0.01) {
		COLOR = vec4(pal0, 1.0);
	} else {
		discard;
	}
}