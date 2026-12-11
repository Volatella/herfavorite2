shader_type canvas_item;
// Fades in 16 ordered-dither steps instead of smooth alpha, so fades to
// black (or red, or white) dissolve like old pixel art rather than blur.
uniform vec2 res = vec2(320.0, 180.0);

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

void fragment() {
	vec2 p = floor(UV * res);
	int i = int(mod(p.y, 4.0)) * 4 + int(mod(p.x, 4.0));
	float th = (BAYER[i] + 0.5) / 16.0;
	COLOR = vec4(COLOR.rgb, COLOR.a > th ? 1.0 : 0.0);
}
