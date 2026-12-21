vec3 random_cell(vec2 cell) {
	vec3 p = fract(cell.xyx * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.xxy + p.yzz) * p.zyx);
}

// Static beads collect and fade. Larger drops slip down in separate
// columns at different rates, stretching into a narrow trail.
vec2 beads(vec2 uv, float size, bool sliding, float seconds) {
	vec2 p = uv * size;
	if (sliding) {
		vec3 column = random_cell(vec2(floor(p.x), 5.0));
		float t = seconds * mix(0.42, 1.75, column.x) + 6.28 * column.y;
		p.y -= t + 0.27 * sin(t * 3.4);
	}
	vec3 seed = random_cell(floor(p));
	vec2 q = fract(p) - 0.5 - (seed.xy - 0.5) * 0.60;
	q /= 0.039 + 0.061 * seed.z;
	float wet = smoothstep(0.0, 0.5, sin(6.28 * seed.x + seconds * 1.25));
	float trail = 0.0;
	if (sliding) {
		q.y *= mix(0.56, 0.84, seed.x);
		wet = smoothstep(0.54, 0.78, seed.y);
		trail = (1.0 - smoothstep(0.0, 0.32, abs(q.x))) * smoothstep(-2.0, -0.6, q.y)
				* (1.0 - smoothstep(0.0, 0.8, q.y));
	}
	float r = length(q);
	float body = 1.0 - smoothstep(0.75, 1.05, r);
	float glint = 1.0 - smoothstep(0.02, 0.51, length(q - vec2(-0.25, 0.44)));
	glint += 0.23 * smoothstep(0.56, 0.86, r) * body;
	return wet * vec2(max(body, trail * 0.32), glint);
}
