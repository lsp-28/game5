extends Control

signal node_selected(index: int)
signal back_requested

const MAP_TEXTURE := preload("res://assets/art/backgrounds/world_map/chapter_map_story_route_parchment_final.png")
const MAP_SIZE := Vector2(1672.0, 941.0)
const NODE_RADIUS := 28.0
const UI_FONT := preload("res://assets/fonts/simhei.ttf")
const NODE_VISIBLE_COUNT := 6

const NODE_POINTS := [
	Vector2(158, 324),
	Vector2(417, 395),
	Vector2(639, 363),
	Vector2(889, 363),
	Vector2(1102, 369),
	Vector2(1402, 369),
	Vector2(150, 707),
	Vector2(420, 755),
	Vector2(687, 754),
	Vector2(970, 760),
	Vector2(1282, 755),
	Vector2(1505, 704),
]

var current_index := 0
var visible_node_count := NODE_VISIBLE_COUNT
var map_rect := Rect2()
var highlight_time := 0.0
var node_buttons: Array[Button] = []
var background_rect: TextureRect
var back_button: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	mouse_filter = Control.MOUSE_FILTER_STOP
	print("ChapterMapView ready, size=", size, ", viewport=", get_viewport_rect().size)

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

	background_rect.texture = MAP_TEXTURE
	if MAP_TEXTURE != null:
		print("Chapter map loaded: ", MAP_TEXTURE.get_size())

	back_button = Button.new()
	back_button.text = "\u2190"
	back_button.focus_mode = Control.FOCUS_NONE
	back_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	back_button.custom_minimum_size = Vector2(56, 56)
	back_button.position = Vector2(20, 20)
	back_button.add_theme_font_override("font", UI_FONT)
	back_button.add_theme_font_size_override("font_size", 24)
	back_button.add_theme_color_override("font_color", Color.html("#D9C089"))
	back_button.add_theme_color_override("font_hover_color", Color.html("#F2DEAE"))
	back_button.add_theme_color_override("font_pressed_color", Color.html("#F2DEAE"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.18, 0.115, 0.07, 0.9)
	normal.border_color = Color(0.66, 0.49, 0.24, 1.0)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(28)
	normal.content_margin_left = 0
	normal.content_margin_right = 0
	normal.content_margin_top = 0
	normal.content_margin_bottom = 0
	back_button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.25, 0.16, 0.09, 0.96)
	back_button.add_theme_stylebox_override("hover", hover)
	back_button.add_theme_stylebox_override("pressed", hover)
	back_button.pressed.connect(_on_back_pressed)
	add_child(back_button)

	for index in range(NODE_POINTS.size()):
		var button := Button.new()
		button.flat = true
		button.text = ""
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_on_node_pressed.bind(index))
		add_child(button)
		node_buttons.append(button)

	resized.connect(_layout_nodes)
	_layout_nodes()
	set_process(true)


func set_current_index(index: int, node_count: int = NODE_VISIBLE_COUNT) -> void:
	visible_node_count = clampi(node_count, 1, NODE_POINTS.size())
	current_index = clampi(index, 0, visible_node_count - 1)
	_layout_nodes()
	queue_redraw()


func _process(delta: float) -> void:
	highlight_time += delta
	queue_redraw()


func _draw() -> void:
	for index in range(visible_node_count):
		var center := _map_to_screen(NODE_POINTS[index])
		match _node_state(index):
			"completed":
				_draw_completed_node(center)
			"current":
				_draw_current_node(center)
			_:
				_draw_locked_node(center)


func _draw_completed_node(center: Vector2) -> void:
	var radius := NODE_RADIUS * _map_scale()
	draw_circle(center, radius * 0.74, Color(0.18, 0.11, 0.06, 0.78))
	draw_arc(center, radius * 0.92, 0.0, TAU, 72, Color.html("#B88A38"), 3.0, true)
	draw_arc(center, radius * 0.60, 0.0, TAU, 72, Color.html("#4A2B16"), 2.0, true)
	var check_color := Color.html("#E5C982")
	var p1 := center + Vector2(-radius * 0.34, -radius * 0.02)
	var p2 := center + Vector2(-radius * 0.10, radius * 0.24)
	var p3 := center + Vector2(radius * 0.38, -radius * 0.28)
	draw_line(p1, p2, check_color, 4.0, true)
	draw_line(p2, p3, check_color, 4.0, true)


func _draw_current_node(center: Vector2) -> void:
	var pulse := 0.5 + 0.5 * sin(highlight_time * 4.2)
	var radius := NODE_RADIUS * _map_scale() + 7.0 + pulse * 4.0
	draw_circle(center, radius * 0.74, Color(0.40, 0.15, 0.08, 0.58))
	draw_arc(center, radius + 7.0, 0.0, TAU, 96, Color(1.0, 0.55, 0.12, 0.22 + pulse * 0.18), 12.0, true)
	draw_arc(center, radius, 0.0, TAU, 96, Color.html("#F4C45F"), 4.0, true)
	draw_arc(center, radius - 6.0, 0.0, TAU, 96, Color.html("#5A2E1C"), 2.0, true)


func _draw_locked_node(center: Vector2) -> void:
	var radius := NODE_RADIUS * _map_scale()
	draw_circle(center, radius * 0.52, Color(0.08, 0.07, 0.06, 0.68))
	draw_arc(center, radius * 0.72, 0.0, TAU, 60, Color(0.30, 0.25, 0.18, 0.56), 2.0, true)


func _layout_nodes() -> void:
	map_rect = _covered_map_rect(size)
	var scale: float = _map_scale()
	for index in range(node_buttons.size()):
		var button := node_buttons[index]
		button.visible = index < visible_node_count
		if not button.visible:
			continue
		var center := _map_to_screen(NODE_POINTS[index])
		var radius: float = NODE_RADIUS * scale
		button.position = center - Vector2(radius, radius)
		button.size = Vector2(radius * 2.0, radius * 2.0)
		button.disabled = index != current_index
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if index == current_index else Control.CURSOR_ARROW
		button.modulate = Color(1, 1, 1, 0.0)
	queue_redraw()


func _node_state(index: int) -> String:
	if index < current_index:
		return "completed"
	if index == current_index:
		return "current"
	return "locked"


func _covered_map_rect(view_size: Vector2) -> Rect2:
	var scale: float = max(view_size.x / MAP_SIZE.x, view_size.y / MAP_SIZE.y)
	var drawn_size: Vector2 = MAP_SIZE * scale
	return Rect2((view_size - drawn_size) * 0.5, drawn_size)


func _map_scale() -> float:
	return map_rect.size.x / MAP_SIZE.x if MAP_SIZE.x > 0 else 1.0


func _map_to_screen(point: Vector2) -> Vector2:
	return map_rect.position + point * _map_scale()


func _on_node_pressed(index: int) -> void:
	if index == current_index:
		node_selected.emit(index)


func _on_back_pressed() -> void:
	back_requested.emit()
