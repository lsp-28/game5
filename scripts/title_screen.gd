extends Control

signal action_requested(action: String)

const TITLE_BACKGROUND := preload("res://assets/art/backgrounds/title/title_bg_macedonian_camp_1920x1080.png")
const BUTTON_TEXTURE := preload("res://assets/art/ui/menu_button_start_base_5x1.png")
const BUTTON_SIZE := Vector2(340, 70)
const HEAVY_FONT_PATH := "res://assets/fonts/SourceHanSerifSC-Heavy.otf"

var button_row: HBoxContainer
var background_rect: TextureRect
var button_font: FontFile
var title_font: FontFile


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	mouse_filter = Control.MOUSE_FILTER_STOP
	print("TitleScreen ready, size=", size, ", viewport=", get_viewport_rect().size)
	button_font = _load_font(HEAVY_FONT_PATH)
	title_font = _load_font(HEAVY_FONT_PATH)

	background_rect = TextureRect.new()
	background_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	background_rect.offset_left = 0
	background_rect.offset_top = 0
	background_rect.offset_right = 0
	background_rect.offset_bottom = 0
	add_child(background_rect)

	var title_anchor := CenterContainer.new()
	title_anchor.set_anchors_preset(Control.PRESET_FULL_RECT)
	title_anchor.offset_top = 88
	title_anchor.offset_bottom = -360
	add_child(title_anchor)

	var title_stack := VBoxContainer.new()
	title_stack.alignment = BoxContainer.ALIGNMENT_CENTER
	title_stack.add_theme_constant_override("separation", 10)
	title_anchor.add_child(title_stack)

	var title_label := Label.new()
	title_label.text = "Laurel & Throne"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if title_font != null:
		title_label.add_theme_font_override("font", title_font)
	title_label.add_theme_font_size_override("font_size", 54)
	title_label.add_theme_color_override("font_color", Color.html("#DEC98E"))
	title_label.add_theme_color_override("font_outline_color", Color.html("#2A1A10"))
	title_label.add_theme_constant_override("outline_size", 4)
	title_stack.add_child(title_label)

	var anchor := CenterContainer.new()
	anchor.set_anchors_preset(Control.PRESET_FULL_RECT)
	anchor.offset_top = 560
	anchor.offset_bottom = -40
	add_child(anchor)

	button_row = HBoxContainer.new()
	button_row.alignment = BoxContainer.ALIGNMENT_CENTER
	button_row.add_theme_constant_override("separation", 26)
	anchor.add_child(button_row)

	background_rect.texture = TITLE_BACKGROUND
	if TITLE_BACKGROUND != null:
		print("Title background loaded: ", TITLE_BACKGROUND.get_size())

	show_main_menu()


func show_main_menu() -> void:
	_rebuild_buttons([
		{"text": tr("ui.start_game"), "action": "start_menu"},
		{"text": tr("ui.settings"), "action": "settings"},
	])


func show_start_options(can_continue: bool) -> void:
	var specs: Array = []
	if can_continue:
		specs.append({"text": tr("ui.continue_game"), "action": "continue"})
	specs.append({"text": tr("ui.new_game"), "action": "new_game"})
	specs.append({"text": tr("ui.back"), "action": "back_home"})
	_rebuild_buttons(specs)


func _rebuild_buttons(specs: Array) -> void:
	for child in button_row.get_children():
		button_row.remove_child(child)
		child.queue_free()
	for spec in specs:
		var button := _make_button(str(spec.get("text", "")))
		button.disabled = bool(spec.get("disabled", false))
		if not button.disabled:
			button.pressed.connect(_on_button_pressed.bind(str(spec.get("action", ""))))
		button_row.add_child(button)


func _make_button(text_value: String) -> TextureButton:
	var button := TextureButton.new()
	button.texture_normal = BUTTON_TEXTURE
	button.texture_hover = BUTTON_TEXTURE
	button.texture_pressed = BUTTON_TEXTURE
	button.texture_disabled = BUTTON_TEXTURE
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_SCALE
	button.custom_minimum_size = BUTTON_SIZE
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	var shadow := Label.new()
	shadow.text = text_value
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shadow.set_anchors_preset(Control.PRESET_FULL_RECT)
	shadow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shadow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if button_font != null:
		shadow.add_theme_font_override("font", button_font)
	shadow.add_theme_font_size_override("font_size", 24)
	shadow.add_theme_color_override("font_color", Color.html("#6A3A24"))
	shadow.add_theme_color_override("font_outline_color", Color.html("#1A120B"))
	shadow.add_theme_constant_override("outline_size", 3)
	shadow.position += Vector2(1, 2)
	button.add_child(shadow)

	var label := Label.new()
	label.text = text_value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if button_font != null:
		label.add_theme_font_override("font", button_font)
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color.html("#D8BE7A"))
	label.add_theme_color_override("font_outline_color", Color.html("#2A1B10"))
	label.add_theme_constant_override("outline_size", 3)
	label.position += Vector2(0, -2)
	button.add_child(label)
	return button


func _load_font(path: String) -> FontFile:
	var font_resource = load(path)
	if font_resource == null:
		push_warning("Failed to load font: %s" % path)
		print("Failed to load font: ", path)
		return null
	return font_resource as FontFile


func _on_button_pressed(action: String) -> void:
	action_requested.emit(action)
