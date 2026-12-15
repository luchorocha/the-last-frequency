shader_type canvas_item;
render_mode unshaded;

// Fullscreen finishing layer drawn after the 3D world and before the HUD.
// Vignette is an ellipse fitted to the frame; grain is stable screen-space
// noise (no animated input) at an intensity independent of output resolution.
uniform sampler2D screen_texture : hint_screen_texture, filter_linear, repeat_disable;
uniform float grain_strength : hint_range(0.0, 0.1) = 0.012;
uniform float vignette_strength : hint_range(0.0, 0.6) = 0.16;
uniform float grain_seed = 0.0;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 color = texture(screen_texture, uv).rgb;

	vec2 centered = uv - 0.5;
	float vignette = smoothstep(0.34, 0.76, length(centered));
	color *= 1.0 - vignette * vignette * vignette_strength;

	if (grain_strength > 0.0001) {
		vec2 cell = floor(FRAGCOORD.xy);
		float a = hash12(cell + vec2(grain_seed, grain_seed * 1.7));
		float b = hash12(cell.yx + vec2(17.0 + grain_seed, 5.0));
		float grain = a + b - 1.0;
		float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
		// Keep grain out of pure black and reduce it in bright highlights.
		float mask = smoothstep(0.015, 0.12, luma) * (1.0 - smoothstep(0.75, 1.0, luma) * 0.6);
		color += grain * grain_strength * mask;
	}

	COLOR = vec4(max(color, vec3(0.0)), 1.0);
}
