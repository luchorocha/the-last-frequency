shader_type canvas_item;
render_mode unshaded;

#include "res://shaders/rain_beads.gdshaderinc"

void fragment() {
	// Coordinates on the original illustration stay aligned when the TextureRect crops.
	vec2 p = UV * vec2(960.0, 540.0);
	bool rear = p.x > 544.0 && p.x < 570.0 && p.y > 116.0 && p.y < 288.0
			&& abs(p.y - 159.0) > 4.0 && abs(p.y - 208.0) > 4.0 && abs(p.y - 260.0) > 5.0;
	bool right = p.x > 929.0 && p.y > 84.0 && p.y < 312.0
			&& abs(p.y - 200.0) > 9.0 && abs(p.y - 260.0) > 6.0;
	if (rear || right) {
		vec2 glass = p / (rear ? 180.0 : 250.0);
		vec2 drops = beads(glass, 21.0, false, TIME) + beads(glass, 12.0, true, TIME);
		COLOR.rgb = mix(COLOR.rgb, vec3(0.12, 0.21, 0.27), drops.x * 0.56);
		COLOR.rgb += drops.y * vec3(0.50, 0.60, 0.72);
	}
}
