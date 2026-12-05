// Home Studio highlight: drawn over an object's own materials (material_overlay).
// A soft tint, a bright rim and a slow pulse, so the shape stays readable.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;

uniform vec4 tint : source_color = vec4(1.0, 0.86, 0.55, 1.0);
uniform float strength = 1.0;

void fragment() {
	float rim = 1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float pulse = 0.85 + 0.15 * sin(TIME * 4.0);
	float glow = (0.22 + pow(rim, 1.6) * 1.1) * pulse;
	ALBEDO = tint.rgb * glow * strength;
}
