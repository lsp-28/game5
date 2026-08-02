extends Control

signal continue_requested
signal skipped

const PAGE_TEXTURE_PATHS := [
	"res://assets/art/backgrounds/intro/intro_page_3_ruins.png",
	"res://assets/art/backgrounds/intro/intro_page_2_camp.png",
	"res://assets/art/backgrounds/intro/intro_page_1_march.png",
]
const HEAVY_FONT_PATH := "res://assets/fonts/SourceHanSerifSC-Heavy.otf"
const REGULAR_FONT_PATH := "res://assets/fonts/SourceHanSerifSC-Regular.otf"
const DIALOGUE_BOX_TEXTURE_PATH := "res://assets/art/ui/dialogue/dialogue_text_box_simple.png"
const DIALOGUE_BUTTON_TEXTURE_PATH := "res://assets/art/ui/dialogue/dialogue_button_plate.png"
const PAGE_FADE_OUT_TIME := 0.18
const PAGE_FADE_IN_TIME := 0.24
const EXIT_FADE_TIME := 0.50

var background_rect: TextureRect
var vignette_rect: ColorRect
var bottom_wrap: Control
var bottom_panel: Control
var bottom_panel_texture: TextureRect
var panel_margin: MarginContainer
var content_root: VBoxContainer
var fade_rect: ColorRect
var body_label: Label
var page_label: Label
var continue_button: Button
var skip_button: Button
var divider_line: ColorRect
var heavy_font: FontFile
var regular_font: FontFile
var current_page := 0
var is_transitioning := false
var page_textures: Array[Texture2D] = []
var dialogue_box_texture: Texture2D
var dialogue_button_texture: Texture2D


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	heavy_font = _load_font(HEAVY_FONT_PATH)
	regular_font = _load_font(REGULAR_FONT_PATH)
	page_textures = _load_page_textures()
	dialogue_box_texture = _load_texture_from_file(DIALOGUE_BOX_TEXTURE_PATH)
	dialogue_button_texture = _load_texture_from_file(DIALOGUE_BUTTON_TEXTURE_PATH)
	print("IntroSequence page_textures loaded=", page_textures.size())
	_build_ui()
	reset_sequence()


func refresh_texts() -> void:
	body_label.text = tr(_page_text_key(current_page))
	page_label.text = "%d / %d" % [current_page + 1, _page_count()]
	continue_button.text = tr("ui.intro.begin_battle") if _is_last_page() else tr("ui.intro.continue")
	skip_button.text = tr("ui.intro.skip")
	if current_page >= 0 and current_page < page_textures.size():
		background_rect.texture = page_textures[current_page]
	else:
		background_rect.texture = null
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if is_transitioning:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			skipped.emit()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
			_advance_or_finish()
			get_viewport().set_input_as_handled()


func _draw() -> void:
	if current_page < 0 or current_page >= page_textures.size():
		return
	var texture: Texture2D = page_textures[current_page]
	if texture == null:
		return
	var texture_size: Vector2 = texture.get_size()
	if texture_size.x <= 0.0 or texture_size.y <= 0.0 or size.x <= 0.0 or size.y <= 0.0:
		return
	var scale: float = max(size.x / texture_size.x, size.y / texture_size.y)
	var draw_size: Vector2 = texture_size * scale
	var draw_pos: Vector2 = (size - draw_size) * 0.5
	draw_texture_rect(texture, Rect2(draw_pos, draw_size), false)


