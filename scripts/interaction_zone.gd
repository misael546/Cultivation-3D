extends Area3D
## Shows a contextual prompt while the player is close to the cave's fixed parchment.

@export var prompt_text: String = "Pergamino espiritual"
var _game_ui: Control

func configure(game_ui: Control) -> void:
	_game_ui = game_ui

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		if is_instance_valid(_game_ui) and _game_ui.has_method("set_near_parchment"):
			_game_ui.call("set_near_parchment", true)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		if is_instance_valid(_game_ui) and _game_ui.has_method("set_near_parchment"):
			_game_ui.call("set_near_parchment", false)
