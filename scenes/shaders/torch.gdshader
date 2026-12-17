shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform float size = 40.0;

// blue -> purple
const vec3 src0 = vec3(0.114, 0.169, 0.325); // #1D2B53
uniform vec3 pal0 : source_color = vec3(0.494, 0.145, 0.325); // #7E2553
// purple -> red
const vec3 src1 = vec3(0.494, 0.145, 0.325); // #7E2553
uniform vec3 pal1 : source_color = vec3(1.0, 0.0, 0.302); // #FF004D
// honey lantern floor: warm grey -> orange
const vec3 src2 = vec3(0.635, 0.533, 0.475); // #A28879
uniform vec3 pal2 : source_color = vec3(1.0, 0.639, 0.0); // #FFA300
// honey lantern rug: yellow -> white
const vec3 src3 = vec3(1.0, 0.925, 0.153); // #FFEC27
uniform vec3 pal3 : source_color = vec3(1.0, 0.945, 0.910); // #FFF1E8

void fragment() {
	float radius = 16.0 + 2.0 * sin(TIME * TAU * 30.0 / 64.0);
	if (distance(UV * size, vec2(size / 2.0)) > radius) {
		discard;
	}

	vec4 c = texture(screen_texture, SCREEN_UV);
	if (distance(c.rgb, src1) < 0.01) {
		COLOR = vec4(pal1, 1.0);
	} else if (distance(c.rgb, src0) < 0.01) {
		COLOR = vec4(pal0, 1.0);
	} else if (distance(c.rgb, src2) < 0.01) {
		COLOR = vec4(pal2, 1.0);
	} else if (distance(c.rgb, src3) < 0.01) {
		COLOR = vec4(pal3, 1.0);
	} else {
		discard;
	}
}