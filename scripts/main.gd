extends Node3D

const Player = preload("res://scripts/player.gd")
const Joystick = preload("res://scripts/joystick.gd")
# Diunduh otomatis saat build (lihat .github/workflows/build.yml)
const SKY_PATH := "res://assets/sky.hdr"

func _ready() -> void:
	_add_sky()
	_add_sun()
	_add_ground()

	var ui := CanvasLayer.new()
	var joystick := Joystick.new()
	ui.add_child(joystick)
	add_child(ui)

	var player := Player.new()
	player.joystick = joystick
	add_child(player)

func _add_sky() -> void:
	var material := PanoramaSkyMaterial.new()
	material.panorama = load(SKY_PATH)
	var sky := Sky.new()
	sky.sky_material = material

	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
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
	# Disamakan dengan posisi matahari di HDRI
	sun.rotation_degrees = Vector3(-47.9, -34.2, 0)
	sun.light_color = Color(1.0, 0.95, 0.86)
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
