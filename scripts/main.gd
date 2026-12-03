extends Node3D
## Builds a temporary greybox cave until the selected art assets are imported.

const PLAYER_SCENE: PackedScene = preload("res://player/player.tscn")
const MOBILE_CONTROLS_SCRIPT: Script = preload("res://ui/mobile_controls.gd")

func _ready() -> void:
	_build_environment()
	_build_cave()
	var player := PLAYER_SCENE.instantiate()
	player.name = "Player"
	player.position = Vector3(0.0, 0.15, 2.0)
	add_child(player)

	var controls := Control.new()
	controls.name = "MobileControls"
	controls.set_script(MOBILE_CONTROLS_SCRIPT)
	controls.player = player
	controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var layer := CanvasLayer.new()
	layer.name = "MobileHUD"
	add_child(layer)
	layer.add_child(controls)

func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.28, 0.32, 0.42)
	environment.ambient_light_energy = 0.45
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	key_light.light_energy = 0.45
	key_light.shadow_enabled = true
	add_child(key_light)

func _build_cave() -> void:
	_add_box("CaveFloor", Vector3(0, -0.25, 0), Vector3(14, 0.5, 18), Color(0.19, 0.20, 0.23))
	_add_box("BackWall", Vector3(0, 2.0, -9), Vector3(14, 4.5, 0.5), Color(0.16, 0.17, 0.21))
	_add_box("LeftWall", Vector3(-7, 2.0, 0), Vector3(0.5, 4.5, 18), Color(0.17, 0.18, 0.22))
	_add_box("RightWall", Vector3(7, 2.0, 0), Vector3(0.5, 4.5, 18), Color(0.17, 0.18, 0.22))
	_add_box("Ceiling", Vector3(0, 4.35, 0), Vector3(14, 0.5, 18), Color(0.12, 0.13, 0.17))
	# The front remains open to represent the cave exit.
	_add_box("ExitLeftPillar", Vector3(-5.8, 1.8, 8.7), Vector3(2.4, 3.8, 0.5), Color(0.20, 0.19, 0.22))
	_add_box("ExitRightPillar", Vector3(5.8, 1.8, 8.7), Vector3(2.4, 3.8, 0.5), Color(0.20, 0.19, 0.22))
	_add_box("ExitLintel", Vector3(0, 3.55, 8.7), Vector3(9.2, 0.6, 0.5), Color(0.20, 0.19, 0.22))

func _add_box(node_name: String, box_position: Vector3, box_size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = box_position
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = box_size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.95
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box_size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
