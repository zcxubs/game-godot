extends Node3D

const LIMIT := 95.0
const LOOK_SPEED := 0.005

@export var speed := 5.0
var joystick
var _camera: Camera3D

func _ready() -> void:
	_camera = Camera3D.new()
	_camera.position.y = 1.6
	add_child(_camera)

# Geser sisi kanan layar untuk menoleh
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag and event.index != joystick.finger:
		rotate_y(-event.relative.x * LOOK_SPEED)
		_camera.rotation.x = clampf(_camera.rotation.x - event.relative.y * LOOK_SPEED, -1.4, 1.4)

func _process(delta: float) -> void:
	var input: Vector2 = joystick.direction
	if input == Vector2.ZERO:
		input = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	position += basis * Vector3(input.x, 0, input.y) * speed * delta
	position.x = clampf(position.x, -LIMIT, LIMIT)
	position.z = clampf(position.z, -LIMIT, LIMIT)
