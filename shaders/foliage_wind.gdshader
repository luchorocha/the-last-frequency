shader_type spatial;

uniform sampler2D needles : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normals : hint_normal, filter_linear_mipmap_anisotropic;
uniform float elapsed;
uniform float bend;

void vertex() {
	vec2 root = MODEL_MATRIX[3].xz;
	float phase = dot(root, vec2(0.36, 0.14)) + elapsed * 1.65;
	float gust = 0.62 + 0.38 * sin(elapsed * 0.58);
	float tip = clamp(VERTEX.y, 0.0, 1.0);
	vec2 wind = vec2(sin(phase), 0.37 * sin(phase * 1.85)) * gust;
	VERTEX.xz += wind * bend * tip * tip;
}

void fragment() {
	ALBEDO = texture(needles, UV * 2.5).rgb;
	NORMAL_MAP = texture(normals, UV * 2.5).rgb;
	NORMAL_MAP_DEPTH = 0.28;
	ROUGHNESS = 0.96;
}
