extends Node3D

var open := false
var _hinges: Array[Node3D] = []
var _outlines: Array[MeshInstance3D] = []

func _ready() -> void:
	_leaf(-0.95, 1.0)
	_leaf(0.95, -1.0)

func _bar(parent: Node3D, pos: Vector3, size: Vector3, color: Color, glow := false) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	if glow:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if color.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var box := BoxMesh.new()
	box.size = size
	box.material = material
	var mesh := MeshInstance3D.new()
	mesh.mesh = box
	mesh.position = pos
	parent.add_child(mesh)
	return mesh

func _leaf(x: float, side: float) -> void:
	var hinge := Node3D.new()
	hinge.position.x = x
	add_child(hinge)
	_hinges.append(hinge)

	var body := AnimatableBody3D.new()
	body.sync_to_physics = false
	body.set_meta("door", self)
	hinge.add_child(body)
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.94, 2.3, 0.08)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = Vector3(side * 0.47, 1.15, 0)
	body.add_child(collision)

	var frame := Color(0.62, 0.62, 0.56)
	for px in [0.04, 0.9]:
		_bar(hinge, Vector3(side * px, 1.15, 0), Vector3(0.08, 2.3, 0.07), frame)
	for py in [0.05, 1.05, 2.26]:
		_bar(hinge, Vector3(side * 0.47, py, 0), Vector3(0.94, 0.09, 0.07), frame)
	_bar(hinge, Vector3(side * 0.47, 1.15, 0), Vector3(0.86, 2.2, 0.02), Color(0.6, 0.75, 0.8, 0.18))
	_bar(hinge, Vector3(side * 0.82, 1.1, 0.07), Vector3(0.04, 0.45, 0.04), Color(0.8, 0.8, 0.75))

	for px in [0.0, 0.94]:
		_outlines.append(_bar(hinge, Vector3(side * px, 1.15, 0.06), Vector3(0.025, 2.33, 0.025), Color.WHITE, true))
	for py in [0.0, 2.31]:
		_outlines.append(_bar(hinge, Vector3(side * 0.47, py, 0.06), Vector3(0.96, 0.025, 0.025), Color.WHITE, true))
	highlight(false)

func highlight(on: bool) -> void:
	for line in _outlines:
		line.visible = on

func toggle() -> void:
	open = not open
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC)
	var angle := 95.0 if open else 0.0
	tween.tween_property(_hinges[0], "rotation_degrees:y", angle, 0.9)
	tween.tween_property(_hinges[1], "rotation_degrees:y", -angle, 0.9)