func _build_ui() -> void:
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

	vignette_rect = ColorRect.new()
	vignette_rect.color = Color(0.04, 0.03, 0.02, 0.34)
	vignette_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette_rect.offset_left = 0
	vignette_rect.offset_top = 0
	vignette_rect.offset_right = 0
	vignette_rect.offset_bottom = 0
	add_child(vignette_rect)

	var root_margin := MarginContainer.new()
	root_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 46)
	root_margin.add_theme_constant_override("margin_top", 32)
	root_margin.add_theme_constant_override("margin_right", 46)
	root_margin.add_theme_constant_override("margin_bottom", 18)
	root_margin.offset_left = 0
	root_margin.offset_top = 0
	root_margin.offset_right = 0
	root_margin.offset_bottom = 0
	add_child(root_margin)

	var root_stack := VBoxContainer.new()
	root_margin.add_child(root_stack)

	var top_spacer := Control.new()
	top_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_stack.add_child(top_spacer)

	bottom_wrap = Control.new()
	bottom_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_wrap.custom_minimum_size = Vector2(0, 300)
	root_stack.add_child(bottom_wrap)

	bottom_panel = Control.new()
	bottom_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	bottom_panel.offset_left = 0
	bottom_panel.offset_top = 0
	bottom_panel.offset_right = 0
	bottom_panel.offset_bottom = 0
	bottom_wrap.add_child(bottom_panel)

	bottom_panel_texture = TextureRect.new()
	bottom_panel_texture.name = "DialogueBoxTexture"
	bottom_panel_texture.texture = dialogue_box_texture
	bottom_panel_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bottom_panel_texture.stretch_mode = TextureRect.STRETCH_SCALE
	bottom_panel_texture.set_anchors_preset(Control.PRESET_FULL_RECT)
	bottom_panel_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_panel.add_child(bottom_panel_texture)

	panel_margin = MarginContainer.new()
	panel_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel_margin.add_theme_constant_override("margin_left", 62)
	panel_margin.add_theme_constant_override("margin_top", 42)
	panel_margin.add_theme_constant_override("margin_right", 62)
	panel_margin.add_theme_constant_override("margin_bottom", 92)
	bottom_panel.add_child(panel_margin)

	content_root = VBoxContainer.new()
	content_root.add_theme_constant_override("separation", 14)
	panel_margin.add_child(content_root)

	var header_row := HBoxContainer.new()
	header_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_root.add_child(header_row)

	var header_spacer := Control.new()
	header_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(header_spacer)

	page_label = Label.new()
	page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	page_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	page_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	if regular_font != null:
		page_label.add_theme_font_override("font", regular_font)
	page_label.add_theme_font_size_override("font_size", 16)
	page_label.add_theme_color_override("font_color", Color.html("#C4AE7E"))
	header_row.add_child(page_label)

	divider_line = ColorRect.new()
	divider_line.custom_minimum_size = Vector2(0, 1)
	divider_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	divider_line.color = Color(0.67, 0.54, 0.31, 0.55)
	content_root.add_child(divider_line)

	body_label = Label.new()
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_label.custom_minimum_size = Vector2(0, 96)
	if regular_font != null:
		body_label.add_theme_font_override("font", regular_font)
	body_label.add_theme_font_size_override("font_size", 21)
	body_label.add_theme_color_override("font_color", Color.html("#E9D9B6"))
	body_label.add_theme_color_override("font_outline_color", Color.html("#0F0B08"))
	body_label.add_theme_constant_override("outline_size", 1)
	body_label.add_theme_constant_override("line_spacing", 8)
	body_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	content_root.add_child(body_label)

	var button_row := HBoxContainer.new()
	button_row.name = "IntroButtonRow"
	button_row.anchor_left = 1.0
	button_row.anchor_top = 1.0
	button_row.anchor_right = 1.0
	button_row.anchor_bottom = 1.0
	button_row.offset_left = -552
	button_row.offset_top = -92
	button_row.offset_right = -84
	button_row.offset_bottom = -36
	button_row.alignment = BoxContainer.ALIGNMENT_END
	button_row.add_theme_constant_override("separation", 14)
	bottom_panel.add_child(button_row)

	skip_button = _make_button(false)
	skip_button.pressed.connect(func() -> void:
		if not is_transitioning:
			skipped.emit()
	)
	button_row.add_child(skip_button)

	continue_button = _make_button(true)
	continue_button.pressed.connect(func() -> void:
		_advance_or_finish()
	)
	button_row.add_child(continue_button)

	fade_rect = ColorRect.new()
	fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.offset_left = 0
	fade_rect.offset_top = 0
	fade_rect.offset_right = 0
	fade_rect.offset_bottom = 0
	add_child(fade_rect)


func _make_button(primary: bool) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(214, 56)
	button.add_theme_font_size_override("font_size", 19)
	if regular_font != null:
		button.add_theme_font_override("font", regular_font)

	var normal := _make_button_texture_style(1.0, 1.0)
	button.add_theme_stylebox_override("normal", normal)
	var hover := _make_button_texture_style(1.12 if primary else 1.06, 1.0)
	var pressed := _make_button_texture_style(0.86, 0.96)
	var disabled := _make_button_texture_style(0.55, 1.0)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.add_theme_color_override("font_color", Color.html("#F4E6BE"))
	button.add_theme_color_override("font_pressed_color", Color.html("#FFF1CC"))
	button.add_theme_color_override("font_hover_color", Color.html("#FFF1CC"))
	button.add_theme_color_override("font_disabled_color", Color.html("#88765A"))
	return button


