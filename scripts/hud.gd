extends Control

signal action

var move := Vector2.ZERO
var look := Vector2.ZERO
var running := false
var can_act := false
var act_text := "BUKA"
var _stick := -1
var _origin := Vector2.ZERO
var _knob := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _run_pos() -> Vector2:
	return size - Vector2(140, 130)

func _act_pos() -> Vector2:
	return size - Vector2(300, 230)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if not event.pressed:
			if event.index == _stick:
				_stick = -1
				move = Vector2.ZERO
		elif event.position.distance_to(_run_pos()) < 80:
			running = not running
		elif can_act and event.position.distance_to(_act_pos()) < 85:
			action.emit()
		elif _stick == -1 and event.position.x < size.x * 0.45:
			_stick = event.index
			_origin = event.position
			_knob = event.position
	elif event is InputEventScreenDrag:
		if event.index == _stick:
			var offset: Vector2 = (event.position - _origin).limit_length(90)
			_knob = _origin + offset
			move = offset / 90.0
		else:
			look += event.relative

func _process(_delta: float) -> void:
	queue_redraw()

func _button(center: Vector2, radius: float, text: String, active: bool) -> void:
	draw_circle(center, radius, Color(1, 1, 1, 0.85) if active else Color(0, 0, 0, 0.4))
	draw_arc(center, radius, 0, TAU, 48, Color(1, 1, 1, 0.8), 3, true)
	var ink := Color.BLACK if active else Color.WHITE
	draw_string(ThemeDB.fallback_font, center + Vector2(-radius, 9), text, HORIZONTAL_ALIGNMENT_CENTER, radius * 2, 26, ink)

func _draw() -> void:
	var middle := size / 2.0
	draw_circle(middle, 6 if can_act else 4, Color(0, 0, 0, 0.5))
	draw_circle(middle, 4 if can_act else 2.5, Color.WHITE)
	if can_act:
		draw_arc(middle, 14, 0, TAU, 32, Color.WHITE, 2, true)
		_button(_act_pos(), 70, act_text, false)
	var base := _origin if _stick != -1 else Vector2(180, size.y - 160)
	var knob := _knob if _stick != -1 else base
	draw_circle(base, 95, Color(0, 0, 0, 0.3))
	draw_arc(base, 95, 0, TAU, 48, Color(1, 1, 1, 0.5), 3, true)
	draw_circle(knob, 40, Color(1, 1, 1, 0.6))
	_button(_run_pos(), 65, "LARI", running)
