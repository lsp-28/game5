extends Control

const TITLE_BACKGROUND := preload("res://assets/art/backgrounds/title/title_bg_macedonian_camp_1920x1080.png")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var background_image := TextureRect.new()
	background_image.texture = TITLE_BACKGROUND
	background_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background_image.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background_image)
