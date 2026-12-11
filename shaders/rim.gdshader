shader_type canvas_item;
// A one-pixel rim of light on the side of a sprite that faces the scene's
// main light (a hearth, a window, the white of the throne), plus a fainter
// top edge. Works on the pixel grid, so it stays crisp.
uniform vec4 rim_color : source_color = vec4(1.0, 0.6, 0.3, 1.0);
uniform float rim_dir = -1.0;   // light from the left (-1) or right (1), on screen
uniform float rim_amount = 0.0;
uniform float flip = 1.0;       // -1 when the sprite is drawn mirrored

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a > 0.5 && rim_amount > 0.0) {
		vec2 px = TEXTURE_PIXEL_SIZE;
		float d = rim_dir * flip;
		float side = texture(TEXTURE, UV + vec2(px.x * d, 0.0)).a;
		float up = texture(TEXTURE, UV + vec2(0.0, -px.y)).a;
		float r = side < 0.5 ? 1.0 : (up < 0.5 ? 0.45 : 0.0);
		COLOR.rgb = mix(COLOR.rgb, rim_color.rgb, r * rim_amount);
	}
}