func _make_button_texture_style(brightness: float, alpha: float) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = dialogue_button_texture
	style.modulate_color = Color(brightness, brightness, brightness, alpha)
	style.texture_margin_left = 72
	style.texture_margin_top = 30
	style.texture_margin_right = 72
	style.texture_margin_bottom = 30
	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	style.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	return style


func reset_sequence() -> void:
	current_page = 0
	is_transitioning = false
	content_root.modulate = Color(1.0, 1.0, 1.0, 1.0)
	bottom_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
	background_rect.modulate = Color(1.0, 1.0, 1.0, 1.0)
	vignette_rect.color = Color(0.04, 0.03, 0.02, 0.34)
	fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	continue_button.disabled = false
	skip_button.disabled = false
	refresh_texts()


func _advance_or_finish() -> void:
	if is_transitioning:
		return
	if current_page < _page_count() - 1:
		_transition_to_page(current_page + 1)
		return
	_finish_sequence()


func _page_count() -> int:
	return page_textures.size()


func _is_last_page() -> bool:
	return current_page >= _page_count() - 1


func _page_text_key(page_index: int) -> String:
	match page_index:
		0:
			return "ui.intro.page_1"
		1:
			return "ui.intro.page_2"
		_:
			return "ui.intro.page_3"


func _transition_to_page(next_page: int) -> void:
	is_transitioning = true
	continue_button.disabled = true
	skip_button.disabled = true
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(content_root, "modulate", Color(1.0, 1.0, 1.0, 0.0), PAGE_FADE_OUT_TIME)
	tween.parallel().tween_property(vignette_rect, "color", Color(0.02, 0.02, 0.02, 0.48), PAGE_FADE_OUT_TIME)
	tween.parallel().tween_property(background_rect, "modulate", Color(0.90, 0.88, 0.84, 1.0), PAGE_FADE_OUT_TIME)
	tween.tween_callback(func() -> void:
		current_page = next_page
		refresh_texts()
	)
	tween.tween_property(content_root, "modulate", Color(1.0, 1.0, 1.0, 1.0), PAGE_FADE_IN_TIME)
	tween.parallel().tween_property(vignette_rect, "color", Color(0.04, 0.03, 0.02, 0.34), PAGE_FADE_IN_TIME)
	tween.parallel().tween_property(background_rect, "modulate", Color(1.0, 1.0, 1.0, 1.0), PAGE_FADE_IN_TIME)
	tween.finished.connect(func() -> void:
		is_transitioning = false
		continue_button.disabled = false
		skip_button.disabled = false
	)


func _finish_sequence() -> void:
	is_transitioning = true
	continue_button.disabled = true
	skip_button.disabled = true
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(content_root, "modulate", Color(1.0, 1.0, 1.0, 0.0), PAGE_FADE_OUT_TIME)
	tween.parallel().tween_property(fade_rect, "color", Color(0.0, 0.0, 0.0, 1.0), EXIT_FADE_TIME)
	tween.finished.connect(func() -> void:
		continue_requested.emit()
	)


func _load_font(path: String) -> FontFile:
	var font_resource := load(path)
	if font_resource == null:
		push_warning("Failed to load font: %s" % path)
		return null
	return font_resource as FontFile


func _load_page_textures() -> Array[Texture2D]:
	var textures: Array[Texture2D] = []
	for path in PAGE_TEXTURE_PATHS:
		var texture := _load_texture_from_file(path)
		if texture == null:
			continue
		textures.append(texture)
		print("Intro page texture ok path=", ProjectSettings.globalize_path(path), " size=", texture.get_size())
	return textures


func _load_texture_from_file(path: String) -> Texture2D:
	var global_path := ProjectSettings.globalize_path(path)
	if not FileAccess.file_exists(global_path):
		push_warning("Texture source file missing: %s" % global_path)
		return null
	var image := Image.new()
	var err := image.load(global_path)
	if err != OK:
		push_warning("Failed to load texture: %s (err=%d)" % [global_path, err])
		return null
	return ImageTexture.create_from_image(image)
