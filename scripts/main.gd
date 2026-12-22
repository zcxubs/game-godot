extends Node3D

const Player = preload("res://scripts/player.gd")
const Joystick = preload("res://scripts/joystick.gd")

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
	var noise := FastNoiseLite.new()
	noise.frequency = 0.008

	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.5, 0.75])
	ramp.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1)])

	var clouds := NoiseTexture2D.new()
	clouds.width = 1024
	clouds.height = 512
	clouds.seamless = true
	clouds.noise = noise
	clouds.color_ramp = ramp

	var material := ProceduralSkyMaterial.new()
	material.sky_top_color = Color(0.25, 0.5, 0.9)
	material.sky_horizon_color = Color(0.7, 0.82, 0.95)
	material.sky_cover = clouds

	var sky := Sky.new()
	sky.sky_material = material

	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky

	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)

func _add_sun() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	add_child(sun)

func _add_ground() -> void:
	# Kotak-kotak supaya gerakannya kelihatan
	var image := Image.create(2, 2, false, Image.FORMAT_RGB8)
	image.fill(Color(0.3, 0.6, 0.25))
	image.set_pixel(0, 0, Color(0.36, 0.68, 0.3))
	image.set_pixel(1, 1, Color(0.36, 0.68, 0.3))

	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(image)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.uv1_scale = Vector3(50, 50, 1)

	var plane := PlaneMesh.new()
	plane.size = Vector2(200, 200)
	plane.material = material

	var ground := MeshInstance3D.new()
	ground.mesh = plane
	add_child(ground)
