extends Node3D

const Player = preload("res://scripts/player.gd")
const Hud = preload("res://scripts/hud.gd")
const Door = preload("res://scripts/door.gd")

var _mats := {}
var _tools := {}
var _zone := "luar"
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.seed = 5
	_environment()
	_outside()
	_building()
	_inside()
	for key in _tools:
		var mesh := MeshInstance3D.new()
		mesh.mesh = _tools[key].commit()
		mesh.material_override = key[1]
		add_child(mesh)
	var door := Door.new()
	add_child(door)

	var ui := CanvasLayer.new()
	var hud := Hud.new()
	ui.add_child(hud)
	add_child(ui)
	var player := Player.new()
	player.hud = hud
	player.position = Vector3(0.6, 0, 7)
	add_child(player)
	hud.action.connect(player.act)

# Tekstur kecil dan kasar ala PS1
func _mat(color: Color, pattern := "noise", glow := false) -> StandardMaterial3D:
	var id := "%s%s%s" % [color, pattern, glow]
	if _mats.has(id):
		return _mats[id]
	var image := Image.create(32, 32, false, Image.FORMAT_RGB8)
	for y in 32:
		for x in 32:
			var shade := _rng.randf_range(0.82, 1.1)
			if pattern == "brick" and (y % 8 == 0 or (x + (y / 8) * 7) % 14 == 0):
				shade *= 0.45
			if pattern == "plank" and x % 6 == 0:
				shade *= 0.6
			if pattern == "tile" and (x % 16 == 0 or y % 16 == 0):
				shade *= 0.65
			image.set_pixel(x, y, Color(color.r * shade, color.g * shade, color.b * shade))
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(image)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE * 0.5
	material.roughness = 1.0
	if glow:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mats[id] = material
	return material

func _add(mesh: Mesh, at: Transform3D, material: Material) -> void:
	var key := [_zone, material]
	if not _tools.has(key):
		_tools[key] = SurfaceTool.new()
	_tools[key].append_from(mesh, 0, at)

func _box(x: float, y: float, z: float, w: float, h: float, d: float, material: Material, solid := false) -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(w, h, d)
	var center := Vector3(x + w / 2, y + h / 2, z + d / 2)
	_add(mesh, Transform3D(Basis(), center), material)
	if solid:
		var shape := BoxShape3D.new()
		shape.size = mesh.size
		var collision := CollisionShape3D.new()
		collision.shape = shape
		var body := StaticBody3D.new()
		body.position = center
		body.add_child(collision)
		add_child(body)

func _cylinder(at: Vector3, bottom: float, top: float, height: float, material: Material, basis_ := Basis()) -> void:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.height = height
	mesh.radial_segments = 8
	mesh.rings = 1
	_add(mesh, Transform3D(basis_, at), material)

func _text(text: String, at: Vector3, size: int, color: Color) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = size
	label.pixel_size = 0.005
	label.modulate = color
	label.outline_size = 8
	label.position = at
	add_child(label)

func _lamp(at: Vector3, color: Color, energy: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	add_child(light)

func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.015, 0.02, 0.035)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.3, 0.38, 0.55)
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_light_color = Color(0.07, 0.09, 0.11)
	env.fog_density = 0.03
	env.fog_sky_affect = 0.0
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-50, 30, 0)
	moon.light_color = Color(0.6, 0.7, 1.0)
	moon.light_energy = 0.2
	add_child(moon)

