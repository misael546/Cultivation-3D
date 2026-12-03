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
var _avatar_root: Node3D
var _avatar_body: Node3D
var _left_arm: Node3D
var _right_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_model_root = get_node_or_null("CharacterModel") as Node3D
	_skeleton = _find_skeleton(_model_root)
	_hide_imported_meshes(_model_root)
	_build_stylized_avatar()
	if _skeleton != null:
		for bone_name in ["thigh_l", "thigh_r", "calf_l", "calf_r", "upperarm_l", "upperarm_r", "lowerarm_l", "lowerarm_r", "spine_02", "Head"]:
			_bone_ids[bone_name] = _skeleton.find_bone(bone_name)


func _hide_imported_meshes(node: Node) -> void:
	if node == null:
		return
	if node is MeshInstance3D:
		(node as MeshInstance3D).visible = false
	for child in node.get_children():
		_hide_imported_meshes(child)

func _avatar_material(color: Color, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = 0.48
	return m

func _avatar_part(parent: Node3D, label: String, mesh: PrimitiveMesh, at: Vector3, scale_to: Vector3, material: Material) -> void:
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = mesh
	part.position = at
	part.scale = scale_to
	part.material_override = material
	parent.add_child(part)

func _build_stylized_avatar() -> void:
	_avatar_root = Node3D.new()
	_avatar_root.name = "StylizedCultivator"
	add_child(_avatar_root)
	var robe := _avatar_material(Color(0.035, 0.28, 0.32))
	var trim := _avatar_material(Color(0.10, 0.48, 0.46))
	var jade_light := _avatar_material(Color(0.20, 0.66, 0.57), 0.18)
	var dark_teal := _avatar_material(Color(0.018, 0.16, 0.20))
	var thread := _avatar_material(Color(0.94, 0.75, 0.36), 0.32)
	var gold := _avatar_material(Color(0.84, 0.59, 0.22), 0.55)
	var skin := _avatar_material(Color(0.76, 0.49, 0.35))
	var hair := _avatar_material(Color(0.055, 0.045, 0.065))
	var pants := _avatar_material(Color(0.12, 0.15, 0.21))
	var boots := _avatar_material(Color(0.22, 0.13, 0.08))
	var torso := CapsuleMesh.new()
	torso.radius = 0.31
	torso.height = 0.92
	_avatar_part(_avatar_root, "JadeRobe", torso, Vector3(0, 1.08, 0), Vector3(1, 1, 0.78), robe)
	var hem := CylinderMesh.new()
	hem.top_radius = 0.25
	hem.bottom_radius = 0.39
	hem.height = 0.42
	hem.radial_segments = 32
	_avatar_part(_avatar_root, "RobeHem", hem, Vector3(0, 0.70, 0), Vector3.ONE, trim)
	var belt := CylinderMesh.new()
	belt.top_radius = 0.315
	belt.bottom_radius = 0.315
	belt.height = 0.09
	belt.radial_segments = 32
	_avatar_part(_avatar_root, "GoldBelt", belt, Vector3(0, 0.91, 0), Vector3(1, 1, 0.8), gold)
	var head := SphereMesh.new()
	head.radius = 0.235
	head.height = 0.47
	_avatar_part(_avatar_root, "Face", head, Vector3(0, 1.78, 0), Vector3(0.92, 1, 0.88), skin)
	var cap := SphereMesh.new()
	cap.radius = 0.245
	cap.height = 0.30
	_avatar_part(_avatar_root, "Hair", cap, Vector3(0, 1.94, 0.025), Vector3(1, 0.72, 0.96), hair)
	var fringe := BoxMesh.new()
	fringe.size = Vector3(0.29, 0.075, 0.075)
	_avatar_part(_avatar_root, "HairFringe", fringe, Vector3(0, 1.865, -0.195), Vector3.ONE, hair)
	for strand in [-1.0, 0.0, 1.0]:
		var bang := CapsuleMesh.new()
		bang.radius = 0.026
		bang.height = 0.16
		var bang_part := MeshInstance3D.new()
		bang_part.name = "LayeredHairStrand"
		bang_part.mesh = bang
		bang_part.position = Vector3(strand * 0.075, 1.815 + absf(strand) * 0.012, -0.218)
		bang_part.rotation_degrees.z = strand * -13.0
		bang_part.material_override = hair
		_avatar_root.add_child(bang_part)
	# Long, swept side locks and a fitted gold headband give the cultivator a clear silhouette.
	for side in [-1.0, 1.0]:
		var lock := CapsuleMesh.new()
		lock.radius = 0.052
		lock.height = 0.38
		_avatar_part(_avatar_root, "LongHairLock", lock, Vector3(side * 0.205, 1.68, 0.055), Vector3(0.88, 1.0, 0.9), hair)
	var headband := TorusMesh.new()
	headband.inner_radius = 0.215
	headband.outer_radius = 0.235
	var headband_part := MeshInstance3D.new()
	headband_part.name = "GoldHeadband"
	headband_part.mesh = headband
	headband_part.position = Vector3(0, 1.915, 0.012)
	headband_part.rotation_degrees.x = 90.0
	headband_part.scale = Vector3(1.0, 0.92, 0.82)
	headband_part.material_override = gold
	_avatar_root.add_child(headband_part)
	var forehead_jade := SphereMesh.new()
	forehead_jade.radius = 0.034
	forehead_jade.height = 0.052
	_avatar_part(_avatar_root, "ForeheadJade", forehead_jade, Vector3(0, 1.91, -0.225), Vector3(1.0, 1.0, 0.55), _avatar_material(Color(0.12, 0.72, 0.59), 0.3))
	for side in [-1.0, 1.0]:
		var eye_white := SphereMesh.new()
		eye_white.radius = 0.035
		eye_white.height = 0.052
		_avatar_part(_avatar_root, "EyeWhite", eye_white, Vector3(side * 0.085, 1.79, -0.205), Vector3(1, 1, 0.45), _avatar_material(Color(0.91, 0.84, 0.68)))
		var pupil := SphereMesh.new()
		pupil.radius = 0.018
		pupil.height = 0.026
		_avatar_part(_avatar_root, "EyePupil", pupil, Vector3(side * 0.085, 1.79, -0.232), Vector3(1, 1, 0.45), _avatar_material(Color(0.075, 0.055, 0.04)))
		var brow := BoxMesh.new()
		brow.size = Vector3(0.085, 0.018, 0.025)
		_avatar_part(_avatar_root, "Eyebrow", brow, Vector3(side * 0.085, 1.835, -0.205), Vector3.ONE, hair)
		var shoulder := SphereMesh.new()
		shoulder.radius = 0.125
		shoulder.height = 0.16
		_avatar_part(_avatar_root, "GoldShoulder", shoulder, Vector3(side * 0.32, 1.37, -0.015), Vector3(1, 0.72, 0.9), gold)
	var nose := SphereMesh.new()
	nose.radius = 0.035
	nose.height = 0.055
	_avatar_part(_avatar_root, "Nose", nose, Vector3(0, 1.755, -0.22), Vector3(0.85, 1.0, 0.7), skin)
	var mouth := BoxMesh.new()
	mouth.size = Vector3(0.075, 0.012, 0.014)
	_avatar_part(_avatar_root, "Mouth", mouth, Vector3(0, 1.695, -0.224), Vector3.ONE, _avatar_material(Color(0.30, 0.12, 0.10)))
	for side in [-1.0, 1.0]:
		var ear := SphereMesh.new()
		ear.radius = 0.065
		ear.height = 0.10
		_avatar_part(_avatar_root, "Ear", ear, Vector3(side * 0.222, 1.77, -0.005), Vector3(0.72, 1.0, 0.75), skin)
		var eye_glint := SphereMesh.new()
		eye_glint.radius = 0.009
		eye_glint.height = 0.012
		_avatar_part(_avatar_root, "EyeGlint", eye_glint, Vector3(side * 0.078, 1.80, -0.251), Vector3.ONE, _avatar_material(Color(1.0, 0.96, 0.78)))
	var hair_knot := SphereMesh.new()
	hair_knot.radius = 0.085
	hair_knot.height = 0.17
	_avatar_part(_avatar_root, "HairKnot", hair_knot, Vector3(0, 2.055, 0.105), Vector3(0.85, 1.0, 0.85), hair)
	var collar := TorusMesh.new()
	collar.inner_radius = 0.22
	collar.outer_radius = 0.255
	var collar_part := MeshInstance3D.new()
	collar_part.name = "GoldCollar"
	collar_part.mesh = collar
	collar_part.position = Vector3(0, 1.48, 0)
	collar_part.rotation_degrees.x = 90.0
	collar_part.scale = Vector3(1.0, 0.82, 0.72)
	collar_part.material_override = gold
	_avatar_root.add_child(collar_part)
	var chest_seal := CylinderMesh.new()
	chest_seal.top_radius = 0.075
	chest_seal.bottom_radius = 0.075
	chest_seal.height = 0.035
	chest_seal.radial_segments = 6
	_avatar_part(_avatar_root, "JadeOrderEmblem", chest_seal, Vector3(0, 1.22, -0.247), Vector3(1.0, 1.0, 0.35), gold)
	var robe_trim := BoxMesh.new()
	robe_trim.size = Vector3(0.035, 0.64, 0.025)
	_avatar_part(_avatar_root, "RobeFrontTrim", robe_trim, Vector3(0.19, 1.02, -0.235), Vector3.ONE, gold)
	# Layered crossed lapels, hem piping and a hanging sash break up the plain robe surface.
	var lapel_left := BoxMesh.new()
	lapel_left.size = Vector3(0.075, 0.62, 0.026)
	var lapel_left_part := MeshInstance3D.new()
	lapel_left_part.name = "CrossedRobeLapelLeft"
	lapel_left_part.mesh = lapel_left
	lapel_left_part.position = Vector3(-0.075, 1.20, -0.259)
	lapel_left_part.rotation_degrees.z = -31.0
	lapel_left_part.material_override = trim
	_avatar_root.add_child(lapel_left_part)
	var lapel_right := BoxMesh.new()
	lapel_right.size = Vector3(0.068, 0.57, 0.026)
	var lapel_right_part := MeshInstance3D.new()
	lapel_right_part.name = "CrossedRobeLapelRight"
	lapel_right_part.mesh = lapel_right
	lapel_right_part.position = Vector3(0.075, 1.19, -0.259)
	lapel_right_part.rotation_degrees.z = 31.0
	lapel_right_part.material_override = robe
	_avatar_root.add_child(lapel_right_part)
	var hem_piping := TorusMesh.new()
	hem_piping.inner_radius = 0.372
	hem_piping.outer_radius = 0.382
	_avatar_part(_avatar_root, "GoldRobeHem", hem_piping, Vector3(0, 0.49, 0), Vector3(1.0, 0.42, 0.88), gold)
	var sash := BoxMesh.new()
	sash.size = Vector3(0.11, 0.42, 0.022)
	_avatar_part(_avatar_root, "Sash", sash, Vector3(-0.24, 0.69, -0.19), Vector3.ONE, gold)
	var sash_tail := BoxMesh.new()
	sash_tail.size = Vector3(0.085, 0.48, 0.026)
	var sash_tail_part := MeshInstance3D.new()
	sash_tail_part.name = "FlowingSashTail"
	sash_tail_part.mesh = sash_tail
	sash_tail_part.position = Vector3(-0.28, 0.43, -0.23)
	sash_tail_part.rotation_degrees.z = -12.0
	sash_tail_part.material_override = gold
	_avatar_root.add_child(sash_tail_part)
	# Fine layered robe panels and embroidered cultivation motifs.
	var front_panel := BoxMesh.new()
	front_panel.size = Vector3(0.22, 0.54, 0.018)
	_avatar_part(_avatar_root, "InnerRobePanel", front_panel, Vector3(0.0, 1.03, -0.252), Vector3.ONE, dark_teal)
	for row in range(3):
		var stitch := SphereMesh.new()
		stitch.radius = 0.022
		stitch.height = 0.035
		_avatar_part(_avatar_root, "RobeEmbroidery", stitch, Vector3(0.0, 0.88 + row * 0.13, -0.267), Vector3(1.0, 1.0, 0.45), thread)
	var shoulder_seam := BoxMesh.new()
	shoulder_seam.size = Vector3(0.40, 0.035, 0.025)
	var shoulder_seam_part := MeshInstance3D.new()
	shoulder_seam_part.name = "ShoulderSeam"
	shoulder_seam_part.mesh = shoulder_seam
	shoulder_seam_part.position = Vector3(0, 1.39, -0.205)
	shoulder_seam_part.material_override = thread
	_avatar_root.add_child(shoulder_seam_part)
	# A tied rear ponytail gives the silhouette depth from side and back views.
	var ponytail := CapsuleMesh.new()
	ponytail.radius = 0.055
	ponytail.height = 0.42
	var ponytail_part := MeshInstance3D.new()
	ponytail_part.name = "LongPonytail"
	ponytail_part.mesh = ponytail
	ponytail_part.position = Vector3(0, 1.73, 0.29)
	ponytail_part.rotation_degrees.x = -28.0
	ponytail_part.material_override = hair
	_avatar_root.add_child(ponytail_part)
	var hair_tie := TorusMesh.new()
	hair_tie.inner_radius = 0.065
	hair_tie.outer_radius = 0.085
	var hair_tie_part := MeshInstance3D.new()
	hair_tie_part.name = "GoldHairTie"
	hair_tie_part.mesh = hair_tie
	hair_tie_part.position = Vector3(0, 1.98, 0.12)
	hair_tie_part.rotation_degrees.x = 90.0
	hair_tie_part.material_override = gold
	_avatar_root.add_child(hair_tie_part)
	# Sleeve piping and small jade clasps add readable detail without bulky shapes.
	for side in [-1.0, 1.0]:
		var sleeve_band := TorusMesh.new()
		sleeve_band.inner_radius = 0.105
		sleeve_band.outer_radius = 0.125
		var sleeve_band_part := MeshInstance3D.new()
		sleeve_band_part.name = "SleeveGoldPiping"
		sleeve_band_part.mesh = sleeve_band
		sleeve_band_part.position = Vector3(side * 0.39, 1.22, 0.0)
		sleeve_band_part.rotation_degrees.z = 90.0
		sleeve_band_part.material_override = thread
		_avatar_root.add_child(sleeve_band_part)
	var clasp := BoxMesh.new()
	clasp.size = Vector3(0.09, 0.055, 0.035)
	_avatar_part(_avatar_root, "JadeBeltClasp", clasp, Vector3(0.0, 0.91, -0.27), Vector3.ONE, jade_light)
	var belt_pouch := SphereMesh.new()
	belt_pouch.radius = 0.105
	belt_pouch.height = 0.17
	_avatar_part(_avatar_root, "CultivationPouch", belt_pouch, Vector3(0.28, 0.88, -0.15), Vector3(1.0, 0.82, 0.65), _avatar_material(Color(0.28, 0.16, 0.09)))
	var pouch_seal := SphereMesh.new()
	pouch_seal.radius = 0.035
	pouch_seal.height = 0.05
	_avatar_part(_avatar_root, "PouchJadeSeal", pouch_seal, Vector3(0.28, 0.89, -0.218), Vector3.ONE, _avatar_material(Color(0.12, 0.70, 0.57), 0.25))
	var back_emblem := TorusMesh.new()
	back_emblem.inner_radius = 0.13
	back_emblem.outer_radius = 0.17
	var back_ring := MeshInstance3D.new()
	back_ring.name = "OrderEmblemBack"
	back_ring.mesh = back_emblem
	back_ring.position = Vector3(0, 1.18, 0.255)
	back_ring.rotation_degrees.x = 90.0
	back_ring.material_override = gold
	_avatar_root.add_child(back_ring)
	var back_jade := SphereMesh.new()
	back_jade.radius = 0.105
	back_jade.height = 0.18
	_avatar_part(_avatar_root, "BackJade", back_jade, Vector3(0, 1.18, 0.25), Vector3(1, 1, 0.55), _avatar_material(Color(0.12, 0.63, 0.52), 0.25))
	_left_arm = _make_avatar_arm("LeftArm", Vector3(-0.36, 1.34, 0), skin, trim)
	_right_arm = _make_avatar_arm("RightArm", Vector3(0.36, 1.34, 0), skin, trim)
	_left_leg = _make_avatar_leg("LeftLeg", Vector3(-0.16, 0.53, 0), pants, boots)
	_right_leg = _make_avatar_leg("RightLeg", Vector3(0.16, 0.53, 0), pants, boots)
	_avatar_root.add_child(_left_arm)
	_avatar_root.add_child(_right_arm)
	_avatar_root.add_child(_left_leg)
	_avatar_root.add_child(_right_leg)

func _make_avatar_arm(label: String, at: Vector3, skin: Material, sleeve: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = label
	pivot.position = at
	var upper := CapsuleMesh.new()
	upper.radius = 0.13
	upper.height = 0.48
	_avatar_part(pivot, "Sleeve", upper, Vector3(0, -0.18, 0), Vector3.ONE, sleeve)
	var lower := CapsuleMesh.new()
	lower.radius = 0.085
	lower.height = 0.34
	_avatar_part(pivot, "Forearm", lower, Vector3(0, -0.51, 0), Vector3.ONE, skin)
	var cuff := CylinderMesh.new()
	cuff.top_radius = 0.105
	cuff.bottom_radius = 0.105
	cuff.height = 0.075
	_avatar_part(pivot, "GoldWristCuff", cuff, Vector3(0, -0.43, 0), Vector3.ONE, _avatar_material(Color(0.78, 0.52, 0.18), 0.35))
	var hand := SphereMesh.new()
	hand.radius = 0.09
	hand.height = 0.16
	_avatar_part(pivot, "Hand", hand, Vector3(0, -0.71, 0), Vector3.ONE, skin)
	return pivot

func _make_avatar_leg(label: String, at: Vector3, pants: Material, boots: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = label
	pivot.position = at
	var leg := CapsuleMesh.new()
	leg.radius = 0.13
	leg.height = 0.62
	_avatar_part(pivot, "Trouser", leg, Vector3(0, -0.20, 0), Vector3.ONE, pants)
	var boot_cuff := CylinderMesh.new()
	boot_cuff.top_radius = 0.14
	boot_cuff.bottom_radius = 0.14
	boot_cuff.height = 0.11
	_avatar_part(pivot, "BootGoldTrim", boot_cuff, Vector3(0, -0.42, 0), Vector3.ONE, _avatar_material(Color(0.72, 0.48, 0.18), 0.25))
	var boot := BoxMesh.new()
	boot.size = Vector3(0.25, 0.17, 0.39)
	_avatar_part(pivot, "Boot", boot, Vector3(0, -0.52, -0.075), Vector3.ONE, boots)
	return pivot

func _update_avatar_animation() -> void:
	if _avatar_root == null:
		return
	var speed := Vector2(velocity.x, velocity.z).length()
	var stride := sin(_animation_clock * 6.0) * clampf(speed / sprint_speed, 0.0, 1.0)
	_left_arm.rotation.x = stride * 0.34
	_right_arm.rotation.x = -stride * 0.34
	_left_leg.rotation.x = -stride * 0.62
	_right_leg.rotation.x = stride * 0.62
	_avatar_root.position.y = sin(_animation_clock * 2.0) * (0.018 if speed < 0.35 else 0.035)

func _apply_model_material(node: Node) -> void:
	if node == null:
		return
	if node is MeshInstance3D and node.name == "SuperHero_Male":
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.78, 0.86, 0.94)
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.roughness = 0.78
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
	# Convert the shoulder swing to the humanoid rig's local X axis.
	_set_bone_angle("upperarm_l", Vector3.BACK, 1.12 - stride * 0.24)
	_set_bone_angle("upperarm_r", Vector3.BACK, -1.12 + stride * 0.24)
	_set_bone_angle("lowerarm_l", Vector3.RIGHT, -0.18 - absf(stride) * 0.10)
	_set_bone_angle("lowerarm_r", Vector3.LEFT, 0.18 + absf(stride) * 0.10)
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
	if direction.length() > 0.12 and _avatar_root != null:
		var facing_y := atan2(-direction.x, -direction.z)
		_avatar_root.rotation.y = lerp_angle(_avatar_root.rotation.y, facing_y, delta * 10.0)
	var is_sprinting := Input.is_action_pressed("sprint") or _mobile_sprint
	var target_speed := sprint_speed if is_sprinting else walk_speed
	var target_velocity := direction * target_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)


	move_and_slide()
	_update_procedural_animation(delta)
	_update_avatar_animation()
	_mobile_jump = false
