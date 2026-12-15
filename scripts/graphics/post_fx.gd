extends CanvasLayer
## World-only finishing overlay (vignette + stable film grain). It sits on a
## CanvasLayer between the 3D world and the HUD/pause UI and receives its
## quality parameters from the Graphics controller.

const POST_FX_GROUP := &"graphics_post_fx"

@onready var overlay: ColorRect = $Overlay

func _ready() -> void:
	add_to_group(POST_FX_GROUP)
	var graphics := get_node_or_null("/root/Graphics")
	if graphics != null:
		graphics.call("apply_to_node", self)

func apply_quality_profile(profile: Dictionary) -> void:
	if overlay == null:
		return
	var material := overlay.material as ShaderMaterial
	if material == null:
		return
	material.set_shader_parameter("grain_strength", float(profile.get("grain_strength", 0.0)))
	material.set_shader_parameter("vignette_strength", float(profile.get("vignette_strength", 0.0)))
