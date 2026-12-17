shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

uniform vec4 beam_color : source_color = vec4(0.58, 0.72, 0.95, 0.025);

void fragment() {
	// A depth-tested slice of haze follows the beam without a visible cone rim.
	float radius = length(UV - vec2(0.5)) * 2.0;
	ALBEDO = beam_color.rgb;
	ALPHA = beam_color.a * (1.0 - smoothstep(0.0, 1.0, radius));
}
