extends Button

signal card_play_requested(index: int)

var hand_index := -1


func _ready() -> void:
	pressed.connect(_on_pressed)


func setup_card(card: Dictionary, index: int, playable: bool, reason: String, empowered: bool, copy_pending: bool) -> void:
	hand_index = index
	var lines := []
	lines.append("%s  [%d]" % [_card_name(card), int(card.get("cost", 0))])
	lines.append("%s / %s" % [_type_label(str(card.get("type", ""))), _target_label(str(card.get("target_rule", "")))])
	lines.append(_effect_text(card.get("effect", {})))
	lines.append(_card_desc(card))
	if empowered:
		lines.append(tr("card.state.empowered"))
	if copy_pending:
		lines.append(tr("card.state.copy_pending"))
	if not playable and reason != "":
		lines.append(tr("card.state.unplayable") % reason)
	text = "\n".join(lines)
	disabled = not playable
	custom_minimum_size = Vector2(176, 172)
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_apply_style(str(card.get("type", "")), playable)


func _on_pressed() -> void:
	card_play_requested.emit(hand_index)


func _effect_text(effect: Dictionary) -> String:
	var parts := []
	if effect.has("consume_supply"):
		parts.append(tr("card.effect.consume_supply") % int(effect["consume_supply"]))
	if effect.has("damage"):
		parts.append(tr("card.effect.damage") % int(effect["damage"]))
	if effect.has("all_damage"):
		parts.append(tr("card.effect.all_damage") % int(effect["all_damage"]))
	if effect.has("block"):
		parts.append(tr("card.effect.block") % int(effect["block"]))
	if effect.has("heal"):
		parts.append(tr("card.effect.heal") % int(effect["heal"]))
	if effect.has("draw"):
		parts.append(tr("card.effect.draw") % int(effect["draw"]))
	if effect.has("weak"):
		parts.append(tr("card.effect.weak") % int(effect["weak"]))
	if effect.has("ap"):
		parts.append(tr("card.effect.ap") % int(effect["ap"]))
	if effect.has("empower_next"):
		parts.append(tr("card.effect.empower_next"))
	if effect.has("copy_next"):
		parts.append(tr("card.effect.copy_next"))
	if effect.has("change_intent"):
		parts.append(tr("card.effect.change_intent"))
	return " / ".join(parts) if not parts.is_empty() else tr("card.effect.default")


func _type_label(card_type: String) -> String:
	match card_type:
		"attack":
			return tr("card.type.attack")
		"defense":
			return tr("card.type.defense")
		"support":
			return tr("card.type.support")
		"strategy":
			return tr("card.type.strategy")
		_:
			return tr("card.type.default")


func _target_label(rule: String) -> String:
	match rule:
		"selected":
			return tr("card.target.selected")
		"front":
			return tr("card.target.front")
		"lowest_hp":
			return tr("card.target.lowest_hp")
		"all":
			return tr("card.target.all")
		"self":
			return tr("card.target.self")
		_:
			return tr("card.target.auto")


func _apply_style(card_type: String, playable: bool) -> void:
	var accent := Color(0.82, 0.35, 0.27, 1.0)
	if card_type == "defense":
		accent = Color(0.32, 0.56, 0.62, 1.0)
	elif card_type == "support":
		accent = Color(0.52, 0.64, 0.36, 1.0)
	elif card_type == "strategy":
		accent = Color(0.47, 0.42, 0.68, 1.0)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.16, 0.13, 0.10, 1.0) if playable else Color(0.08, 0.08, 0.08, 1.0)
	normal.border_color = accent
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(4)
	add_theme_stylebox_override("normal", normal)
	add_theme_stylebox_override("pressed", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.22, 0.18, 0.13, 1.0)
	add_theme_stylebox_override("hover", hover)
	var disabled_style := normal.duplicate() as StyleBoxFlat
	disabled_style.bg_color = Color(0.07, 0.07, 0.07, 1.0)
	disabled_style.border_color = Color(0.25, 0.24, 0.22, 1.0)
	add_theme_stylebox_override("disabled", disabled_style)
	add_theme_font_size_override("font_size", 14)
	add_theme_color_override("font_color", Color(0.92, 0.86, 0.70, 1.0))
	add_theme_color_override("font_disabled_color", Color(0.52, 0.50, 0.45, 1.0))


func _data_text(data: Dictionary, field: String, fallback: String = "") -> String:
	var key := str(data.get("%s_key" % field, ""))
	if key != "":
		return tr(key)
	return str(data.get(field, fallback))


func _card_name(card: Dictionary) -> String:
	var value := _data_text(card, "name", tr("card.type.default"))
	if bool(card.get("upgraded", false)) and not value.ends_with(tr("card.upgrade_suffix")):
		value += tr("card.upgrade_suffix")
	return value


func _card_desc(card: Dictionary) -> String:
	var value := _data_text(card, "desc", str(card.get("flavor_text", "")))
	if bool(card.get("upgraded", false)):
		value += tr("card.upgrade_desc_suffix")
	return value
