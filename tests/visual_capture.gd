extends SceneTree

func _initialize() -> void:
	call_deferred("_capture_cave")

func _capture_cave() -> void:
	var save_manager := root.get_node_or_null("SaveManager")
	if save_manager == null:
		push_error("VISUAL CAPTURE: SaveManager is missing.")
		quit(1)
		return
	save_manager.create_character("Visual Test", "light")
	var packed_scene := load("res://scenes/main.tscn") as PackedScene
	if packed_scene == null:
		push_error("VISUAL CAPTURE: Main scene could not be loaded.")
		quit(1)
		return
	root.add_child(packed_scene.instantiate())
	for frame in range(4):
		await process_frame
	await RenderingServer.frame_post_draw
	var capture := root.get_texture().get_image()
	if capture == null or capture.is_empty():
		push_error("VISUAL CAPTURE: Viewport image is empty.")
		quit(1)
		return
	capture.resize(640, 360, Image.INTERPOLATE_LANCZOS)
	var result := capture.save_png("/tmp/cultivation-cave.png")
	if result != OK:
		push_error("VISUAL CAPTURE: Could not save PNG: %s" % result)
		quit(1)
		return
	print("VISUAL CAPTURE PASSED: /tmp/cultivation-cave.png")
	quit(0)
