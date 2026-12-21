shader_type canvas_item;

uniform vec3 outline_color : source_color = vec3(0.761, 0.765, 0.780); // #C2C3C7

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 c = texture(TEXTURE, UV);

	vec2 r = UV + vec2(px.x, 0.0);
	vec2 l = UV - vec2(px.x, 0.0);
	vec2 u = UV - vec2(0.0, px.y);
	vec2 d = UV + vec2(0.0, px.y);

	// the alpha of the right pixel is either texture(TEXTURE, r).a
	// if the right pixel is present, or we forcibly set it to 0.0
	// if the right pixel is not present (i.e. if that pixel is out of bounds
	// of the sprite) - same for left, up, and down
	float ar = r.x > 1.0 ? 0.0 : texture(TEXTURE, r).a;
	float al = l.x < 0.0 ? 0.0 : texture(TEXTURE, l).a;
	float au = u.y < 0.0 ? 0.0 : texture(TEXTURE, u).a;
	float ad = d.y > 1.0 ? 0.0 : texture(TEXTURE, d).a;

	bool alpha_around = (al < 0.1 || ar < 0.1 || au < 0.1 || ad < 0.1);

	if (c.a > 0.9 && alpha_around) {
		COLOR = vec4(outline_color, 1.0);
	} else {
		COLOR = vec4(0.0);
	}
}