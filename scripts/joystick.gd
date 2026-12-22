extends Node2D

const MAX_DISTANCE := 100.0

var direction := Vector2.ZERO
var finger := -1
var _origin := Vector2.ZERO
var _knob := Vector2.ZERO

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var left: bool = event.position.x < get_viewport_rect().size.x / 2.0
		if event.pressed and finger == -1 and left:
			finger = event.index
			_origin = event.position
			_knob = event.position
		elif not event.pressed and event.index == finger:
			finger = -1
			direction = Vector2.ZERO
		queue_redraw()
	elif event is InputEventScreenDrag and event.index == finger:
		var offset: Vector2 = (event.position - _origin).limit_length(MAX_DISTANCE)
		_knob = _origin + offset
		direction = offset / MAX_DISTANCE
		queue_redraw()

func _draw() -> void:
	if finger == -1:
		return
	draw_circle(_origin, MAX_DISTANCE, Color(1, 1, 1, 0.15))
	draw_circle(_knob, 45.0, Color(1, 1, 1, 0.5))
