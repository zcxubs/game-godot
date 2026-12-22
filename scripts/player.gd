extends CharacterBody2D

const RADIUS := 40.0

@export var speed := 400.0
var joystick

func _ready() -> void:
	var shape := CircleShape2D.new()
	shape.radius = RADIUS
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)

func _physics_process(_delta: float) -> void:
	var direction: Vector2 = joystick.direction
	if direction == Vector2.ZERO:
		direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * speed
	move_and_slide()
	var area := get_viewport_rect().size
	position = position.clamp(Vector2.ONE * RADIUS, area - Vector2.ONE * RADIUS)

func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS, Color.ORANGE)
