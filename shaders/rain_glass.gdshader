shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform float elapsed;
uniform float flash;
uniform float pane_aspect = 1.0;

#include "res://shaders/rain_beads.gdshaderinc"

void fragment() {
	vec2 pane_uv = UV * vec2(1.0, pane_aspect);
	vec2 drops = beads(pane_uv, 29.0, false, elapsed) + beads(pane_uv, 13.0, true, elapsed);
	ALBEDO = (vec3(0.035, 0.055, 0.08) + drops.y * vec3(0.48, 0.62, 0.79)) * (1.0 + flash);
	ALPHA = min(0.68, drops.x * 0.5);
}
