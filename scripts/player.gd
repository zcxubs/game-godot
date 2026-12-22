extends CharacterBody3D

const EYE := 1.62

var hud
var _camera := Camera3D.new()
var _door
var _step := 0.0
var _power := 0.0

func _ready() -> void:
	var shape := CapsuleShape3D.new()
	shape.radius = 0.28
	shape.height = 1.7
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = 0.86
	add_child(collision)
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	_camera.position.y = EYE
	_camera.fov = 70
	add_child(_camera)

func _physics_process(delta: float) -> void:
	rotate_y(-hud.look.x * 0.004)
	_camera.rotation.x = clampf(_camera.rotation.x - hud.look.y * 0.004, -1.3, 1.3)
	hud.look = Vector2.ZERO

	var input: Vector2 = hud.move
	var speed := 4.8 if hud.running else 2.2
	velocity = basis * Vector3(input.x, 0, input.y) * speed
	move_and_slide()
	position.x = clampf(position.x, -14, 14)
	position.z = clampf(position.z, -11, 14)

	# Guncangan kamera: pelan saat jalan, kuat saat lari
	var moving := input.length() > 0.1 and get_real_velocity().length() > 0.3
	var target := 0.0
	if moving:
		target = 0.07 if hud.running else 0.025
		_step += delta * TAU * (2.9 if hud.running else 1.8)
	_power = lerpf(_power, target, delta * 8.0)
	_camera.position = Vector3(cos(_step * 0.5) * _power * 0.7, EYE + sin(_step) * _power, 0)
	_camera.rotation.z = cos(_step * 0.5) * _power * 0.25
	_aim()

func _aim() -> void:
	var from := _camera.global_position
	var to := from - _camera.global_basis.z * 2.8
	var query := PhysicsRayQueryParameters3D.create(from, to, 1, [get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var door = null
	if hit and hit.collider.has_meta("door"):
		door = hit.collider.get_meta("door")
	if _door and _door != door:
		_door.highlight(false)
	_door = door
	hud.can_act = door != null
	if door:
		door.highlight(true)
		hud.act_text = "TUTUP" if door.open else "BUKA"

func act() -> void:
	if _door:
		_door.toggle()
