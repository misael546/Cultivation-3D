extends SceneTree

func _initialize() -> void:
	call_deferred("_capture_cave")

func _fail(message: String) -> void:
	set_meta("failed", true)
	push_error("VISUAL CAPTURE: " + message)
	quit(1)

func _save_capture(path: String) -> void:
	await RenderingServer.frame_post_draw
	var capture := root.get_texture().get_image()
	if capture == null or capture.is_empty():
		_fail("Viewport image is empty: " + path)
		return
	capture.resize(960, 540, Image.INTERPOLATE_LANCZOS)
	var result := capture.save_png(path)
	if result != OK:
		_fail("Could not save PNG: %s (%s)" % [path, result])

func _assert_character_visible(path: String) -> void:
	var image := Image.load_from_file(path)
	if image == null or image.is_empty():
		_fail("Could not inspect character screenshot: " + path)
		return
	var teal_pixels := 0
	for y in range(150, min(image.get_height(), 430)):
		for x in range(380, min(image.get_width(), 580)):
			var pixel := image.get_pixel(x, y)
			if pixel.g > 0.27 and pixel.b > 0.25 and pixel.g > pixel.r * 1.35 and pixel.b > pixel.r * 1.25:
				teal_pixels += 1
	if teal_pixels < 100:
		_fail("Cultivator avatar is not visibly rendered in %s (teal pixels: %d)." % [path, teal_pixels])

func _capture_cave() -> void:
	var save_manager := root.get_node_or_null("SaveManager")
	if save_manager == null:
		_fail("SaveManager is missing.")
		return
	save_manager.create_character("Visual Test", "light")
	var packed_scene := load("res://scenes/main.tscn") as PackedScene
	if packed_scene == null:
		_fail("Main scene could not be loaded.")
		return
	var world := packed_scene.instantiate() as Node3D
	root.add_child(world)
	for frame in range(5):
		await process_frame
	var player := world.get_node_or_null("Player") as CharacterBody3D
	if player == null:
		_fail("Player is missing.")
		return
	player.global_position = Vector3(0.0, 0.15, 2.0)
	player.velocity = Vector3.ZERO
	var crystal_count := 0
	var rock_count := 0
	for visual_node in world.find_children("*", "MeshInstance3D", true, false):
		if visual_node.name.begins_with("SpiritCrystal"):
			crystal_count += 1
		elif visual_node.name.begins_with("CaveRock"):
			rock_count += 1
		elif visual_node.name.begins_with("RockDebris") and visual_node.global_position.y > 0.35:
			_fail("Cave rock debris is floating above the floor.")
			return
	if crystal_count < 18:
		_fail("Spirit crystal clusters are incomplete: %d facets found." % crystal_count)
		return
	if rock_count < 20:
		_fail("Cave rock formations are missing: %d found." % rock_count)
		return
	var game_ui := world.get_node_or_null("GameInterface/GameUI") as Control
	if game_ui == null:
		_fail("Game UI is missing.")
		return
	DirAccess.make_dir_recursive_absolute("/tmp/cultivation-visuals")
	var player_camera := player.get_node_or_null("CameraPivot/Camera3D") as Camera3D
	if player_camera == null:
		_fail("Player camera is missing.")
		return
	player_camera.current = true
	player_camera.global_position = player.global_position + Vector3(0.0, 2.4, 5.2)
	player_camera.look_at(player.global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)
	for frame in range(2):
		await process_frame
	await _save_capture("/tmp/cultivation-visuals/01-cave-main.png")
	if has_meta("failed"):
		return
	_assert_character_visible("/tmp/cultivation-visuals/01-cave-main.png")
	if has_meta("failed"):
		return

	var original_camera_position := player_camera.global_position
	var original_camera_rotation := player_camera.global_rotation
	var original_camera_fov := player_camera.fov
	player_camera.global_position = player.global_position + Vector3(0.0, 1.45, -3.2)
	player_camera.look_at(player.global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)
	player_camera.fov = 48.0
	for frame in range(2):
		await process_frame
	await _save_capture("/tmp/cultivation-visuals/02-character-closeup.png")
	if has_meta("failed"):
		return
	_assert_character_visible("/tmp/cultivation-visuals/02-character-closeup.png")
	if has_meta("failed"):
		return
	player_camera.global_position = player.global_position + Vector3(3.2, 1.35, 0.0)
	player_camera.look_at(player.global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)
	for frame in range(2):
		await process_frame
	await _save_capture("/tmp/cultivation-visuals/03-cave-rotated.png")
	if has_meta("failed"):
		return
	player_camera.global_position = original_camera_position
	player_camera.global_rotation = original_camera_rotation
	player_camera.fov = original_camera_fov

	player.call("rotate_camera_from_touch", Vector2(220.0, -30.0))
	for frame in range(2):
		await process_frame

	game_ui.call("set_near_parchment", true)
	game_ui.call("_toggle_market")
	for frame in range(2):
		await process_frame
	await _save_capture("/tmp/cultivation-visuals/04-market-panel.png")
	if has_meta("failed"):
		return

	game_ui.call("_close_market")
	game_ui.call("_toggle_inventory")
	for frame in range(2):
		await process_frame
	await _save_capture("/tmp/cultivation-visuals/05-inventory-panel.png")
	if has_meta("failed"):
		return

	game_ui.call("_close_inventory")
	var mobile_controls := world.get_node_or_null("MobileHUD/MobileControls") as Control
	if mobile_controls == null:
		_fail("Mobile controls node is missing.")
		return
	mobile_controls.visible = true
	mobile_controls.queue_redraw()
	for frame in range(2):
		await process_frame
	await _save_capture("/tmp/cultivation-visuals/06-mobile-controls.png")
	if has_meta("failed"):
		return

	print("VISUAL CAPTURE PASSED: cave rock placement, crystal clusters, character visibility, rotated camera, market, inventory and mobile controls (960x540).")
	quit(0)
