extends Node3D

const Player = preload("res://scripts/player.gd")
const Joystick = preload("res://scripts/joystick.gd")
const SkyShader = preload("res://shaders/sky.gdshader")

func _ready() -> void:
	_add_sky()
	_add_sun()
	_add_ground()
	_add_trees()

	var ui := CanvasLayer.new()
	var joystick := Joystick.new()
	ui.add_child(joystick)
	add_child(ui)

	var player := Player.new()
	player.joystick = joystick
	add_child(player)

func _add_sky() -> void:
	var material := ShaderMaterial.new()
	material.shader = SkyShader
	var sky := Sky.new()
	sky.sky_material = material

	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.65, 0.8)
	environment.ambient_light_energy = 0.7
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.72, 0.84, 0.95)
	environment.fog_density = 0.007
	environment.fog_sky_affect = 0.0

	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)

func _add_sun() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, -30, 0)
	sun.light_color = Color(1.0, 0.93, 0.8)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)

func _add_ground() -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.03
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([Color(0.2, 0.42, 0.14), Color(0.45, 0.68, 0.25)])
	var texture := NoiseTexture2D.new()
	texture.seamless = true
	texture.noise = noise
	texture.color_ramp = ramp

	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.uv1_scale = Vector3(20, 20, 1)
	material.roughness = 1.0

	var plane := PlaneMesh.new()
	plane.size = Vector2(300, 300)
	plane.material = material
	var ground := MeshInstance3D.new()
	ground.mesh = plane
	add_child(ground)

func _add_trees() -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.2
	trunk.bottom_radius = 0.3
	trunk.height = 2.0
	trunk.material = _color(Color(0.4, 0.26, 0.15))

	var leaves := CylinderMesh.new()
	leaves.top_radius = 0.0
	leaves.bottom_radius = 1.6
	leaves.height = 3.5
	leaves.material = _color(Color(0.13, 0.36, 0.17))

	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var spots: Array[Transform3D] = []
	while spots.size() < 150:
		var spot := Vector3(rng.randf_range(-95, 95), 0, rng.randf_range(-95, 95))
		if spot.length() < 8.0:
			continue
		var size := rng.randf_range(0.8, 1.6)
		spots.append(Transform3D(Basis.from_scale(Vector3.ONE * size), spot))

	_add_many(trunk, spots, 1.0)
	_add_many(leaves, spots, 3.5)

func _add_many(mesh: Mesh, spots: Array[Transform3D], height: float) -> void:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = spots.size()
	for i in spots.size():
		multi.set_instance_transform(i, spots[i].translated_local(Vector3(0, height, 0)))
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	add_child(node)

func _color(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	return material
