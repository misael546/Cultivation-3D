extends CharacterBody3D
## Third-person controller. Keyboard works in editor; touch input is supplied by MobileControls.

@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6.5
@export var acceleration: float = 18.0
@export var jump_velocity: float = 5.2
@export var mouse_sensitivity: float = 0.003
@export var touch_sensitivity: float = 0.004

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D

var _mobile_move := Vector2.ZERO
var _mobile_jump := false
var _mobile_sprint := false
var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var _look_touch_id: int = -1
var _skeleton: Skeleton3D
var _bone_ids: Dictionary = {}
var _animation_clock := 0.0
var _model_root: Node3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_model_root = get_node_or_null("CharacterModel") as Node3D
	_skeleton = _find_skeleton(_model_root)
	_apply_model_material(_model_root)
	if _skeleton != null:
		for bone_name in ["thigh_l", "thigh_r", "calf_l", "calf_r", "upperarm_l", "upperarm_r", "lowerarm_l", "lowerarm_r", "spine_02", "Head"]:
			_bone_ids[bone_name] = _skeleton.find_bone(bone_name)

func _apply_model_material(node: Node) -> void:
	if node == null:
		return
	if node is MeshInstance3D and node.name == "SuperHero_Male":
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.62, 0.74, 0.82)
		material.roughness = 0.72
		material.metallic = 0.04
		material.metallic_specular = 0.35
		node.material_override = material
	for child in node.get_children():
		_apply_model_material(child)

func _find_skeleton(node: Node) -> Skeleton3D:
	if node == null:
		return null
	if node is Skeleton3D:
		return node
	for child in node.get_children():
		var result := _find_skeleton(child)
		if result != null:
			return result
	return null

func _set_bone_angle(bone_name: String, axis: Vector3, angle: float) -> void:
	var bone_id := int(_bone_ids.get(bone_name, -1))
	if bone_id >= 0 and _skeleton != null:
		_skeleton.set_bone_pose_rotation(bone_id, Quaternion(axis, angle))

func _update_procedural_animation(delta: float) -> void:
	if _skeleton == null:
		return
	_animation_clock += delta
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var moving := horizontal_speed > 0.35
	var sprinting := horizontal_speed > walk_speed + 0.6
	var blend := clampf(horizontal_speed / sprint_speed, 0.0, 1.0)
	var stride_speed := 8.5 if sprinting else 6.0
	var stride := sin(_animation_clock * stride_speed) * blend
	var idle_breath := sin(_animation_clock * 1.8) * 0.025
	# Lower the arms from the imported T-pose and animate a subtle breathing idle.
	_set_bone_angle("upperarm_l", Vector3.FORWARD, 1.18 - stride * 0.22)
	_set_bone_angle("upperarm_r", Vector3.FORWARD, -1.18 + stride * 0.22)
	_set_bone_angle("lowerarm_l", Vector3.RIGHT, -0.12 - absf(stride) * 0.12)
	_set_bone_angle("lowerarm_r", Vector3.RIGHT, 0.12 + absf(stride) * 0.12)
	_set_bone_angle("thigh_l", Vector3.RIGHT, stride * 0.48)
	_set_bone_angle("thigh_r", Vector3.RIGHT, -stride * 0.48)
	_set_bone_angle("calf_l", Vector3.RIGHT, maxf(0.0, -stride) * 0.5)
	_set_bone_angle("calf_r", Vector3.RIGHT, maxf(0.0, stride) * 0.5)
	_set_bone_angle("spine_02", Vector3.RIGHT, idle_breath - (0.08 if moving else 0.0))
	_set_bone_angle("Head", Vector3.RIGHT, -idle_breath * 0.6)

func set_mobile_input(move: Vector2, jump_pressed: bool, sprint_pressed: bool) -> void:
	_mobile_move = move.limit_length(1.0)
	_mobile_jump = jump_pressed
	_mobile_sprint = sprint_pressed

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if event.pressed else Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative, mouse_sensitivity)

func rotate_camera_from_touch(delta: Vector2) -> void:
	_rotate_camera(delta, touch_sensitivity)

func _rotate_camera(delta: Vector2, sensitivity: float) -> void:
	camera_pivot.rotation.y -= delta.x * sensitivity
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - delta.y * sensitivity, deg_to_rad(-55), deg_to_rad(35))

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif Input.is_action_just_pressed("jump") or _mobile_jump:
		velocity.y = jump_velocity

	var keyboard_input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var input_vector := keyboard_input if keyboard_input.length() > 0.05 else _mobile_move
	var forward := -camera_pivot.global_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := camera_pivot.global_basis.x
	right.y = 0.0
	right = right.normalized()
	var direction := (right * input_vector.x + forward * -input_vector.y).normalized()
	var is_sprinting := Input.is_action_pressed("sprint") or _mobile_sprint
	var target_speed := sprint_speed if is_sprinting else walk_speed
	var target_velocity := direction * target_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)


	move_and_slide()
	_update_procedural_animation(delta)
	_mobile_jump = false
