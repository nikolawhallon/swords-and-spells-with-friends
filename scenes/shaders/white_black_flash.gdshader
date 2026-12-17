shader_type canvas_item;

uniform vec3 pal0 : source_color = vec3(1.0, 0.9451, 0.9098); // #FFF1E8
uniform vec3 pal1 : source_color = vec3(0.0, 0.0, 0.0); // #000000

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (sin(10.0 * PI * TIME) > 0.0) {
		COLOR = vec4(pal0, c.a);
	} else {
		COLOR = vec4(pal1, c.a);
	}
}
