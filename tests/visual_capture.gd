extends SceneTree

func _initialize() -> void:
	call_deferred("_capture_cave")

func _fail(message: String) -> void:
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
	var game_ui := world.get_node_or_null("GameInterface/GameUI") as Control
	if game_ui == null:
		_fail("Game UI is missing.")
		return
	DirAccess.make_dir_recursive_absolute("/tmp/cultivation-visuals")
	await _save_capture("/tmp/cultivation-visuals/01-cave-main.png")
	if has_meta("failed"):
		return

	player.call("rotate_camera_from_touch", Vector2(220.0, -30.0))
	for frame in range(2):
		await process_frame
	await _save_capture("/tmp/cultivation-visuals/02-cave-rotated.png")
	if has_meta("failed"):
		return

	game_ui.call("set_near_parchment", true)
	game_ui.call("_toggle_market")
	for frame in range(2):
		await process_frame
	await _save_capture("/tmp/cultivation-visuals/03-market-panel.png")
	if has_meta("failed"):
		return

	game_ui.call("_close_market")
	game_ui.call("_toggle_inventory")
	for frame in range(2):
		await process_frame
	await _save_capture("/tmp/cultivation-visuals/04-inventory-panel.png")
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
	await _save_capture("/tmp/cultivation-visuals/05-mobile-controls.png")
	if has_meta("failed"):
		return

	print("VISUAL CAPTURE PASSED: cave, rotated camera, market, inventory and mobile controls (960x540).")
	quit(0)
