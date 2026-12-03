extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _find_mesh_instances(node: Node) -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	if node is MeshInstance3D and node.mesh != null:
		found.append(node)
	for child in node.get_children():
		found.append_array(_find_mesh_instances(child))
	return found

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

func _fail(message: String) -> void:
	push_error("GAMEPLAY SMOKE TEST: " + message)
	quit(1)

func _run_smoke_test() -> void:
	var save_manager := root.get_node_or_null("SaveManager")
	if save_manager == null:
		_fail("SaveManager autoload is missing.")
		return
	save_manager.create_character("CI Test", "light")

	var packed_scene := load("res://scenes/main.tscn") as PackedScene
	if packed_scene == null:
		_fail("Main scene could not be loaded.")
		return
	var world := packed_scene.instantiate() as Node3D
	root.add_child(world)
	await process_frame

	var player := world.get_node_or_null("Player") as CharacterBody3D
	if player == null:
		_fail("Player was not created.")
		return
	var camera := player.get_node_or_null("CameraPivot/Camera3D") as Camera3D
	if camera == null or not camera.current:
		_fail("Third-person camera is missing or not current.")
		return
	if world.get_node_or_null("CaveFloor") == null or world.get_node_or_null("SealedExit") == null:
		_fail("Cave floor or sealed exit is missing.")
		return
	# The visual overhaul now uses the authored humanoid GLB directly instead of
	# requiring the retired primitive-built StylizedCultivator node.
	var visual_root := player.get_node_or_null("CharacterModel")
	if visual_root == null:
		_fail("Imported humanoid rig is missing.")
		return
	var visual_meshes := _find_mesh_instances(visual_root)
	if visual_meshes.is_empty():
		_fail("Humanoid model has no visible mesh instances.")
		return
	var skeleton := _find_skeleton(visual_root)
	if skeleton == null or skeleton.find_bone("upperarm_l") < 0 or skeleton.find_bone("thigh_l") < 0:
		_fail("Humanoid skeleton is missing expected arm or leg bones.")
		return
	for frame in range(3):
		await physics_frame
	var head_id := skeleton.find_bone("Head")
	var left_thigh_id := skeleton.find_bone("thigh_l")
	# Imported armature bone origins use a converted local basis; orientation is reviewed from rendered captures.
	var min_model_y := INF
	var max_model_y := -INF
	var min_model_x := INF
	var max_model_x := -INF
	var min_model_z := INF
	var max_model_z := -INF
	for mesh_instance in visual_meshes:
		var local_bounds: AABB = mesh_instance.get_aabb()
		for corner in [
			Vector3.ZERO,
			Vector3(local_bounds.size.x, 0.0, 0.0),
			Vector3(0.0, local_bounds.size.y, 0.0),
			Vector3(0.0, 0.0, local_bounds.size.z),
			Vector3(local_bounds.size.x, local_bounds.size.y, 0.0),
			Vector3(local_bounds.size.x, 0.0, local_bounds.size.z),
			Vector3(0.0, local_bounds.size.y, local_bounds.size.z),
			local_bounds.size
		]:
			var world_corner: Vector3 = mesh_instance.global_transform * (local_bounds.position + corner)
			min_model_y = minf(min_model_y, world_corner.y)
			max_model_y = maxf(max_model_y, world_corner.y)
			min_model_x = minf(min_model_x, world_corner.x)
			max_model_x = maxf(max_model_x, world_corner.x)
			min_model_z = minf(min_model_z, world_corner.z)
			max_model_z = maxf(max_model_z, world_corner.z)
	var model_height := max_model_y - min_model_y
	if model_height < 1.0 or min_model_y < -0.35 or max_model_y > 3.0:
		_fail("Humanoid mesh is not upright/on the player: world Y bounds %.2f..%.2f." % [min_model_y, max_model_y])
		return
	var model_center := Vector3((min_model_x + max_model_x) * 0.5, (min_model_y + max_model_y) * 0.5, (min_model_z + max_model_z) * 0.5)
	if Vector2(model_center.x - player.global_position.x, model_center.z - player.global_position.z).length() > 1.0:
		_fail("Humanoid mesh is detached from the player body: center %s." % model_center)
		return
	print("HUMANOID WORLD BOUNDS: y=%.2f..%.2f height=%.2f center=%s" % [min_model_y, max_model_y, model_height, model_center])
	var left_arm_pose := skeleton.get_bone_pose_rotation(skeleton.find_bone("upperarm_l"))
	if left_arm_pose.is_equal_approx(Quaternion.IDENTITY):
		_fail("Procedural idle pose did not lower the humanoid arms.")
		return

	var target := player.global_position + Vector3(0.0, 1.0, 0.0)
	var camera_direction := -camera.global_transform.basis.z
	if camera_direction.dot(camera.global_position.direction_to(target)) < 0.8:
		_fail("Camera is not aimed toward the player.")
		return

	var camera_pivot := player.get_node("CameraPivot") as Node3D
	var previous_yaw := camera_pivot.rotation.y
	player.call("rotate_camera_from_touch", Vector2(80.0, 0.0))
	if is_equal_approx(camera_pivot.rotation.y, previous_yaw):
		_fail("Touch camera rotation did not change the camera angle.")
		return

	var start_z := player.global_position.z
	player.call("set_mobile_input", Vector2(0.0, -1.0), false, false)
	for frame in range(30):
		await physics_frame
	var left_thigh := skeleton.find_bone("thigh_l")
	var gait_pose_a := skeleton.get_bone_pose_rotation(left_thigh)
	for frame in range(8):
		await physics_frame
	var gait_pose_b := skeleton.get_bone_pose_rotation(left_thigh)
	if gait_pose_a.is_equal_approx(gait_pose_b):
		_fail("Walking did not animate the humanoid leg bones.")
		return
	player.call("set_mobile_input", Vector2.ZERO, false, false)
	if player.global_position.z >= start_z - 0.2:
		_fail("Forward mobile input did not move the player.")
		return
	if not player.is_on_floor():
		_fail("Player did not remain grounded while walking on the cave floor.")
		return

	player.call("set_mobile_input", Vector2.ZERO, true, false)
	await physics_frame
	player.call("set_mobile_input", Vector2.ZERO, false, false)
	if player.velocity.y < 0.5:
		_fail("Mobile jump input did not launch the player.")
		return

	player.global_position = Vector3(0.0, 0.15, 2.0)
	player.velocity = Vector3.ZERO
	player.call("set_mobile_input", Vector2(0.0, -1.0), false, true)
	for frame in range(30):
		await physics_frame
	player.call("set_mobile_input", Vector2.ZERO, false, false)
	if Vector2(player.velocity.x, player.velocity.z).length() < 5.0:
		_fail("Mobile sprint input did not reach sprint speed.")
		return

	# The sealed cave exit must physically stop the player.
	camera_pivot.rotation = Vector3.ZERO
	player.velocity = Vector3.ZERO
	player.global_position = Vector3(0.0, 0.15, 7.0)
	player.call("set_mobile_input", Vector2(0.0, -1.0), false, false)
	for frame in range(60):
		await physics_frame
	player.call("set_mobile_input", Vector2.ZERO, false, false)
	if player.global_position.z >= 8.1:
		_fail("Player passed through the sealed cave exit barrier.")
		return

	# Cave side walls must also block movement.
	player.velocity = Vector3.ZERO
	player.global_position = Vector3(6.0, 0.15, 0.0)
	player.call("set_mobile_input", Vector2(1.0, 0.0), false, false)
	for frame in range(60):
		await physics_frame
	player.call("set_mobile_input", Vector2.ZERO, false, false)
	if player.global_position.x >= 6.5:
		_fail("Player passed through the cave side wall.")
		return

	player.velocity = Vector3.ZERO
	player.global_position = Vector3(3.0, 0.15, -2.5)
	for frame in range(3):
		await physics_frame
	var game_ui := world.get_node_or_null("GameInterface/GameUI") as Control
	if game_ui == null:
		_fail("Game UI is missing.")
		return
	var market_button := game_ui.get("_market_button") as Button
	if market_button == null or not market_button.visible:
		_fail("Parchment market did not appear inside its interaction zone.")
		return

	player.global_position = Vector3(0.0, 0.15, 2.0)
	player.velocity = Vector3.ZERO
	for frame in range(3):
		await physics_frame
	if market_button.visible:
		_fail("Parchment market stayed visible after leaving its zone.")
		return

	game_ui.call("_toggle_meditation")
	for frame in range(75):
		await process_frame
	if float(save_manager.data.get("qi", 0.0)) <= 0.0:
		_fail("Meditation did not generate Qi.")
		return
	game_ui.call("_toggle_meditation")
	if not save_manager.purchase("Qi Pill", 100):
		_fail("Market purchase failed with sufficient spirit stones.")
		return
	var stones_after_purchase := int(save_manager.data.get("spirit_stones", 0))
	if stones_after_purchase != 400:
		_fail("Market purchase deducted an incorrect amount of spirit stones.")
		return
	save_manager.data["qi"] = 80.0
	if not save_manager.consume_item("Qi Pill"):
		_fail("Qi pill could not be consumed.")
		return
	if not is_equal_approx(float(save_manager.data.get("qi", 0.0)), 100.0):
		_fail("Qi pill did not restore Qi to its maximum.")
		return
	if not save_manager.attempt_breakthrough():
		_fail("Breakthrough failed at the required Qi threshold.")
		return
	if int(save_manager.data.get("realm_index", 0)) != 1 or float(save_manager.data.get("qi", -1.0)) != 0.0:
		_fail("Breakthrough did not advance the realm and reset Qi.")

	var saved_position := Vector3(1.25, 0.15, -3.5)
	save_manager.set_position(saved_position)
	save_manager.save_game()
	save_manager.load_game()
	if save_manager.get_position().distance_to(saved_position) > 0.01:
		_fail("Local save did not restore the player's position.")

	print("GAMEPLAY SMOKE TEST PASSED: humanoid rig, procedural idle, camera, movement, sprint, jump, exit and wall collisions, parchment, meditation, market, Qi pill, breakthrough and local save.")
	quit(0)
