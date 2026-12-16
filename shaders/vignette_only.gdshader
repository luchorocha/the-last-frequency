shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform float vignette_strength : hint_range(0.0, 0.6) = 0.1;

void fragment() {
	vec2 centered = UV - 0.5;
	float vignette = smoothstep(0.34, 0.76, length(centered));
	float vignette_alpha = vignette * vignette * vignette_strength;
	COLOR = vec4(0.0, 0.0, 0.0, vignette_alpha);
}
