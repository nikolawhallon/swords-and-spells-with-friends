shader_type canvas_item;

uniform vec3 pal0 : source_color = vec3(1.0, 0.9451, 0.9098); // #FFF1E8

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (sin(30.0 * PI * TIME) > 0.0) {
		COLOR = vec4(pal0, c.a);
	}
}
