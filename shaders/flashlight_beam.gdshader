shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

uniform vec4 beam_color : source_color = vec4(0.58, 0.72, 0.95, 0.025);

void fragment() {
	float across_beam = abs(UV.x - 0.5) * 2.0;
	float edge_fade = 1.0 - smoothstep(0.18, 1.0, across_beam);
	float near_fade = smoothstep(0.0, 0.14, UV.y);
	float far_fade = 1.0 - smoothstep(0.68, 1.0, UV.y);
	float softness = pow(max(edge_fade, 0.0), 1.7) * near_fade * far_fade;

	ALBEDO = beam_color.rgb;
	ALPHA = beam_color.a * softness;
}
