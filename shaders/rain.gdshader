shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, world_vertex_coords;

uniform float elapsed;
uniform vec2 rain_span;
uniform vec4 workshop_bounds;
uniform vec4 service_bounds;
uniform float flash;
varying float strength;
varying float impact;

bool under_cover(vec2 point, vec4 bounds) {
	return all(greaterThanEqual(point, bounds.xy)) && all(lessThanEqual(point, bounds.zw));
}

void vertex() {
	// Each instance describes a whole fall, from the cloud layer to a
	// small expanding ring on the ground. The clock stops with the game.
	vec3 seed = MODEL_MATRIX[3].xyz;
	// Keep each fall fixed in world space. Recycle distant drops beyond the
	// opposite edge as the camera crosses the house, fading both edges.
	vec2 offset = seed.xz - CAMERA_POSITION_WORLD.xz;
	seed.xz -= floor(offset / rain_span + 0.5) * rain_span;
	vec2 edge = rain_span * 0.5 - abs(seed.xz - CAMERA_POSITION_WORLD.xz);
	float variation = fract(seed.x * 3.71 + seed.z * 1.63);
	float t = fract(seed.y + elapsed * mix(0.74, 1.03, variation));
	float height = max(0.0, 1.0 - t / 0.90) * 10.0;
	float gust = 0.62 + 0.38 * sin(elapsed * 0.58);
	vec3 center = vec3(seed.x + height * (0.07 + 0.07 * gust), height + 0.012, seed.z + height * 0.08);
	vec3 eye = CAMERA_POSITION_WORLD - center;
	float dist = length(eye);
	strength = smoothstep(0.6, 2.3, dist) * (1.0 - smoothstep(8.0, 19.0, dist));
	strength *= smoothstep(0.0, 1.5, min(edge.x, edge.y));
	strength *= mix(0.48, 1.0, variation);
	// Keep the rain outside the main roof and porch overhang.
	float roof = center.z < 3.1 ? 5.2 - 0.5 * abs(center.x) : 3.1 - 0.18 * (center.z - 2.5);
	bool main_roof = abs(center.x) < 3.67 && center.z > -12.5 && center.z < 4.98;
	if ((main_roof && height < roof)
			|| (under_cover(center.xz, vec4(-2.75, -19.0, 3.65, -7.1)) && height < 6.4)
			|| (under_cover(center.xz, workshop_bounds) && height < 3.65)
			|| (under_cover(center.xz, service_bounds) && height < 3.3)) {
		strength = 0.0;
	}
	impact = step(0.90, t);
	if (strength <= 0.0) {
		// Collapse sheltered and distant quads before rasterization.
		VERTEX = center;
	} else if (impact > 0.5) {
		float age = (t - 0.9) * 10.0;
		VERTEX = center + vec3(UV.x - 0.5, 0.0, UV.y - 0.5) * (0.03 + 0.13 * age);
		strength *= (1.0 - age) * 0.45;
	} else {
		vec3 axis = vec3(0.14, 1.0, 0.08);
		vec3 side = normalize(cross(axis, eye));
		VERTEX = center + axis * (0.5 - UV.y) * mix(0.14, 0.30, variation)
				+ side * (UV.x - 0.5) * 0.013;
	}
}

void fragment() {
	float edge = abs(UV.x - 0.5) * 2.0;
	float mask = (1.0 - smoothstep(0.0, 1.0, edge)) * UV.y * (1.0 - smoothstep(0.84, 1.0, UV.y));
	if (impact > 0.5) {
		mask = 0.7 * (1.0 - smoothstep(0.0, 0.13, abs(length(UV - 0.5) - 0.36)));
	}
	ALBEDO = vec3(0.34, 0.46, 0.62) * (1.0 + flash);
	ALPHA = mask * strength * 0.29;
}
