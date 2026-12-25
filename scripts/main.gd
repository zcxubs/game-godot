extends Node3D

const Player = preload("res://scripts/player.gd")
const Hud = preload("res://scripts/hud.gd")
const Door = preload("res://scripts/door.gd")

const CODE := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D tex : repeat_enable, filter_linear_mipmap;
varying float dist;
void vertex() { dist = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz); }
void fragment() {
	vec4 t = texture(tex, UV);
	if (t.a < 0.5) discard;
	vec3 c = t.rgb * COLOR.rgb * 2.0;
	float fog = clamp((dist - 12.0) / 40.0, 0.0, 0.3) * COLOR.a;
	c = mix(c, vec3(0.115, 0.13, 0.135), fog);
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2));
}
"""

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.02, 0.022, 0.028))
	_load_scene()
	_colliders()
	add_child(Door.new())

	var ui := CanvasLayer.new()
	var hud := Hud.new()
	ui.add_child(hud)
	add_child(ui)
	var player := Player.new()
	player.name = "Player"
	player.hud = hud
	player.position = Vector3(0.6, 0, 7)
	add_child(player)
	hud.action.connect(player.act)

func _load_scene() -> void:
	var shader := Shader.new()
	shader.code = CODE
	var file := FileAccess.open("res://data/scene.dat", FileAccess.READ)
	while file.get_position() < file.get_length():
		var width := file.get_32()
		var height := file.get_32()
		var count := file.get_32()
		var image := Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, file.get_buffer(width * height * 4))
		image.generate_mipmaps()
		var f := file.get_buffer(count * 4).to_float32_array()
		var points := PackedVector3Array()
		var uvs := PackedVector2Array()
		var colors := PackedColorArray()
		for i in range(0, f.size(), 9):
			points.append(Vector3(f[i], f[i + 1], f[i + 2]))
			uvs.append(Vector2(f[i + 3], f[i + 4]))
			colors.append(Color(f[i + 5], f[i + 6], f[i + 7], f[i + 8]))
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		arrays[Mesh.ARRAY_COLOR] = colors
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var material := ShaderMaterial.new()
		material.shader = shader
		material.set_shader_parameter("tex", ImageTexture.create_from_image(image))
		var node := MeshInstance3D.new()
		node.mesh = mesh
		node.material_override = material
		add_child(node)

func _solid(x0: float, z0: float, x1: float, z1: float, turn := 0.0) -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(x1 - x0, 2.5, z1 - z0)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	var body := StaticBody3D.new()
	body.position = Vector3((x0 + x1) / 2.0, 1.25, (z0 + z1) / 2.0)
	body.rotation.y = turn
	body.add_child(collision)
	add_child(body)

func _colliders() -> void:
	# Dinding depan (pintu di x -0.95..0.95), samping, dan belakang
	_solid(-6.1, -0.2, -0.95, 0.05)
	_solid(0.95, -0.2, 6.1, 0.05)
	_solid(-5.3, -11.2, -5.0, 0.0)
	_solid(5.0, -11.2, 5.3, 0.0)
	_solid(-5.3, -10.5, 5.3, -10.3)
	# Rak, kasir, pagar, mobil
	_solid(-5.0, -10.45, -4.45, -2.05)
	_solid(-2.65, -8.65, -1.75, -4.05)
	_solid(0.05, -8.65, 0.95, -4.05)
	_solid(4.45, -6.65, 5.0, -3.05)
	_solid(2.65, -6.3, 3.55, -3.4)
	_solid(-3.2, 1.1, -1.5, 1.2)
	_solid(1.5, 1.1, 3.2, 1.2)
	_solid(-4.5, 2.95, -0.1, 4.65, -1.95)
