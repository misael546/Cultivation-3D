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

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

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
	rotate_y(-delta.x * sensitivity)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - delta.y * sensitivity, deg_to_rad(-55), deg_to_rad(35))

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif Input.is_action_just_pressed("jump") or _mobile_jump:
		velocity.y = jump_velocity

	var keyboard_input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var input_vector := keyboard_input if keyboard_input.length() > 0.05 else _mobile_move
	var forward := -global_basis.z
	var right := global_basis.x
	var direction := (right * input_vector.x + forward * -input_vector.y).normalized()
	var is_sprinting := Input.is_action_pressed("sprint") or _mobile_sprint
	var target_speed := sprint_speed if is_sprinting else walk_speed
	var target_velocity := direction * target_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	if direction.length() > 0.1:
		var target_yaw := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, minf(1.0, 10.0 * delta))

	move_and_slide()
	_mobile_jump = false
