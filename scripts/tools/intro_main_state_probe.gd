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

	var lines: Array[String] = []
	var intro := scene.get("intro_sequence") as Control
	if intro == null:
		lines.append("intro=null")
	else:
		lines.append("intro_visible=%s" % str(intro.visible))
		lines.append("intro_size=%s" % str(intro.size))
		lines.append("intro_position=%s" % str(intro.position))
		var bg := intro.get("background_rect") as TextureRect
		if bg == null:
			lines.append("bg=null")
		else:
			lines.append("bg_visible=%s" % str(bg.visible))
			lines.append("bg_size=%s" % str(bg.size))
			lines.append("bg_position=%s" % str(bg.position))
			lines.append("bg_texture_null=%s" % str(bg.texture == null))
			if bg.texture != null:
				lines.append("bg_texture_size=%s" % str(bg.texture.get_size()))

	var out_path := "D:/company/game/game5/logs/intro_main_state_probe.txt"
	var file := FileAccess.open(out_path, FileAccess.WRITE)
	if file != null:
		for line in lines:
			file.store_line(line)
	quit()
