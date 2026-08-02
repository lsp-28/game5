extends Button

signal enemy_selected(index: int)

var enemy_index := -1


func _ready() -> void:
	pressed.connect(_on_pressed)


func setup_enemy(enemy: Dictionary, index: int, selected: bool) -> void:
	enemy_index = index
	var hp := int(enemy.get("hp", 0))
	var max_hp := int(enemy.get("max_hp", 1))
	var intent: Dictionary = enemy.get("current_intent", {})
	var lines := []
	var enemy_name := _data_text(enemy, "name", tr("enemy.default_name"))
	lines.append("%s  %s" % [enemy_name, _rank_label(str(enemy.get("rank", "")))])
	lines.append(tr("enemy.hp_line") % [hp, max_hp, int(enemy.get("block", 0))])
	lines.append(_intent_text(intent, enemy_name))
	if int(enemy.get("weak", 0)) > 0:
		lines.append(tr("enemy.weak") % int(enemy.get("weak", 0)))
	lines.append(_data_text(enemy, "desc", str(enemy.get("flavor_text", ""))))
	text = "\n".join(lines)
	disabled = hp <= 0
	custom_minimum_size = Vector2(250, 118)
	_apply_style(selected, hp > 0)


func _on_pressed() -> void:
	enemy_selected.emit(enemy_index)


func _apply_style(selected: bool, alive: bool) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.13, 0.11, 0.10, 1.0) if alive else Color(0.06, 0.06, 0.06, 1.0)
	normal.border_color = Color(0.86, 0.68, 0.36, 1.0) if selected else Color(0.39, 0.31, 0.24, 1.0)
	normal.set_border_width_all(3 if selected else 2)
	normal.set_corner_radius_all(4)
	add_theme_stylebox_override("normal", normal)
	add_theme_stylebox_override("pressed", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.19, 0.15, 0.12, 1.0)
	add_theme_stylebox_override("hover", hover)
	var disabled_style := normal.duplicate() as StyleBoxFlat
	disabled_style.bg_color = Color(0.05, 0.05, 0.05, 1.0)
	disabled_style.border_color = Color(0.18, 0.18, 0.17, 1.0)
	add_theme_stylebox_override("disabled", disabled_style)
	add_theme_font_size_override("font_size", 15)
	add_theme_color_override("font_color", Color(0.92, 0.86, 0.70, 1.0))
	add_theme_color_override("font_disabled_color", Color(0.44, 0.42, 0.38, 1.0))


func _data_text(data: Dictionary, field: String, fallback: String = "") -> String:
	var key := str(data.get("%s_key" % field, ""))
	if key != "":
		return tr(key)
	return str(data.get(field, fallback))


func _intent_text(intent: Dictionary, enemy_name: String) -> String:
	var key := str(intent.get("text_key", ""))
	if key == "":
		return str(intent.get("text", tr("enemy.default_intent")))
	var translated := tr(key)
	if translated.find("%s") >= 0:
		return translated % enemy_name
	return translated


func _rank_label(rank: String) -> String:
	match rank:
		"minion":
			return tr("enemy.rank.minion")
		"leader":
			return tr("enemy.rank.leader")
		"elite":
			return tr("enemy.rank.elite")
		"boss":
			return tr("enemy.rank.boss")
		_:
			return rank