func _outside() -> void:
	var asphalt := _mat(Color(0.25, 0.23, 0.21))
	for x in range(-18, 18, 6):
		for z in range(-18, 18, 6):
			_zone = "tanah%d_%d" % [x, z]
			_box(x, -0.2, z, 6, 0.2, 6, asphalt)
	_zone = "luar"
	_box(-6, 0, 0, 12, 0.02, 1.4, _mat(Color(0.5, 0.48, 0.42), "tile"))
	for x in [-5.5, -2.7, 2.6, 5.4]:
		_box(x, 0, 1.9, 0.09, 0.01, 3.4, _mat(Color(0.65, 0.52, 0.15)))
	for i in 70:
		var x := _rng.randf_range(-17, 17)
		var z := _rng.randf_range(-17, -12.5)
		if i < 24:
			x = _rng.randf_range(8, 16) * (1 if i % 2 == 0 else -1)
			z = _rng.randf_range(-12, 14)
		var s := _rng.randf_range(0.8, 1.4)
		_cylinder(Vector3(x, s, z), 0.2, 0.14, 2 * s, _mat(Color(0.24, 0.17, 0.11), "plank"))
		for k in 3:
			_cylinder(Vector3(x, (2.0 + k) * s, z), (1.5 - k * 0.35) * s, 0.0, 1.8 * s, _mat(Color(0.13, 0.23, 0.11)))
	# Mobil
	_zone = "mobil"
	var paint := _mat(Color(0.45, 0.47, 0.5))
	var glass := _mat(Color(0.07, 0.1, 0.14))
	_box(-5.0, 0.35, 2.4, 1.7, 0.55, 3.8, paint, true)
	_box(-4.9, 0.9, 3.2, 1.5, 0.48, 1.9, glass)
	_box(-4.92, 1.38, 3.45, 1.54, 0.08, 1.4, paint)
	for wx in [-5.02, -3.28]:
		for wz in [3.2, 5.4]:
			_cylinder(Vector3(wx, 0.36, wz), 0.36, 0.36, 0.25, _mat(Color(0.05, 0.05, 0.05)), Basis(Vector3.BACK, PI / 2))
	for wx in [-4.85, -3.85]:
		_box(wx, 0.6, 2.37, 0.4, 0.16, 0.04, _mat(Color(1, 0.9, 0.6), "noise", true))
	_lamp(Vector3(-4.1, 0.7, 1.7), Color(1, 0.88, 0.55), 1.5, 4.0)

func _building() -> void:
	_zone = "gedung"
	var stone := _mat(Color(0.45, 0.38, 0.3), "brick")
	var siding := _mat(Color(0.4, 0.42, 0.38), "plank")
	var roof := _mat(Color(0.22, 0.14, 0.11), "plank")
	# Dinding depan dengan lubang pintu dan jendela
	_box(-6, 0, -0.2, 2.1, 2.7, 0.2, stone, true)
	_box(-3.9, 0, -0.2, 1.3, 1.0, 0.2, stone, true)
	_box(-3.9, 2.0, -0.2, 1.3, 0.7, 0.2, stone)
	_box(-2.6, 0, -0.2, 1.65, 2.7, 0.2, stone, true)
	_box(-0.95, 2.3, -0.2, 1.9, 0.4, 0.2, stone)
	_box(0.95, 0, -0.2, 1.05, 2.7, 0.2, stone, true)
	_box(2.0, 0, -0.2, 3.2, 0.7, 0.2, stone, true)
	_box(2.0, 2.35, -0.2, 3.2, 0.35, 0.2, stone)
	_box(5.2, 0, -0.2, 0.8, 2.7, 0.2, stone, true)
	_box(-6, 2.7, -0.2, 12, 1.0, 0.25, siding)
	for k in 7:
		_box(-2.45 + k * 0.35, 3.7 + k * 0.2, -0.2, 4.9 - k * 0.7, 0.2, 0.25, siding)
	_box(-6.2, 3.65, -11.4, 12.4, 0.15, 11.7, roof)
	for x in [-6.0, 5.8]:
		_box(x, 0, -11.2, 0.2, 3.7, 11.0, siding, true)
	_box(-6, 0, -11.4, 12, 3.7, 0.2, siding, true)
	# Kaca dan kusen
	var dark := _mat(Color(0.08, 0.09, 0.09))
	for k in 5:
		_box(2.0 + k * 0.78, 0.7, -0.08, 0.07, 1.65, 0.06, dark)
	for y in [0.7, 1.5, 2.3]:
		_box(2.0, y, -0.08, 3.2, 0.06, 0.06, dark)
	for p in [[2.0, 0.7, 3.2, 1.65], [-3.9, 1.0, 1.3, 1.0]]:
		var body := StaticBody3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(p[2], p[3], 0.05)
		var collision := CollisionShape3D.new()
		collision.shape = shape
		body.position = Vector3(p[0] + p[2] / 2, p[1] + p[3] / 2, -0.1)
		body.add_child(collision)
		add_child(body)
	_text("TOKO BERKAH", Vector3(-0.5, 3.15, 0.08), 110, Color(0.85, 0.15, 0.1))
	_text("MINIMARKET", Vector3(2.7, 3.15, 0.08), 56, Color(0.9, 0.82, 0.6))
	_text("PROMO 5RB", Vector3(0, 2.52, 0.02), 44, Color(1, 0.9, 0.8))
	_text("BUKA 24 JAM", Vector3(-1.75, 1.8, 0.02), 36, Color(0.5, 1, 0.6))
	_lamp(Vector3(0, 2.6, 0.8), Color(1, 0.75, 0.45), 1.6, 5.0)
	for x in [-4.5, 4.0]:
		_lamp(Vector3(x, 3.0, 1.2), Color(1, 0.75, 0.45), 1.2, 5.5)

