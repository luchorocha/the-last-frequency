@tool
extends Node3D
## Exterior of the same house as ChapterOne. Coordinates match the entry
## room so the porch, the doorway slab and the lawn meet at floor level.
##
## Marked @tool so the yard also exists while editing. The children it adds
## have no owner, so saving the scene never writes them into the file.
const Layout = preload("res://scripts/world/house_layout.gd")
const MAT_GROUND := preload("res://materials/ground.tres")
const MAT_STONE := preload("res://materials/stone.tres")
const MAT_TIMBER := preload("res://materials/outdoor_timber.tres")
const MAT_ROOF := preload("res://materials/roof_shingle.tres")
const MAT_METAL := preload("res://materials/painted_metal.tres")
const MAT_BARK := preload("res://materials/bark.tres")
const MAT_FOLIAGE := preload("res://materials/foliage.tres")

var wind_materials: Array[ShaderMaterial] = []
var _wet := true
var _wind_enabled := true
var _static: Array[MeshInstance3D] = []

func _ready() -> void:
	if Engine.is_editor_hint() and has_node("PineTrunks"):
		return  # A tool script can re-run _ready; the yard is already there.
	if not Engine.is_editor_hint():
		var profile: Dictionary = get_node("/root/Graphics").profile
		_wet = profile.wet_surfaces
		_wind_enabled = profile.wind
	_build_ground_and_path()
	_build_roof()
	_build_porch()
	_build_fences()
	StaticMeshBatcher.batch_meshes(self, _static, "BatchedYard")
	_static.clear()
	_build_forest()
	_build_understory()

func _box(pos: Vector3, size: Vector3, material: Material, angle := Vector3.ZERO,
		solid_name := "") -> void:
	var mesh := MeshInstance3D.new()
	mesh.mesh = UVMeshFactory.make_box(size)
	mesh.position = pos
	mesh.rotation = angle
	mesh.material_override = material
	add_child(mesh)
	_static.append(mesh)
	if not solid_name.is_empty():
		_solid(solid_name, pos, size)

