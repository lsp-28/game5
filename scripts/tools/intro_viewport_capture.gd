extends SceneTree

const MainScene = preload("res://scenes/main.tscn")


func _init() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame

	scene.call("_start_campaign")
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw

	var viewport := root.get_viewport()
	if viewport == null:
		push_error("Viewport missing in intro_viewport_capture")
		quit()
		return
	var image := viewport.get_texture().get_image()
	var out_path := "user://intro_viewport_capture.png"
	var err := image.save_png(out_path)
	if err != OK:
		push_error("Failed to save intro viewport capture: %d" % err)
	print("INTRO_VIEWPORT_CAPTURE ", out_path)
	quit()
