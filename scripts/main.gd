extends Node2D

const Player = preload("res://scripts/player.gd")
const Joystick = preload("res://scripts/joystick.gd")

func _ready() -> void:
	var ui := CanvasLayer.new()
	var joystick := Joystick.new()
	ui.add_child(joystick)

	var player := Player.new()
	player.joystick = joystick
	player.position = get_viewport_rect().size / 2.0

	add_child(player)
	add_child(ui)
