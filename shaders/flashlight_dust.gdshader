shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;

// Recycle a small volume of world-space motes around the lens. Turning the
// light sweeps across the dust, without dragging particles along with it.
uniform vec3 origin;
uniform vec3 direction;
uniform float elapsed;
uniform float reach;
uniform float brightness;
varying float intensity;

void vertex() {
	float n = float(INSTANCE_ID) + 0.5;
	vec3 seed = fract(n * vec3(0.75487767, 0.56984029, 0.438731));
	vec3 drift = vec3(sin(elapsed * 0.45 + n) * 0.15, -elapsed * 0.045, sin(n + elapsed * 0.32) * 0.13);
	vec3 offset = mod(seed * 5.0 + drift - origin + 2.5, 5.0) - 2.5;
	float distance = length(offset);
	float cone = dot(offset, direction) / max(distance, 0.001);
	intensity = brightness * smoothstep(0.90, 0.99, cone) * smoothstep(0.24, 0.68, distance)
			* (1.0 - smoothstep(reach - 0.45, reach, distance));
	vec3 center = (VIEW_MATRIX * vec4(origin + offset, 1.0)).xyz;
	POSITION = PROJECTION_MATRIX * vec4(center + VERTEX, 1.0);
}

void fragment() {
	ALBEDO = vec3(0.85, 0.89, 1.0);
	ALPHA = intensity * (1.0 - smoothstep(0.0, 0.5, length(UV - 0.5)));
}
