extends SceneTree

const MainScene = preload("res://scenes/main.tscn")
const LocalizationManagerScript = preload("res://scripts/localization_manager.gd")


func _init() -> void:
	var localization := LocalizationManagerScript.new()
	root.add_child(localization)
	await process_frame

	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame

	var title_screen: Control = scene.get("title_screen")
	var intro_sequence: Control = scene.get("intro_sequence")
	var chapter_map_view: Control = scene.get("chapter_map_view")
	assert(title_screen != null)
	assert(intro_sequence != null)
	assert(chapter_map_view != null)
	assert(title_screen.visible)
	assert(not intro_sequence.visible)
	assert(not chapter_map_view.visible)

	scene.call("_start_campaign")
	await process_frame

	assert(not title_screen.visible)
	assert(intro_sequence.visible)
	assert(not chapter_map_view.visible)

	scene.call("_on_intro_sequence_continue")
	await process_frame

	assert(not title_screen.visible)
	assert(not intro_sequence.visible)
	assert(chapter_map_view.visible)

	print("INTRO_FLOW_SMOKE_OK")
	quit()
