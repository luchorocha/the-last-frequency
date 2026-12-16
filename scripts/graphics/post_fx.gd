extends CanvasLayer
## World-only finishing overlay (vignette + stable film grain). It sits on a
## CanvasLayer between the 3D world and the HUD/pause UI and receives its
## quality parameters from the Graphics controller.

const POST_FX_GROUP := &"graphics_post_fx"
const GRAIN_VIGNETTE_SHADER := preload("res://shaders/post_process.gdshader")
const VIGNETTE_SHADER := preload("res://shaders/vignette_only.gdshader")

@onready var overlay: ColorRect = $Overlay
var _grain_material: ShaderMaterial
var _vignette_material: ShaderMaterial

func _ready() -> void:
	add_to_group(POST_FX_GROUP)
	_grain_material = ShaderMaterial.new()
	_grain_material.shader = GRAIN_VIGNETTE_SHADER
	_vignette_material = ShaderMaterial.new()
	_vignette_material.shader = VIGNETTE_SHADER
	overlay.material = _grain_material
	var graphics := get_node_or_null("/root/Graphics")
	if graphics != null:
		graphics.call("apply_to_node", self)

func apply_quality_profile(profile: Dictionary) -> void:
	if overlay == null:
		return
	var grain_strength := float(profile.get("grain_strength", 0.0))
	var vignette_strength := float(profile.get("vignette_strength", 0.0))
	overlay.visible = grain_strength > 0.0001 or vignette_strength > 0.0001
	if not overlay.visible:
		return
	if grain_strength > 0.0001:
		_grain_material.set_shader_parameter("grain_strength", grain_strength)
		_grain_material.set_shader_parameter("vignette_strength", vignette_strength)
		overlay.material = _grain_material
	else:
		_vignette_material.set_shader_parameter("vignette_strength", vignette_strength)
		overlay.material = _vignette_material