func _inside() -> void:
	_zone = "dalam"
	var metal := _mat(Color(0.45, 0.46, 0.44))
	var red := _mat(Color(0.5, 0.16, 0.12))
	var goods := [
		_mat(Color(0.55, 0.2, 0.16)), _mat(Color(0.2, 0.32, 0.48)), _mat(Color(0.62, 0.5, 0.18)),
		_mat(Color(0.24, 0.42, 0.26)), _mat(Color(0.62, 0.6, 0.52)), _mat(Color(0.42, 0.24, 0.42))]
	_box(-5.8, 0.0, -11.2, 11.6, 0.015, 11.0, _mat(Color(0.5, 0.49, 0.44), "tile"))
	_box(-5.8, 3.1, -11.2, 11.6, 0.1, 11.0, _mat(Color(0.35, 0.35, 0.32), "tile"))
	# Rak: posisi x dan arah barang
	for rack in [[-5.75, 1.0], [-2.3, -1.0], [-2.2, 1.0], [1.5, -1.0], [1.6, 1.0]]:
		var x: float = rack[0]
		var face: float = rack[1]
		var left := x if face > 0 else x - 0.45
		_box(x - 0.03, 0, -8.0, 0.06, 1.85, 5.0, metal, true)
		for level in 4:
			var y := 0.12 + level * 0.5
			_box(left, y, -8.0, 0.45, 0.04, 5.0, metal)
			_box(x + face * 0.44, y - 0.03, -8.0, 0.02, 0.07, 5.0, red)
			var z := -7.9
			while z < -3.3:
				var material: Material = goods[_rng.randi() % goods.size()]
				var h := _rng.randf_range(0.2, 0.38)
				if _rng.randf() < 0.85:
					_box(x + face * 0.3 - 0.08, y + 0.04, z, 0.16, h, 0.18, material)
				z += 0.22
	# Kulkas minuman
	for k in 6:
		var x := -4.2 + k * 1.4
		_box(x, 0, -11.2, 1.3, 2.4, 0.1, _mat(Color(0.6, 0.75, 0.8), "noise", true))
		_box(x - 0.05, 0, -10.75, 0.07, 2.45, 0.07, _mat(Color(0.08, 0.09, 0.09)))
		for level in 4:
			_box(x, 0.3 + level * 0.5, -11.1, 1.3, 0.03, 0.35, metal)
			for i in 7:
				_cylinder(Vector3(x + 0.12 + i * 0.17, 0.48 + level * 0.5, -10.9), 0.065, 0.065, 0.32, goods[(k + level + i / 3) % 6])
	_text("MINUMAN DINGIN", Vector3(0, 2.75, -10.9), 56, Color(0.7, 0.9, 1))
	# Meja kasir
	_box(3.3, 0, -3.8, 0.9, 1.0, 2.6, _mat(Color(0.35, 0.22, 0.13), "plank"), true)
	_box(3.22, 1.0, -3.88, 1.06, 0.07, 2.76, _mat(Color(0.55, 0.52, 0.44)))
	_box(3.6, 1.07, -2.3, 0.45, 0.14, 0.45, _mat(Color(0.08, 0.09, 0.09)))
	_box(3.75, 1.21, -2.3, 0.07, 0.3, 0.45, _mat(Color(0.1, 0.1, 0.12)))
	_box(3.74, 1.24, -2.27, 0.01, 0.24, 0.39, _mat(Color(0.35, 0.8, 0.7), "noise", true))
	_text("KASIR", Vector3(4.2, 2.6, -10.9), 56, Color(0.5, 1, 0.8))
	for x in [-3.6, 0.0, 3.6]:
		for z in [-8.0, -3.0]:
			_box(x - 0.1, 3.05, z - 0.65, 0.2, 0.05, 1.3, _mat(Color(0.9, 0.96, 0.86), "noise", true))
			_lamp(Vector3(x, 2.75, z), Color(0.88, 0.96, 0.84), 0.75, 5.0)
