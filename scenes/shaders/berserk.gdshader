shader_type canvas_item;

// black -> dark purple
const vec3 src0 = vec3(0.0, 0.0, 0.0); // #000000
uniform vec3 pal0 : source_color = vec3(0.494, 0.145, 0.325); // #7E2553
// dark blue -> dark purple
const vec3 src1 = vec3(0.114, 0.169, 0.325); // #1D2B53
uniform vec3 pal1 : source_color = vec3(0.494, 0.145, 0.325); // #7E2553

// dark purple -> red
const vec3 src2 = vec3(0.494, 0.145, 0.325); // #7E2553
uniform vec3 pal2 : source_color = vec3(1.0, 0.0, 0.302); // #FF004D
// dark green -> red
const vec3 src3 = vec3(0.0, 0.529, 0.318); // #008751
uniform vec3 pal3 : source_color = vec3(1.0, 0.0, 0.302); // #FF004D
// brown -> dark red
const vec3 src4 = vec3(0.671, 0.322, 0.212); // #AB5236
uniform vec3 pal4 : source_color = vec3(1.0, 0.0, 0.302); // #FF004D
// dark grey -> red
const vec3 src5 = vec3(0.373, 0.341, 0.310); // #5F574F
uniform vec3 pal5 : source_color = vec3(1.0, 0.0, 0.302); // #FF004D
// lavender -> red
const vec3 src6 = vec3(0.514, 0.463, 0.612); // #83769C
uniform vec3 pal6 : source_color = vec3(1.0, 0.0, 0.302); // #FF004D

// orange -> pink
const vec3 src7 = vec3(1.0, 0.639, 0.0); // #FFA300
uniform vec3 pal7 : source_color = vec3(1.0, 0.467, 0.659); // #FF77A8
// green -> pink
const vec3 src8 = vec3(0.0, 0.894, 0.212); // #00E436
uniform vec3 pal8 : source_color = vec3(1.0, 0.467, 0.659); // #FF77A8
// blue -> pink
const vec3 src9 = vec3(0.161, 0.678, 1.0); // #29ADFF
uniform vec3 pal9 : source_color = vec3(1.0, 0.467, 0.659); // #FF77A8

// light grey -> white
const vec3 src10 = vec3(0.761, 0.765, 0.780); // #C2C3C7
uniform vec3 pal10 : source_color = vec3(1.0, 0.945, 0.910); // #FFF1E8
// yellow -> white
const vec3 src11 = vec3(1.0, 0.925, 0.153); // #FFEC27
uniform vec3 pal11 : source_color = vec3(1.0, 0.945, 0.910); // #FFF1E8
// peach -> white
const vec3 src12 = vec3(1.0, 0.800, 0.667); // #FFCCAA
uniform vec3 pal12 : source_color = vec3(1.0, 0.945, 0.910); // #FFF1E8

vec3 swap(vec3 c) {
	const float e = 0.01;
	if (distance(c, src0) < e) return pal0;
	if (distance(c, src1) < e) return pal1;
	if (distance(c, src2) < e) return pal2;
	if (distance(c, src3) < e) return pal3;
	if (distance(c, src4) < e) return pal4;
	if (distance(c, src5) < e) return pal5;
	if (distance(c, src6) < e) return pal6;
	if (distance(c, src7) < e) return pal7;
	if (distance(c, src8) < e) return pal8;
	if (distance(c, src9) < e) return pal9;
	if (distance(c, src10) < e) return pal10;
	if (distance(c, src11) < e) return pal11;
	if (distance(c, src12) < e) return pal12;
	return c;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (sin(15.0 * PI * TIME) > 0.0) {
		vec3 new_rgb = swap(c.rgb);
		COLOR = vec4(new_rgb.x, new_rgb.y, new_rgb.z, c.a);
	}
}