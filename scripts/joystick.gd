extends Node2D

const MAX_DISTANCE := 100.0

var direction := Vector2.ZERO
var _finger := -1
var _origin := Vector2.ZERO
var _knob := Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _finger == -1:
			_finger = event.index
			_origin = event.position
			_knob = event.position
		elif not event.pressed and event.index == _finger:
			_finger = -1
			direction = Vector2.ZERO
		queue_redraw()
	elif event is InputEventScreenDrag and event.index == _finger:
		var offset: Vector2 = (event.position - _origin).limit_length(MAX_DISTANCE)
		_knob = _origin + offset
		direction = offset / MAX_DISTANCE
		queue_redraw()

func _draw() -> void:
	if _finger == -1:
		return
	draw_circle(_origin, MAX_DISTANCE, Color(1, 1, 1, 0.15))
	draw_circle(_knob, 45.0, Color(1, 1, 1, 0.5))
