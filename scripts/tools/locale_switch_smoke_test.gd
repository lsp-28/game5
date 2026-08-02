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
	assert(title_screen != null)
	var button_row: HBoxContainer = title_screen.get("button_row")
	assert(button_row.get_child_count() >= 3)
	var first_button := button_row.get_child(0) as TextureButton
	var label := first_button.get_child(1) as Label
	assert(label.text == "开始游戏")

	localization.set_locale("en")
	title_screen.call("show_main_menu")
	await process_frame

	first_button = button_row.get_child(0) as TextureButton
	label = first_button.get_child(1) as Label
	assert(label.text == "Start Game")

	print("LOCALE_SWITCH_OK")
	quit()
