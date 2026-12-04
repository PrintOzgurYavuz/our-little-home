shader_type canvas_item;

// Folds a letter in half along its horizontal centre line.
// fold = 1.0: the top half lies folded over the bottom half (back side visible).
// fold = 0.0: the letter is flat and fully readable.
uniform float fold : hint_range(0.0, 1.0) = 0.0;
uniform vec4 back_color : source_color = vec4(0.88, 0.82, 0.70, 1.0);
uniform float crease_strength : hint_range(0.0, 1.0) = 0.10;

void fragment() {
	float c = cos(fold * PI);
	float y = UV.y;
	vec4 col = vec4(0.0);
	if (y >= 0.5) {
		col = texture(TEXTURE, UV);
		float flap_height = -0.5 * c;
		if (c < 0.0 && y <= 0.5 + flap_height) {
			// Back of the folded-over top half; mirror the page outline for its alpha.
			float t = (y - 0.5) / max(flap_height, 0.0001);
			float source_y = 0.5 - t * 0.5;
			float alpha = texture(TEXTURE, vec2(UV.x, source_y)).a;
			vec3 shade = back_color.rgb * (0.80 + 0.20 * -c) * (0.94 + 0.06 * t);
			col = vec4(shade, alpha);
		}
	} else if (c > 0.0) {
		float flap_height = 0.5 * c;
		if (y >= 0.5 - flap_height) {
			float source_y = 0.5 - (0.5 - y) / c;
			col = texture(TEXTURE, vec2(UV.x, source_y));
			col.rgb *= 0.72 + 0.28 * c;
		}
	}
	// A faint crease stays visible once the letter is open.
	col.rgb *= 1.0 - crease_strength * smoothstep(0.004, 0.0, abs(y - 0.5));
	COLOR = col;
}
