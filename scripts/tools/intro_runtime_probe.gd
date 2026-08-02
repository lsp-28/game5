extends SceneTree

const IntroSequence = preload("res://scripts/intro_sequence.gd")


func _init() -> void:
	var intro := IntroSequence.new()
	root.add_child(intro)
	await process_frame
	await process_frame

	var lines: Array[String] = []
	lines.append("page_count=%d" % int(intro.call("_page_count")))
	lines.append("current_page=%d" % int(intro.get("current_page")))
	var bg := intro.get("background_rect") as TextureRect
	if bg == null:
		lines.append("background_rect=null")
	else:
		lines.append("background_rect_size=%s" % str(bg.size))
		lines.append("background_rect_visible=%s" % str(bg.visible))
		lines.append("background_texture_null=%s" % str(bg.texture == null))
		if bg.texture != null:
			lines.append("background_texture_size=%s" % str(bg.texture.get_size()))

	var out_path := "user://intro_runtime_probe.txt"
	var file := FileAccess.open(out_path, FileAccess.WRITE)
	if file != null:
		for line in lines:
			file.store_line(line)
	print("WROTE ", out_path)
	quit()
