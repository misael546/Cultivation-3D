extends Control
## Minimal on-screen joystick, jump/sprint buttons, and right-side camera drag.

var player: CharacterBody3D
var joystick_radius: float = 76.0
var _move_touch := -1
var _look_touch := -1
var _jump_touch := -1
var _sprint_touch := -1
var _joystick_origin := Vector2.ZERO
var _joystick_value := Vector2.ZERO
var _jump_down := false
var _sprint_down := false
var _look_previous := Vector2.ZERO

func _ready() -> void:
	set_process_input(true)
	visible = OS.has_feature("mobile")
	queue_redraw()

func _input(event: InputEvent) -> void:
	var screen_size := get_viewport_rect().size
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < screen_size.x * 0.48 and _move_touch == -1:
				_move_touch = event.index
				_joystick_origin = event.position
				_update_joystick(event.position)
			elif event.position.x > screen_size.x * 0.52:
				if event.position.y > screen_size.y - 190 and event.position.x > screen_size.x - 170:
					_jump_touch = event.index
					_jump_down = true
				elif event.position.y > screen_size.y - 190 and event.position.x > screen_size.x - 330:
					_sprint_touch = event.index
					_sprint_down = true
				elif _look_touch == -1:
					_look_touch = event.index
					_look_previous = event.position
		else:
			if event.index == _move_touch:
				_move_touch = -1
				_joystick_value = Vector2.ZERO
			if event.index == _look_touch:
				_look_touch = -1
			if event.index == _jump_touch:
				_jump_touch = -1
				_jump_down = false
			if event.index == _sprint_touch:
				_sprint_touch = -1
				_sprint_down = false
	elif event is InputEventScreenDrag:
		if event.index == _move_touch:
			_update_joystick(event.position)
		elif event.index == _look_touch and is_instance_valid(player):
			player.call("rotate_camera_from_touch", event.position - _look_previous)
			_look_previous = event.position
	_sync_player_input()
	queue_redraw()

func _update_joystick(position: Vector2) -> void:
	var offset := position - _joystick_origin
	_joystick_value = offset.limit_length(joystick_radius) / joystick_radius

func _sync_player_input() -> void:
	if is_instance_valid(player):
		player.call("set_mobile_input", _joystick_value, _jump_down, _sprint_down)

func _draw() -> void:
	var size := get_viewport_rect().size
	var origin := _joystick_origin if _move_touch != -1 else Vector2(125, size.y - 135)
	draw_circle(origin, joystick_radius, Color(0.08, 0.10, 0.14, 0.25))
	draw_arc(origin, joystick_radius, 0, TAU, 48, Color(0.75, 0.82, 0.95, 0.55), 3.0)
	draw_circle(origin + _joystick_value * joystick_radius, 30, Color(0.72, 0.82, 1.0, 0.55))
	var jump_center := Vector2(size.x - 92, size.y - 115)
	var sprint_center := Vector2(size.x - 245, size.y - 105)
	draw_circle(jump_center, 48, Color(0.25, 0.55, 0.9, 0.55 if not _jump_down else 0.9))
	draw_string(ThemeDB.fallback_font, jump_center + Vector2(-19, 7), "SALTO", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color.WHITE)
	draw_circle(sprint_center, 39, Color(0.35, 0.65, 0.35, 0.55 if not _sprint_down else 0.9))
	draw_string(ThemeDB.fallback_font, sprint_center + Vector2(-28, 6), "CORRER", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