func _solid(label: String, pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _build_ground_and_path() -> void:
	var yard := Layout.YARD
	var center := yard.get_center()
	_solid("Yard", Vector3(center.x,-.1,center.y), Vector3(yard.size.x,.2,yard.size.y))
	# The forest floor stops at the house, clear of the basement stairs.
	_box(Vector3(0,-.11,27.5), Vector3(100,.2,50), MAT_GROUND)
	_box(Vector3(-26.625,-.11,-22.5),Vector3(46.75,.2,50),MAT_GROUND)
	_box(Vector3(29,-.11,-22.5),Vector3(42,.2,50),MAT_GROUND)
	_box(Vector3(5.625,-.11,-1.25),Vector3(4.75,.2,7.5),MAT_GROUND)
	# Close the view north of the stair enclosure, between the two side strips.
	var rear_edge := Layout.SERVICE.position.y - .25
	_box(Vector3(2.375,-.11,(rear_edge-47.5)/2),Vector3(11.25,.2,rear_edge+47.5),MAT_GROUND)
	# Irregular stone pavers, starting flush with the porch.
	var wet_stone := MAT_STONE.duplicate() as StandardMaterial3D
	wet_stone.roughness = .32
	wet_stone.albedo_color = Color(.68,.72,.78)
	var path := Layout.PATH
	for i in 17:
		var seam := sin(i*3.71)*.23
		for side in [-1,1]:
			var edge: float = side*path.size.x/2
			_box(Vector3(Layout.DOOR+(edge+seam)/2,-.036,path.position.y+(i+.5)*.75),
					Vector3(absf(seam-edge)-.018,.078,.729),wet_stone if _wet else MAT_STONE)
	# Thin, irregular patches of standing water on the paving. No collision.
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(.11,.15,.19)
	water.roughness = .085
	water.metallic = .48
	water.roughness_texture = MAT_STONE.roughness_texture
	var puddles := SurfaceTool.new()
	puddles.begin(Mesh.PRIMITIVE_TRIANGLES)
	for spot: Vector3 in [Vector3(-.39,.35,5.95),Vector3(.23,.51,8.46),Vector3(-.28,.43,11.8),Vector3(.24,.24,14.7)]:
		var pool_center := Vector3(Layout.DOOR + spot.x,.005,spot.z)
		for i in 24:
			for j in [-1,i,i+1]:
				var a: float = j * TAU / 24
				var r := spot.y * (1 + .16*sin(5*a)+.09*cos(7*a))
				var pt: Vector3 = pool_center if j < 0 else pool_center + r * Vector3(cos(a),0,sin(a)*.58)
				puddles.set_normal(Vector3.UP)
				puddles.set_uv(Vector2(pt.x,pt.z))
				puddles.add_vertex(pt)
	var patch := MeshInstance3D.new()
	patch.name = "Puddles"
	patch.visible = _wet
	patch.mesh = puddles.commit()
	patch.material_override = water
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(patch)
	var wet_timber := MAT_TIMBER.duplicate() as StandardMaterial3D
	wet_timber.roughness = .39
	wet_timber.albedo_color = Color(.62,.67,.72)
	var porch := Layout.PORCH
	_box(Vector3(0,-.05,porch.get_center().y),Vector3(porch.size.x,.09,porch.size.y),MAT_TIMBER)
	for i in 13:
		_box(Vector3(0,-.018,porch.position.y+(i+.5)*porch.size.y/13),Vector3(porch.size.x,.04,.148),wet_timber if _wet else MAT_TIMBER)

func _build_roof() -> void:
	# Both pitches extend past the ridge and the eaves. Tapered siding
	# closes the gable behind the bargeboards.
	# A lean-to covers the workshop against the west wall.
	var center := Layout.WORKSHOP.get_center()
	var size := Layout.WORKSHOP.grow(Layout.WORKSHOP_OVERHANG).size
	_box(Vector3(center.x,3.3,center.y), Vector3(size.x/cos(.16), .14, size.y), MAT_ROOF, Vector3(0,0,.16))
	_box(Vector3(-6.28,2.98,center.y), Vector3(.14,.23,5.42), MAT_TIMBER)
	for z in [Layout.WORKSHOP.end.y + .18, Layout.WORKSHOP.position.y - .18]:
		_box(Vector3(center.x,2.96,z), Vector3(3.1,.61,.12), MAT_TIMBER, Vector3(0,0,.16))
	var slope := .5
	var pitch := atan(slope)
	for side in [-1,1]:
		var angle := Vector3(0,0,-side*pitch)
		_box(Vector3(side*1.8,4.1,-2.3),Vector3(3.65/cos(pitch),.17,10.6),MAT_ROOF,angle)
		_box(Vector3(side*1.8,4.08,3.04),Vector3(3.65/cos(pitch),.23,.12),MAT_TIMBER,angle)
		_box(Vector3(side*3.57,3.13,-2.3),Vector3(.14,.25,10.6),MAT_TIMBER)
		_box(Vector3(side*3.14,3.04,-2.5),Vector3(.24,.53,10.0),MAT_TIMBER)
	# Back wing and stairwell sit above the original ridge.
	_box(Vector3(.45,6.12,-13), Vector3(6.35,.22,11.8), MAT_ROOF, Vector3(.025,0,0))
	_box(Vector3(.45,4.38,-7.77), Vector3(5.48,3.22,.16), MAT_TIMBER)
	_box(Vector3(.45,1.45,-16.15),Vector3(5.45,2.9,4.45),MAT_STONE)
	for x in [-2.2,3.1]:
		_box(Vector3(x,2.97,-10.9),Vector3(.16,5.95,6.4),MAT_TIMBER)
	var landing := Layout.SERVICE_ROOF
	_box(Vector3(landing.get_center().x,3.02,landing.get_center().y),
			Vector3(landing.size.x,.2,landing.size.y),MAT_ROOF)
	_box(Vector3(0,5.06,-2.3),Vector3(.24,.14,10.6),MAT_METAL)
	for i in 16:
		var y := 3.06 + i*.125
		_box(Vector3(0,y,2.46),Vector3(minf(6.5,(5.07-y)*4),.13,.12),MAT_TIMBER)
	_box(Vector3(0,3.16,2.55),Vector3(6.55,.32,.22),MAT_TIMBER)
	_box(Vector3(0,4,2.54),Vector3(.85,.68,.09),MAT_METAL)
	for i in 6:
		_box(Vector3(0,3.73+i*.11,2.61),Vector3(.85,.05,.14),MAT_TIMBER,Vector3(.24,0,0))
	for x in [-.47,.47]:
		_box(Vector3(x,4,2.58),Vector3(.09,.8,.15),MAT_TIMBER)
	_box(Vector3(-2.17,4.58,-.8),Vector3(.68,1.75,.78),MAT_STONE)
	_box(Vector3(-2.17,5.43,-.8),Vector3(.84,.16,.94),MAT_STONE)
	_box(Vector3(-2.17,5.57,-.8),Vector3(.54,.15,.62),MAT_METAL)

func _build_porch() -> void:
	# Cover the exposed edge of the interior ceiling above the facade.
	_box(Vector3(0,Layout.HEIGHT+.1,2.55),Vector3(6.5,.21,.12),MAT_TIMBER)
	_box(Vector3(0,2.82,3.66),Vector3(6.96,.15,2.57),MAT_ROOF,Vector3(.18,0,0))
	_box(Vector3(0,2.56,4.37),Vector3(6.8,.23,.22),MAT_TIMBER)
	for x: float in [-3.08,.94,3.08]:
		_box(Vector3(x,1.25,4.37),Vector3(.18,2.5,.18),MAT_TIMBER,Vector3.ZERO,"Porch post")
		_box(Vector3(x,.18,4.37),Vector3(.27,.36,.27),MAT_STONE)
		_box(Vector3(x,2.37,4.37),Vector3(.31,.16,.31),MAT_TIMBER)
		_box(Vector3(x,2.71,3.5),Vector3(.16,.18,2.16),MAT_TIMBER,Vector3(.18,0,0))
		for side in [-1,1]:
			if absf(x+side*.48)<3.2:
				_box(Vector3(x+side*.32,2.23,4.37),Vector3(.86,.115,.13),MAT_TIMBER,Vector3(0,0,side*.72))
	for y in [.14,.88]:
		_box(Vector3(-1.07,y,4.37),Vector3(4.02,.09,.12),MAT_TIMBER)
	for i in 19:
		_box(Vector3(-2.87+i*.2,.51,4.37),Vector3(.055,.72,.055),MAT_TIMBER)
	_solid("Porch balustrade",Vector3(-1.07,.46,4.37),Vector3(4.02,.92,.12))
	# Bench and a pair of louvered shutters under the front window.
	for side in [-1,1]:
		_box(Vector3(-1+side*.81,.21,2.92),Vector3(.12,.42,.44),MAT_TIMBER)
		var x: float = -1+side*1.03
		_box(Vector3(x,1.6,2.54),Vector3(.56,1.46,.08),MAT_TIMBER)
		for i in 11:
			_box(Vector3(x,1+i*.12,2.6),Vector3(.47,.085,.06),MAT_TIMBER,Vector3(.28,0,0))
	_box(Vector3(-1,.45,2.92),Vector3(1.95,.1,.47),MAT_TIMBER,Vector3.ZERO,"Bench")
	_box(Vector3(-1,.69,2.71),Vector3(1.95,.4,.08),MAT_TIMBER,Vector3.ZERO,"Backrest")
	for x in [-1.64,-.36]:
		_box(Vector3(x,1.6,2.54),Vector3(.12,1.16,.1),MAT_TIMBER)
	for y in [.96,2.24]:
		_box(Vector3(-1,y,2.54),Vector3(1.4,.12,.1),MAT_TIMBER)
	_build_lantern_frame()

func _build_lantern_frame() -> void:
	# The switchable glass and light live in exterior.tscn, outside the batch.
	var start := _static.size()
	_box(Vector3(1.14,1.94,2.56),Vector3(.15,.42,.13),MAT_METAL)
	for y in [1.76,2.12]:
		_box(Vector3(1.14,y,2.72),Vector3(.29,.05,.29),MAT_METAL)
	for x in [1.04,1.24]:
		_box(Vector3(x,1.94,2.82),Vector3(.018,.32,.018),MAT_METAL)
	# The lantern emits light. Exclude its own housing from the shadow pass
	# so the offset point source doesn't project a giant box onto the plaster.
	for i in range(start,_static.size()):
		_static[i].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _build_fences() -> void:
	var yard := Layout.YARD
	for side in [-1,1]:
		var corner := Vector3(side*yard.size.x/2,0,yard.position.y)
		_fence(Vector3(side*3.25,0,yard.position.y),corner)
		_fence(corner,corner+Vector3.BACK*yard.size.y)
	_fence(Vector3(yard.position.x,0,yard.end.y),Vector3(yard.end.x,0,yard.end.y))

func _fence(start: Vector3, end: Vector3) -> void:
	var span := (end-start).abs()
	var center := (end+start)/2
	var count := ceili(span.length()/1.6)
	_solid("Fence",center+Vector3.UP*.69,span+Vector3(.15,1.38,.15))
	for i in count+1:
		var p := start.lerp(end,float(i)/count)
		if absf(p.x) == Layout.YARD.end.x and span.z == 0:
			continue
		_box(p+Vector3.UP*.71,Vector3(.14,1.42,.14),MAT_TIMBER)
		_box(p+Vector3.UP*1.43,Vector3(.19,.06,.19),MAT_TIMBER)
	for y in [.28,.79,1.28]:
		_box(center+Vector3.UP*y,span+Vector3(.08,.12,.08),MAT_TIMBER)

func _wind(bend: float) -> Material:
	if not _wind_enabled:
		return MAT_FOLIAGE
	var leaves := ShaderMaterial.new()
	leaves.shader = preload("res://shaders/foliage_wind.gdshader")
	leaves.set_shader_parameter("needles", MAT_FOLIAGE.albedo_texture)
	leaves.set_shader_parameter("normals", MAT_FOLIAGE.normal_texture)
	leaves.set_shader_parameter("bend", bend)
	wind_materials.append(leaves)
	return leaves

func _build_forest() -> void:
	# Keep the immediate yard open while surrounding the house and the approach
	# with uneven rows of low-poly pines.
	var rng := RandomNumberGenerator.new()
	rng.seed = 1987
	var trees: Array[Vector3] = []
	for i in 180:
		var x := rng.randf_range(-36,36)
		var z := rng.randf_range(-26,43)
		if absf(x) > 9.5 or z > 20 or z < -21:
			trees.append(Vector3(x,0,z))
	for side in [-1,1]:
		for i in 10:
			trees.append(Vector3(side*rng.randf_range(7.8,10.3),0,1.2+i*2.3+rng.randf_range(-.65,.65)))
	# Near silhouettes beyond the workshop, kitchen and study windows.
	trees.append_array([Vector3(-8.6, 0, -8.2), Vector3(-5.4, 0, -12.7),
			Vector3(-2.1, 0, -21.3), Vector3(4.9, 0, -20.9)])
	var workshop_clearance := Layout.WORKSHOP.grow(1.0)
	var trunk_transforms: Array = []
	var crown_transforms: Array = []
	for origin in trees:
		if workshop_clearance.has_point(Vector2(origin.x, origin.z)):
			continue
		var height := rng.randf_range(6.5,13)
		var trunk_height := height * .85
		var width := rng.randf_range(.72,1.08)
		trunk_transforms.append(Transform3D(Basis.from_scale(Vector3(width,trunk_height,width)),
				origin + Vector3.UP*trunk_height*.5))
		var scale := Vector3(height*width,height,height*width)
		crown_transforms.append(Transform3D(Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled(scale),origin))
	var trunk := CylinderMesh.new()
	trunk.top_radius = .04
	trunk.bottom_radius = .23
	trunk.height = 1
	trunk.radial_segments = 7
	trunk.rings = 1
	_add_chunked_multimesh("PineTrunks", trunk, MAT_BARK, trunk_transforms)
	_add_chunked_multimesh("PineCrowns",_pine_mesh(rng),_wind(.024),crown_transforms,
			GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)

# A shared crown of irregular, overlapping boughs. Model at unit height,
# then rotate and scale per tree to vary the silhouette for one draw call.
func _pine_mesh(rng: RandomNumberGenerator) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for tier in 8:
		var level := .18+tier*.096
		var radius := .235*(1.0-tier*.107)
		var peak := Vector3.UP*minf(1,level+.235)
		for branch in 9:
			var angle := (branch+tier*.37)*TAU/9
			var radial := Vector3(cos(angle),0,sin(angle))
			var tangent := radial.cross(Vector3.UP)
			var reach := radius*rng.randf_range(.76,1.14)
			var tip := radial*reach + Vector3.UP*(level+rng.randf_range(-.045,.045))
			var base := radial*radius*.45 + Vector3.UP*(level+.065)
			var half_width := tangent*radius*.38
			for point: Vector3 in [peak,base-half_width,tip, peak,tip,base+half_width]:
				surface.set_uv(Vector2(point.dot(tangent)*4,point.y*3))
				surface.add_vertex(point)
	surface.generate_normals()
	surface.generate_tangents()
	return surface.commit()

func _add_chunked_multimesh(mesh_name: String, mesh: Mesh, material: Material,
		transforms: Array, cast_shadow: GeometryInstance3D.ShadowCastingSetting = GeometryInstance3D.SHADOW_CASTING_SETTING_ON,
		visibility_end: float = 0.0) -> void:
	# Partition into four spatial quadrants around the house entrance so frustum
	# and occlusion culling can skip exterior geometry unseen from a room.
	var sectors: Array[Array] = [[], [], [], []]
	for item in transforms:
		var xform := item as Transform3D
		var index := (1 if xform.origin.x >= 0.0 else 0) + (2 if xform.origin.z < 2.5 else 0)
		sectors[index].append(xform)
	var emitted := 0
	for sector in sectors:
		if sector.is_empty():
			continue
		var centroid := Vector3.ZERO
		for item in sector:
			centroid += (item as Transform3D).origin
		centroid /= float(sector.size())
		var local_transforms: Array = []
		local_transforms.resize(sector.size())
		for i in sector.size():
			var xform := sector[i] as Transform3D
			xform.origin -= centroid
			local_transforms[i] = xform
		var label := mesh_name if emitted == 0 else "%s_%d" % [mesh_name, emitted]
		var instance := _add_multimesh(label, mesh, material, local_transforms, cast_shadow)
		instance.position = centroid
		if visibility_end > 0.0:
			instance.visibility_range_end = visibility_end
			instance.visibility_range_end_margin = 4.0
		emitted += 1

func _add_multimesh(mesh_name: String, mesh: Mesh, material: Material,
		transforms: Array, cast_shadow: GeometryInstance3D.ShadowCastingSetting = GeometryInstance3D.SHADOW_CASTING_SETTING_ON) -> MultiMeshInstance3D:
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mesh
	multimesh.instance_count = transforms.size()
	for index in transforms.size():
		multimesh.set_instance_transform(index, transforms[index] as Transform3D)
	var instance := MultiMeshInstance3D.new()
	instance.name = mesh_name
	instance.multimesh = multimesh
	if material is ShaderMaterial:
		instance.extra_cull_margin = .55
	instance.material_override = material
	instance.cast_shadow = cast_shadow
	add_child(instance)
	return instance

func _build_understory() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 331
	var leaves: Array = []
	var rocks: Array = []
	for i in 460:
		var p := Vector3(rng.randf_range(-10,10),0,rng.randf_range(3,20))
		if absf(p.x) < 6.45 and p.z < 17.45:
			continue
		var radius := rng.randf_range(.25,.94)
		var scale := Vector3(radius,radius*rng.randf_range(.55,1.3),radius*.85)
		leaves.append(Transform3D(Basis(Vector3.UP,i).scaled(scale),p))
	for i in 100:
		var p := Vector3(Layout.DOOR+(-1 if i%2 else 1)*rng.randf_range(.98,1.45),0,rng.randf_range(5,17))
		var radius := rng.randf_range(.04,.16)
		rocks.append(Transform3D(Basis(Vector3.UP,i).scaled(Vector3(radius,.045,radius*.8)),p))
	var grass: Array = []
	for i in 1000:
		var p := Vector3(rng.randf_range(-6.5,6.5),0,rng.randf_range(2.5,17.5))
		var path_distance := absf(p.x-Layout.DOOR)
		if (p.z < 4.58 and absf(p.x) < 3.29) or path_distance < .9:
			continue
		var size := rng.randf_range(.05,.22)
		if absf(p.x) > 5.4 or p.z > 16.5:
			size *= 1.85
		if path_distance > 1.5 and absf(p.x) < 5.4:
			size *= .55
		grass.append(Transform3D(Basis(Vector3.UP,i).scaled(Vector3.ONE*size),p))
	# Reuse the yard's ground cover outside the west and rear walls.
	for patch: Rect2 in [Rect2(-10,-6,2.6,6), Rect2(-10,-12.5,5.5,6), Rect2(-6,-19,12,6)]:
		for i in 70:
			var point := patch.position + patch.size * Vector2(rng.randf(), rng.randf())
			var p := Vector3(point.x, 0, point.y)
			var radius := rng.randf_range(.15, .55)
			grass.append(Transform3D(Basis(Vector3.UP,i).scaled(Vector3.ONE*radius), p))
			if i % 5 == 0:
				leaves.append(Transform3D(Basis(Vector3.UP,i).scaled(Vector3(radius*2,radius,radius*2)), p))
	_add_chunked_multimesh("Grass",_grass_mesh(),_wind(.23),grass,GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,28.0)
	var mesh := SphereMesh.new()
	mesh.radius = 1
	mesh.height = 2
	mesh.radial_segments = 6
	mesh.rings = 3
	_add_chunked_multimesh("Undergrowth",mesh,MAT_FOLIAGE,leaves,GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	_add_chunked_multimesh("Gravel",mesh,MAT_STONE,rocks,GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,22.0)

func _grass_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9:
		var axis := Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
		var base := axis*(i*.07)-Vector3.UP*.2
		var side := axis.cross(Vector3.UP)*.14
		var tip := base+Vector3.UP*(1.23-i*.06)+axis*(i*.12)
		for face in [-1,1]:
			surface.set_uv(Vector2.ZERO)
			surface.add_vertex(tip)
			surface.set_uv(Vector2.DOWN)
			surface.add_vertex(base+side*face)
			surface.set_uv(Vector2.ONE)
			surface.add_vertex(base-side*face)
	surface.generate_normals()
	surface.generate_tangents()
	return surface.commit()
