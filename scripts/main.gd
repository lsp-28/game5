extends Control

const CampaignManager = preload("res://scripts/campaign_manager.gd")
const BattleManager = preload("res://scripts/battle_manager.gd")
const Events = preload("res://scripts/data/events.gd")
const Shop = preload("res://scripts/data/shop.gd")
const CardView = preload("res://scripts/card_view.gd")
const EnemyView = preload("res://scripts/enemy_view.gd")
const ChapterMapView = preload("res://scripts/chapter_map_view.gd")
const TitleScreen = preload("res://scripts/title_screen.gd")
const IntroSequence = preload("res://scripts/intro_sequence.gd")
const HEAVY_FONT_PATH := "res://assets/fonts/SourceHanSerifSC-Heavy.otf"
const REGULAR_FONT_PATH := "res://assets/fonts/SourceHanSerifSC-Regular.otf"
const DIALOGUE_BOX_TEXTURE_PATH := "res://assets/art/ui/dialogue/dialogue_text_box_simple.png"
const SETTINGS_CONFIG_PATH := "user://settings.cfg"
const SETTINGS_CONFIG_SECTION := "settings"
const AUDIO_BUS_MUSIC := "Music"
const AUDIO_BUS_SFX := "SFX"
const AUDIO_BUS_AMBIENT := "Ambient"
const SETTINGS_PARCHMENT_SIZE := Vector2i(1280, 720)
const SETTINGS_CATEGORIES := ["audio", "display", "accessibility", "language"]
const SETTINGS_RESOLUTION_CANDIDATES := ["1280x720", "1600x900", "1920x1080", "2560x1440"]
const DISPLAY_MODE_WINDOWED := "windowed"
const DISPLAY_MODE_FULLSCREEN := "fullscreen"
const DISPLAY_MODE_BORDERLESS := "borderless"
const LANGUAGE_SYSTEM := "system"
const LANGUAGE_ZH_CN := "zh_CN"
const LANGUAGE_EN := "en"
const LANGUAGE_JA := "ja"
const LANGUAGE_KO := "ko"
const LANGUAGE_ZH_TW := "zh_TW"
const OUTPUT_DEVICE_DEFAULT := "default"
const OUTPUT_DEVICE_SPEAKERS := "speakers"
const OUTPUT_DEVICE_HEADPHONES := "headphones"
const AUDIO_QUALITY_STANDARD := "standard"
const AUDIO_QUALITY_HIGH := "high"
const AUDIO_QUALITY_LOW_LATENCY := "low_latency"
const FONT_SIZE_STANDARD := "standard"
const FONT_SIZE_LARGE := "large"
const FONT_SIZE_EXTRA_LARGE := "extra_large"

var campaign
var battle
var selected_enemy_index := -1
var heavy_font: FontFile
var regular_font: FontFile
var settings_defaults: Dictionary = {}
var settings_values: Dictionary = {}
var settings_pending: Dictionary = {}
var settings_dirty := false
var current_settings_category := "audio"
var settings_category_buttons: Dictionary = {}
var settings_body_container: VBoxContainer
var settings_apply_button: Button
var settings_screen_root: Control
var settings_parchment_texture: Texture2D

var root_box: VBoxContainer
var node_label: Label
var hp_label: Label
var block_label: Label
var ap_label: Label
var supply_label: Label
var gold_label: Label
var draw_label: Label
var discard_label: Label
var enemy_container: VBoxContainer
var hand_container: HBoxContainer
var log_label: RichTextLabel
var end_turn_button: Button
var overlay_panel: PanelContainer
var overlay_content: VBoxContainer
var overlay_dialogue_texture: Texture2D
var title_screen: Control
var intro_sequence: Control
var chapter_map_view: Control
var gameplay_margin: MarginContainer


func _ready() -> void:
	randomize()
	heavy_font = _load_font(HEAVY_FONT_PATH)
	regular_font = _load_font(REGULAR_FONT_PATH)
	_initialize_settings()
	_build_layout()
	_apply_runtime_settings()
	campaign = CampaignManager.new()
	_show_start_screen()


func _build_layout() -> void:
	var base := ColorRect.new()
	base.color = Color(0.07, 0.08, 0.075, 1.0)
	base.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(base)

	title_screen = TitleScreen.new()
	title_screen.visible = false
	title_screen.action_requested.connect(_on_title_action_requested)
	add_child(title_screen)

	intro_sequence = IntroSequence.new()
	intro_sequence.visible = false
	intro_sequence.continue_requested.connect(_on_intro_sequence_continue)
	intro_sequence.skipped.connect(_on_intro_sequence_skip)
	add_child(intro_sequence)

	chapter_map_view = ChapterMapView.new()
	chapter_map_view.visible = false
	chapter_map_view.node_selected.connect(_on_chapter_map_node_selected)
	chapter_map_view.back_requested.connect(_on_chapter_map_back_requested)
	add_child(chapter_map_view)

	gameplay_margin = MarginContainer.new()
	gameplay_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	gameplay_margin.add_theme_constant_override("margin_left", 14)
	gameplay_margin.add_theme_constant_override("margin_top", 12)
	gameplay_margin.add_theme_constant_override("margin_right", 14)
	gameplay_margin.add_theme_constant_override("margin_bottom", 12)
	gameplay_margin.visible = false
	add_child(gameplay_margin)

	root_box = VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 10)
	gameplay_margin.add_child(root_box)

	var top_bar := GridContainer.new()
	top_bar.columns = 4
	top_bar.custom_minimum_size = Vector2(0, 96)
	root_box.add_child(top_bar)

	node_label = _status_label(tr("ui.node"))
	hp_label = _status_label(tr("ui.hp"))
	block_label = _status_label(tr("ui.block"))
	ap_label = _status_label(tr("ui.ap"))
	supply_label = _status_label(tr("ui.supply"))
	gold_label = _status_label(tr("ui.gold"))
	draw_label = _status_label(tr("ui.draw_pile"))
	discard_label = _status_label(tr("ui.discard_pile"))
	for label in [node_label, hp_label, block_label, ap_label, supply_label, gold_label, draw_label, discard_label]:
		top_bar.add_child(label)

	var middle := HBoxContainer.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 10)
	root_box.add_child(middle)

	var enemy_panel := PanelContainer.new()
	enemy_panel.custom_minimum_size = Vector2(545, 350)
	enemy_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_style_panel(enemy_panel, Color(0.10, 0.095, 0.08, 1.0), Color(0.45, 0.35, 0.22, 1.0))
	middle.add_child(enemy_panel)

	enemy_container = VBoxContainer.new()
	enemy_container.add_theme_constant_override("separation", 8)
	enemy_panel.add_child(enemy_container)

	var log_panel := PanelContainer.new()
	log_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_style_panel(log_panel, Color(0.08, 0.09, 0.10, 1.0), Color(0.25, 0.35, 0.39, 1.0))
	middle.add_child(log_panel)

	log_label = RichTextLabel.new()
	log_label.fit_content = false
	log_label.scroll_following = true
	log_label.add_theme_font_size_override("normal_font_size", 17)
	log_label.add_theme_color_override("default_color", Color(0.88, 0.83, 0.68, 1.0))
	log_panel.add_child(log_label)

	var hand_panel := PanelContainer.new()
	hand_panel.custom_minimum_size = Vector2(0, 224)
	_style_panel(hand_panel, Color(0.105, 0.095, 0.085, 1.0), Color(0.45, 0.34, 0.22, 1.0))
	root_box.add_child(hand_panel)

	var hand_scroll := ScrollContainer.new()
	hand_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	hand_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hand_panel.add_child(hand_scroll)

	hand_container = HBoxContainer.new()
	hand_container.add_theme_constant_override("separation", 8)
	hand_scroll.add_child(hand_container)

	var bottom_bar := HBoxContainer.new()
	bottom_bar.custom_minimum_size = Vector2(0, 44)
	bottom_bar.add_theme_constant_override("separation", 10)
	root_box.add_child(bottom_bar)

	end_turn_button = _button(tr("ui.end_turn"))
	end_turn_button.pressed.connect(_on_end_turn_pressed)
	bottom_bar.add_child(end_turn_button)

	var restart_button := _button(tr("ui.restart"))
	restart_button.pressed.connect(_show_start_screen)
	bottom_bar.add_child(restart_button)

	var hint_label := _plain_label(tr("ui.select_enemy_hint"), 16)
	hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_bar.add_child(hint_label)

	overlay_panel = PanelContainer.new()
	overlay_panel.name = "OverlayPanel"
	overlay_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_panel.visible = false
	add_child(overlay_panel)

	overlay_content = VBoxContainer.new()
	overlay_content.name = "OverlayContent"
	overlay_content.alignment = BoxContainer.ALIGNMENT_CENTER
	overlay_content.add_theme_constant_override("separation", 12)
	overlay_panel.add_child(overlay_content)


func _show_start_screen() -> void:
	battle = null
	selected_enemy_index = -1
	_clear_settings_screen()
	gameplay_margin.visible = false
	root_box.visible = false
	title_screen.visible = true
	intro_sequence.visible = false
	chapter_map_view.visible = false
	overlay_panel.visible = false
	print("UI state -> start_screen")
	_clear_children(enemy_container)
	_clear_children(hand_container)
	log_label.text = ""
	_update_status()
	title_screen.call("show_main_menu")


func _show_game_start_options() -> void:
	_clear_settings_screen()
	gameplay_margin.visible = false
	root_box.visible = false
	title_screen.visible = true
	intro_sequence.visible = false
	chapter_map_view.visible = false
	overlay_panel.visible = false
	print("UI state -> start_options, can_continue=", _has_continue_game())
	title_screen.call("show_start_options", _has_continue_game())


func _show_settings() -> void:
	settings_pending = settings_values.duplicate(true)
	settings_dirty = false
	gameplay_margin.visible = false
	root_box.visible = false
	title_screen.visible = false
	chapter_map_view.visible = false
	overlay_panel.visible = false
	overlay_content.visible = false
	_clear_children(overlay_content)
	_clear_settings_screen()

	settings_screen_root = Control.new()
	settings_screen_root.name = "SettingsRoot"
	settings_screen_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	settings_screen_root.theme = _build_settings_theme()
	add_child(settings_screen_root)

	var background_layer := Control.new()
	background_layer.name = "BackgroundLayer"
	background_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	background_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	settings_screen_root.add_child(background_layer)

	var background_fill := ColorRect.new()
	background_fill.name = "BackgroundFill"
	background_fill.color = Color(0.035, 0.028, 0.022, 1.0)
	background_fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	background_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background_layer.add_child(background_fill)

	var main_panel_layer := Control.new()
	main_panel_layer.name = "MainPanelLayer"
	main_panel_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	settings_screen_root.add_child(main_panel_layer)

	var central_main_panel := Control.new()
	central_main_panel.name = "CentralMainPanel"
	central_main_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	central_main_panel.offset_left = 96
	central_main_panel.offset_top = 54
	central_main_panel.offset_right = -96
	central_main_panel.offset_bottom = -42
	main_panel_layer.add_child(central_main_panel)

	var parchment_panel := TextureRect.new()
	parchment_panel.name = "ParchmentPanel"
	parchment_panel.texture = _get_settings_parchment_texture()
	parchment_panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	parchment_panel.stretch_mode = TextureRect.STRETCH_SCALE
	parchment_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	parchment_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	central_main_panel.add_child(parchment_panel)

	var layout_root := Control.new()
	layout_root.name = "LayoutRoot"
	layout_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	central_main_panel.add_child(layout_root)

	var title_layer := Control.new()
	title_layer.name = "TitleLayer"
	title_layer.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title_layer.offset_left = 0
	title_layer.offset_top = 22
	title_layer.offset_right = 0
	title_layer.offset_bottom = 104
	layout_root.add_child(title_layer)

	var title_label := Label.new()
	title_label.name = "TitleLabel"
	title_label.text = tr("ui.settings")
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	if heavy_font != null:
		title_label.add_theme_font_override("font", heavy_font)
	title_label.add_theme_font_size_override("font_size", _scaled_font_size(44))
	title_label.add_theme_color_override("font_color", Color.html("#E5C982"))
	title_label.add_theme_color_override("font_outline_color", Color.html("#24180F"))
	title_label.add_theme_constant_override("outline_size", 3)
	title_layer.add_child(title_label)

	var content_row := Control.new()
	content_row.name = "ContentRow"
	content_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	content_row.offset_left = 0
	content_row.offset_top = 122
	content_row.offset_right = 0
	content_row.offset_bottom = -104
	layout_root.add_child(content_row)

	var category_button_area := VBoxContainer.new()
	category_button_area.name = "CategoryButtonArea"
	category_button_area.add_theme_constant_override("separation", 16)
	category_button_area.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	category_button_area.offset_left = 36
	category_button_area.offset_top = 36
	category_button_area.offset_right = 246
	category_button_area.offset_bottom = -36
	content_row.add_child(category_button_area)

	settings_category_buttons.clear()
	settings_apply_button = null

	for category in SETTINGS_CATEGORIES:
		var category_button := Button.new()
		category_button.name = "CategoryButton_%s" % category
		category_button.text = _settings_category_title(category)
		category_button.toggle_mode = true
		category_button.button_pressed = category == current_settings_category
		category_button.custom_minimum_size = Vector2(210, 58)
		category_button.pressed.connect(_on_settings_category_selected.bind(category))
		category_button_area.add_child(category_button)
		settings_category_buttons[category] = category_button

	var settings_content_area := Control.new()
	settings_content_area.name = "SettingsContentArea"
	settings_content_area.set_anchors_preset(Control.PRESET_FULL_RECT)
	settings_content_area.offset_left = 314
	settings_content_area.offset_top = 22
	settings_content_area.offset_right = -40
	settings_content_area.offset_bottom = -28
	content_row.add_child(settings_content_area)

	var settings_scroll_container := ScrollContainer.new()
	settings_scroll_container.name = "SettingsScrollContainer"
	settings_scroll_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	settings_scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	settings_scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	settings_scroll_container.follow_focus = true
	settings_content_area.add_child(settings_scroll_container)

	settings_body_container = VBoxContainer.new()
	settings_body_container.name = "AudioSettingsContent"
	settings_body_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_body_container.add_theme_constant_override("separation", 8)
	settings_scroll_container.add_child(settings_body_container)

	_on_settings_category_selected(current_settings_category)

	var bottom_button_area := HBoxContainer.new()
	bottom_button_area.name = "BottomButtonArea"
	bottom_button_area.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom_button_area.add_theme_constant_override("separation", 72)
	bottom_button_area.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_button_area.offset_left = 210
	bottom_button_area.offset_top = -86
	bottom_button_area.offset_right = -210
	bottom_button_area.offset_bottom = -28
	layout_root.add_child(bottom_button_area)

	for spec in [
		{"name": "ApplyButton", "text_key": "ui.settings.apply"},
		{"name": "ResetButton", "text_key": "ui.settings.reset_defaults"},
		{"name": "BackButton", "text_key": "ui.back"}
	]:
		var bottom_button := Button.new()
		bottom_button.name = str(spec["name"])
		bottom_button.text = tr(str(spec["text_key"]))
		bottom_button.custom_minimum_size = Vector2(160, 50)
		if str(spec["name"]) == "ApplyButton":
			settings_apply_button = bottom_button
			bottom_button.pressed.connect(_apply_settings)
		elif str(spec["name"]) == "ResetButton":
			bottom_button.pressed.connect(_reset_current_settings_category)
		elif str(spec["name"]) == "BackButton":
			bottom_button.pressed.connect(_request_settings_back)
		bottom_button_area.add_child(bottom_button)
	_update_settings_apply_state()


func _has_continue_game() -> bool:
	return campaign != null and not campaign.state.is_empty() and str(campaign.current_node().get("type", "")) != "victory"


func _continue_campaign() -> void:
	if not _has_continue_game():
		print("Continue requested without active progress")
		_show_game_start_options()
		return
	print("Continue campaign -> chapter_map")
	_show_chapter_map()


func _start_campaign() -> void:
	campaign.start_new()
	print("Start new campaign -> intro_sequence")
	_show_intro_sequence()


func _show_intro_sequence() -> void:
	_clear_settings_screen()
	gameplay_margin.visible = false
	root_box.visible = false
	title_screen.visible = false
	intro_sequence.visible = true
	chapter_map_view.visible = false
	overlay_panel.visible = false
	if intro_sequence.has_method("reset_sequence"):
		intro_sequence.call("reset_sequence")
	if intro_sequence.has_method("refresh_texts"):
		intro_sequence.call("refresh_texts")
	print("UI state -> intro_sequence")


func _on_intro_sequence_continue() -> void:
	print("Intro sequence continue -> chapter_map")
	_show_chapter_map()


func _on_intro_sequence_skip() -> void:
	print("Intro sequence skipped -> chapter_map")
	_show_chapter_map()


func _enter_current_node() -> void:
	gameplay_margin.visible = true
	root_box.visible = true
	title_screen.visible = false
	intro_sequence.visible = false
	chapter_map_view.visible = false
	var node: Dictionary = campaign.current_node()
	print("Enter current node -> ", node.get("id", "unknown"), " / ", node.get("type", "unknown"))
	_update_status()
	match str(node.get("type", "")):
		"battle":
			_start_battle(node)
		"event":
			_show_event_node(node)
		"shop":
			_show_shop_node(node)
		_:
			_show_campaign_victory()


func _start_battle(node: Dictionary) -> void:
	overlay_panel.visible = false
	battle = BattleManager.new()
	battle.setup(str(node.get("battle_id", "")), campaign.state)
	campaign.consume_next_battle_flags()
	selected_enemy_index = battle.first_alive_enemy_index()
	_update_battle_ui()


func _update_battle_ui() -> void:
	if battle == null:
		_update_status()
		return
	if not battle.is_enemy_alive(selected_enemy_index):
		selected_enemy_index = battle.first_alive_enemy_index()
	_update_status()
	_clear_children(enemy_container)
	for index in range(battle.enemies.size()):
		var view = EnemyView.new()
		view.setup_enemy(battle.enemies[index], index, index == selected_enemy_index)
		view.enemy_selected.connect(_on_enemy_selected)
		enemy_container.add_child(view)
	_clear_children(hand_container)
	for index in range(battle.hand.size()):
		var card: Dictionary = battle.get_card(battle.hand[index])
		var check: Dictionary = battle.can_play_card(index, selected_enemy_index)
		var view = CardView.new()
		view.setup_card(card, index, bool(check["ok"]), str(check["reason"]), battle.next_card_bonus > 0, battle.duplicate_next)
		view.card_play_requested.connect(_on_card_play_requested)
		hand_container.add_child(view)
	log_label.text = battle.log_text()
	end_turn_button.disabled = battle.battle_over


func _update_status() -> void:
	if campaign == null or campaign.state.is_empty():
		node_label.text = "%s：%s" % [tr("ui.node"), tr("ui.not_started")]
		hp_label.text = "%s：-" % tr("ui.hp")
		block_label.text = "%s：-" % tr("ui.block")
		ap_label.text = "%s：-" % tr("ui.ap")
		supply_label.text = "%s：-" % tr("ui.supply")
		gold_label.text = "%s：-" % tr("ui.gold")
		draw_label.text = "%s：-" % tr("ui.draw_pile")
		discard_label.text = "%s：-" % tr("ui.discard_pile")
		return
	node_label.text = "%s：%s" % [tr("ui.node"), campaign.current_node_title()]
	supply_label.text = "%s：%d" % [tr("ui.supply"), int(campaign.state.get("supply", 0) if battle == null else battle.supply)]
	gold_label.text = "%s：%d" % [tr("ui.gold"), int(campaign.state.get("gold", 0))]
	if battle == null:
		hp_label.text = "%s：%s" % [tr("ui.hp"), tr("ui.pre_battle_hp")]
		block_label.text = "%s：-" % tr("ui.block")
		ap_label.text = "%s：-" % tr("ui.ap")
		draw_label.text = "%s：-" % tr("ui.draw_pile")
		discard_label.text = "%s：-" % tr("ui.discard_pile")
	else:
		hp_label.text = "%s：%d/100" % [tr("ui.hp"), battle.player_hp]
		block_label.text = "%s：%d" % [tr("ui.block"), battle.player_block]
		ap_label.text = "%s：%d/10" % [tr("ui.ap"), battle.action_points]
		draw_label.text = "%s：%d" % [tr("ui.draw_pile"), battle.draw_pile.size()]
		discard_label.text = "%s：%d" % [tr("ui.discard_pile"), battle.discard_pile.size()]


func _on_enemy_selected(index: int) -> void:
	selected_enemy_index = index
	_update_battle_ui()


func _on_card_play_requested(index: int) -> void:
	if battle == null:
		return
	battle.play_card(index, selected_enemy_index)
	_handle_battle_state()


func _on_end_turn_pressed() -> void:
	if battle == null:
		return
	battle.end_turn()
	_handle_battle_state()


func _handle_battle_state() -> void:
	if battle.winner == "player":
		_update_battle_ui()
		_show_battle_victory()
	elif battle.winner == "enemy":
		_update_battle_ui()
		_show_campaign_defeat()
	else:
		_update_battle_ui()


func _show_battle_victory() -> void:
	var remaining: int = int(battle.player_hp)
	_show_overlay(tr("ui.battle_victory"), "%s：%d\n%s" % [tr("ui.remaining_hp"), remaining, campaign.preview_battle_carryover(remaining)], [
		{"text": tr("ui.continue_march"), "callable": Callable(self, "_continue_after_battle")}
	])


func _continue_after_battle() -> void:
	campaign.state["supply"] = battle.supply
	campaign.apply_battle_carryover(battle.player_hp)
	battle = null
	campaign.advance()
	_show_chapter_map()


func _show_event_node(node: Dictionary) -> void:
	battle = null
	var event: Dictionary = Events.event_pool().get(str(node.get("event_id", "")), {})
	var body := "%s\n\n%s\n\n%s" % [_data_text(event, "description"), str(campaign.last_notice), tr("ui.choose_result")]
	var buttons: Array = []
	var options: Array = event.get("options", [])
	for index in range(options.size()):
		var option: Dictionary = options[index]
		buttons.append({"text": "%s\n%s" % [_data_text(option, "name"), _data_text(option, "text")], "callable": Callable(self, "_on_event_choice").bind(str(event.get("id", "")), index)})
	_show_overlay(_data_text(event, "name", "事件"), body, buttons)


func _on_event_choice(event_id: String, option_index: int) -> void:
	var event: Dictionary = Events.event_pool().get(event_id, {})
	var options: Array = event.get("options", [])
	if option_index >= 0 and option_index < options.size():
		var option: Dictionary = options[option_index]
		campaign.apply_effect(option.get("effect", {}))
	campaign.advance()
	_show_chapter_map()


func _show_shop_node(_node: Dictionary) -> void:
	battle = null
	var shop: Dictionary = Shop.shop_data()
	var body := "%s\n\n%s：%d    %s：%d    %s：%d %s\n%s" % [_data_text(shop, "description"), tr("ui.gold"), int(campaign.state.get("gold", 0)), tr("ui.supply"), int(campaign.state.get("supply", 0)), tr("ui.deck_count"), campaign.state["deck"].size(), tr("ui.cards_unit"), str(campaign.last_notice)]
	var buttons: Array = []
	for offer in shop.get("cards", []):
		var item: Dictionary = offer
		var cost := int(item.get("cost", 0))
		var label := _data_text(item, "label")
		buttons.append({"text": "%s  %d %s" % [label, cost, tr("ui.shop_gold_cost")], "disabled": int(campaign.state.get("gold", 0)) < cost, "callable": Callable(self, "_on_buy_card").bind(str(item.get("card_id", "")), cost)})
	for service in shop.get("services", []):
		var svc: Dictionary = service
		var cost := int(svc.get("cost", 0))
		var disabled := int(campaign.state.get("gold", 0)) < cost
		if str(svc.get("id", "")) == "upgrade":
			disabled = disabled or not campaign.has_upgradeable_card()
		buttons.append({"text": "%s  %d %s\n%s" % [_data_text(svc, "name"), cost, tr("ui.shop_gold_cost"), _data_text(svc, "text")], "disabled": disabled, "callable": Callable(self, "_on_shop_service").bind(str(svc.get("id", "")), cost)})
	buttons.append({"text": tr("ui.leave_camp"), "callable": Callable(self, "_leave_shop")})
	_show_overlay(_data_text(shop, "name", "商店"), body, buttons)


func _on_buy_card(card_id: String, cost: int) -> void:
	campaign.buy_card(card_id, cost)
	_show_shop_node(campaign.current_node())


func _on_shop_service(service_id: String, cost: int) -> void:
	match service_id:
		"upgrade":
			campaign.upgrade_first_card(cost)
		"supply":
			campaign.buy_supply(cost)
		"recover":
			campaign.recover(cost)
	_show_shop_node(campaign.current_node())


func _leave_shop() -> void:
	campaign.advance()
	_show_chapter_map()


func _show_chapter_map() -> void:
	_clear_settings_screen()
	if str(campaign.current_node().get("type", "")) == "victory":
		_enter_current_node()
		return
	gameplay_margin.visible = false
	root_box.visible = false
	title_screen.visible = false
	intro_sequence.visible = false
	chapter_map_view.visible = true
	overlay_panel.visible = false
	print("UI state -> chapter_map, index=", int(campaign.current_index))
	if chapter_map_view.has_method("set_current_index"):
		chapter_map_view.call("set_current_index", int(campaign.current_index), campaign.nodes.size())
	_update_status()


func _on_chapter_map_node_selected(_index: int) -> void:
	_show_node_preview()


func _on_chapter_map_back_requested() -> void:
	_show_game_start_options()


func _show_node_preview() -> void:
	var node: Dictionary = campaign.current_node()
	var node_title := _data_text(node, "name", tr("ui.node"))
	var node_type := _node_type_label(str(node.get("type", "")), str(node.get("battle_kind", "")))
	var body_parts := [node_type]
	var summary := ""
	if campaign != null and campaign.has_method("current_node_preview"):
		summary = str(campaign.call("current_node_preview"))
	if not summary.strip_edges().is_empty():
		body_parts.append(summary)
	var notice := str(campaign.last_notice)
	if not notice.strip_edges().is_empty():
		body_parts.append(notice)
	_show_overlay(node_title, "\n\n".join(body_parts), [
		{"text": tr("ui.continue_march"), "callable": Callable(self, "_enter_current_node")},
		{"text": tr("ui.back"), "callable": Callable(self, "_show_chapter_map")}
	])


func _node_type_label(node_type: String, battle_kind: String = "") -> String:
	match node_type:
		"battle":
			match battle_kind:
				"elite":
					return tr("campaign.preview.type.elite")
				"boss":
					return tr("campaign.preview.type.boss")
				_:
					return tr("campaign.preview.type.battle")
		"event":
			return tr("campaign.preview.type.event")
		"shop":
			return tr("campaign.preview.type.shop")
		"victory":
			return tr("campaign.preview.type.victory")
		_:
			return tr("ui.node")


func _on_title_action_requested(action: String) -> void:
	print("Title action -> ", action)
	match action:
		"start_menu":
			_show_game_start_options()
		"settings":
			_show_settings()
		"continue":
			_continue_campaign()
		"new_game":
			_start_campaign()
		"back_home":
			_show_start_screen()


func _change_locale(locale: String) -> void:
	var localization_manager := get_node_or_null("/root/LocalizationManager")
	if localization_manager != null and localization_manager.has_method("set_locale"):
		localization_manager.call("set_locale", locale)
	else:
		TranslationServer.set_locale(locale)
	_refresh_visible_ui_after_locale_change()


func _refresh_visible_ui_after_locale_change() -> void:
	_update_status()
	if title_screen.visible:
		title_screen.call("show_main_menu")
	if intro_sequence.visible and intro_sequence.has_method("refresh_texts"):
		intro_sequence.call("refresh_texts")
	if battle != null and gameplay_margin.visible:
		_update_battle_ui()
	if chapter_map_view.visible:
		chapter_map_view.queue_redraw()
	if overlay_panel.visible:
		_show_settings()


func _initialize_settings() -> void:
	settings_defaults = {
		"master_volume": 80,
		"music_volume": 70,
		"sfx_volume": 80,
		"ambient_volume": 70,
		"mute": false,
		"subtitles": true,
		"dialogue_voice": true,
		"output_device": OUTPUT_DEVICE_DEFAULT,
		"audio_quality": AUDIO_QUALITY_STANDARD,
		"display_mode": DISPLAY_MODE_WINDOWED,
		"resolution": "%dx%d" % [int(get_viewport_rect().size.x), int(get_viewport_rect().size.y)],
		"vsync": true,
		"brightness": 50,
		"screen_shake": true,
		"font_size": FONT_SIZE_STANDARD,
		"colorblind": false,
		"high_contrast_text": false,
		"reduced_motion": false,
		"hover_tooltips": true,
		"language": LANGUAGE_SYSTEM
	}
	settings_values = settings_defaults.duplicate(true)
	_load_settings_config()
	_normalize_settings_dictionary(settings_values)
	settings_pending = settings_values.duplicate(true)


func _load_settings_config() -> void:
	var config := ConfigFile.new()
	var err := config.load(SETTINGS_CONFIG_PATH)
	if err == ERR_FILE_NOT_FOUND:
		return
	if err != OK:
		push_warning("Failed to load settings config: %s (err=%d)" % [SETTINGS_CONFIG_PATH, err])
		return

	for key in settings_defaults.keys():
		if config.has_section_key(SETTINGS_CONFIG_SECTION, key):
			var loaded_value = config.get_value(SETTINGS_CONFIG_SECTION, key, settings_defaults[key])
			settings_values[key] = _coerce_setting_value(loaded_value, settings_defaults[key])
	_normalize_settings_dictionary(settings_values)


func _save_settings_config() -> void:
	var config := ConfigFile.new()
	for key in settings_defaults.keys():
		config.set_value(SETTINGS_CONFIG_SECTION, key, settings_values.get(key, settings_defaults[key]))
	var err := config.save(SETTINGS_CONFIG_PATH)
	if err != OK:
		push_warning("Failed to save settings config: %s (err=%d)" % [SETTINGS_CONFIG_PATH, err])


func _coerce_setting_value(value, default_value):
	match typeof(default_value):
		TYPE_BOOL:
			return bool(value)
		TYPE_INT:
			return int(value)
		TYPE_FLOAT:
			return float(value)
		TYPE_STRING:
			return str(value)
		_:
			return value


func _normalize_settings_dictionary(values: Dictionary) -> void:
	values["display_mode"] = _normalize_display_mode(str(values.get("display_mode", settings_defaults.get("display_mode", DISPLAY_MODE_WINDOWED))))
	values["language"] = _normalize_language(str(values.get("language", settings_defaults.get("language", LANGUAGE_SYSTEM))))
	values["output_device"] = _normalize_output_device(str(values.get("output_device", settings_defaults.get("output_device", OUTPUT_DEVICE_DEFAULT))))
	values["audio_quality"] = _normalize_audio_quality(str(values.get("audio_quality", settings_defaults.get("audio_quality", AUDIO_QUALITY_STANDARD))))
	values["font_size"] = _normalize_font_size(str(values.get("font_size", settings_defaults.get("font_size", FONT_SIZE_STANDARD))))
	values["resolution"] = _validated_resolution_text(str(values.get("resolution", settings_defaults.get("resolution", ""))))


func _normalize_display_mode(value: String) -> String:
	match value:
		DISPLAY_MODE_WINDOWED, "窗口":
			return DISPLAY_MODE_WINDOWED
		DISPLAY_MODE_FULLSCREEN, "全屏":
			return DISPLAY_MODE_FULLSCREEN
		DISPLAY_MODE_BORDERLESS, "无边框窗口":
			return DISPLAY_MODE_BORDERLESS
		_:
			return DISPLAY_MODE_WINDOWED


func _normalize_language(value: String) -> String:
	match value:
		LANGUAGE_SYSTEM, "跟随系统":
			return LANGUAGE_SYSTEM
		LANGUAGE_ZH_CN, "简体中文":
			return LANGUAGE_ZH_CN
		LANGUAGE_EN, "English":
			return LANGUAGE_EN
		LANGUAGE_JA, "日本語":
			return LANGUAGE_JA
		LANGUAGE_KO, "한국어":
			return LANGUAGE_KO
		LANGUAGE_ZH_TW, "繁體中文":
			return LANGUAGE_ZH_TW
		_:
			return LANGUAGE_SYSTEM


func _normalize_output_device(value: String) -> String:
	match value:
		OUTPUT_DEVICE_DEFAULT, "默认设备":
			return OUTPUT_DEVICE_DEFAULT
		OUTPUT_DEVICE_SPEAKERS, "扬声器":
			return OUTPUT_DEVICE_SPEAKERS
		OUTPUT_DEVICE_HEADPHONES, "耳机":
			return OUTPUT_DEVICE_HEADPHONES
		_:
			return OUTPUT_DEVICE_DEFAULT


func _normalize_audio_quality(value: String) -> String:
	match value:
		AUDIO_QUALITY_STANDARD, "标准":
			return AUDIO_QUALITY_STANDARD
		AUDIO_QUALITY_HIGH, "高":
			return AUDIO_QUALITY_HIGH
		AUDIO_QUALITY_LOW_LATENCY, "低延迟":
			return AUDIO_QUALITY_LOW_LATENCY
		_:
			return AUDIO_QUALITY_STANDARD


func _normalize_font_size(value: String) -> String:
	match value:
		FONT_SIZE_STANDARD, "标准":
			return FONT_SIZE_STANDARD
		FONT_SIZE_LARGE, "大":
			return FONT_SIZE_LARGE
		FONT_SIZE_EXTRA_LARGE, "特大":
			return FONT_SIZE_EXTRA_LARGE
		_:
			return FONT_SIZE_STANDARD


func _settings_category_title(category: String) -> String:
	match category:
		"audio":
			return tr("ui.settings.category.audio")
		"display":
			return tr("ui.settings.category.display")
		"accessibility":
			return tr("ui.settings.category.accessibility")
		"language":
			return tr("ui.settings.category.language")
		_:
			return category


func _settings_control_row(row_name: String, label_text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = row_name
	row.custom_minimum_size = Vector2(0, 38)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 18)
	settings_body_container.add_child(row)

	var label := Label.new()
	label.name = "Label"
	label.text = label_text
	label.custom_minimum_size = Vector2(150, 0)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	return row


func _add_settings_slider_control(row_name: String, label_text: String, key: String) -> void:
	var row := _settings_control_row(row_name, label_text)
	var slider := HSlider.new()
	slider.name = "Slider"
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.value = int(settings_pending.get(key, settings_defaults.get(key, 0)))
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(slider)

	var value_label := Label.new()
	value_label.name = "ValueLabel"
	value_label.text = "%d%%" % int(slider.value)
	value_label.custom_minimum_size = Vector2(56, 0)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(value_label)
	slider.value_changed.connect(func(value: float) -> void:
		settings_pending[key] = int(value)
		value_label.text = "%d%%" % int(value)
		_mark_settings_dirty()
	)
	slider.drag_started.connect(func() -> void:
		slider.modulate = Color(1.18, 1.06, 0.82, 1.0)
	)
	slider.drag_ended.connect(func(_value_changed: bool) -> void:
		slider.modulate = Color.WHITE
	)


func _add_settings_toggle_control(row_name: String, label_text: String, key: String) -> void:
	var row := _settings_control_row(row_name, label_text)
	var spacer := Control.new()
	spacer.name = "Spacer"
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)

	var toggle := CheckButton.new()
	toggle.name = "Toggle"
	toggle.button_pressed = bool(settings_pending.get(key, settings_defaults.get(key, false)))
	toggle.toggled.connect(func(enabled: bool) -> void:
		settings_pending[key] = enabled
		_mark_settings_dirty()
	)
	row.add_child(toggle)


func _add_settings_option_control(row_name: String, label_text: String, key: String, options: Array) -> void:
	var row := _settings_control_row(row_name, label_text)
	var option_button := OptionButton.new()
	option_button.name = "OptionButton"
	option_button.custom_minimum_size = Vector2(260, 34)
	option_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for option in options:
		var item_index := option_button.item_count
		option_button.add_item(_settings_option_text(option))
		option_button.set_item_metadata(item_index, _settings_option_value(option))
	var popup := option_button.get_popup()
	popup.name = "DropdownPopup"
	popup.add_theme_stylebox_override("panel", _flat_settings_stylebox(Color.html("#3A2110"), Color.html("#B88A38"), 2, 3))
	popup.add_theme_color_override("font_color", Color.html("#E5C982"))
	popup.add_theme_color_override("font_hover_color", Color.html("#FFF0B8"))
	popup.add_theme_stylebox_override("hover", _flat_settings_stylebox(Color.html("#6B2113"), Color.html("#E0B857"), 1, 2))
	var current_value := str(settings_pending.get(key, settings_defaults.get(key, "")))
	var selected_index := 0
	for index in range(option_button.item_count):
		if str(option_button.get_item_metadata(index)) == current_value:
			selected_index = index
			break
	option_button.selected = selected_index
	if key == "resolution" and str(settings_pending.get("display_mode", settings_defaults.get("display_mode", DISPLAY_MODE_WINDOWED))) == DISPLAY_MODE_FULLSCREEN:
		option_button.disabled = true
	option_button.item_selected.connect(func(index: int) -> void:
		settings_pending[key] = str(option_button.get_item_metadata(index))
		_mark_settings_dirty()
		if key == "display_mode" and current_settings_category == "display":
			_refresh_current_settings_page()
	)
	row.add_child(option_button)


func _settings_option_text(option) -> String:
	if option is Dictionary:
		var text_key := str(option.get("text_key", ""))
		if text_key != "":
			return tr(text_key)
		return str(option.get("text", option.get("value", "")))
	return str(option)


func _settings_option_value(option) -> String:
	if option is Dictionary:
		return str(option.get("value", option.get("text", "")))
	return str(option)


func _build_settings_page(category: String) -> void:
	if settings_body_container == null:
		return
	_clear_children(settings_body_container)
	settings_body_container.name = "%sSettingsContent" % category.capitalize()
	match category:
		"audio":
			_add_settings_slider_control("MasterVolumeRow", tr("ui.settings.master_volume"), "master_volume")
			_add_settings_slider_control("MusicVolumeRow", tr("ui.settings.music_volume"), "music_volume")
			_add_settings_slider_control("SfxVolumeRow", tr("ui.settings.sfx_volume"), "sfx_volume")
			_add_settings_slider_control("AmbientVolumeRow", tr("ui.settings.ambient_volume"), "ambient_volume")
			_add_settings_toggle_control("MuteModeRow", tr("ui.settings.mute"), "mute")
			_add_settings_toggle_control("SubtitlesRow", tr("ui.settings.subtitles"), "subtitles")
			_add_settings_toggle_control("DialogueVoiceRow", tr("ui.settings.dialogue_voice"), "dialogue_voice")
			_add_settings_option_control("OutputDeviceRow", tr("ui.settings.output_device"), "output_device", _output_device_options())
			_add_settings_option_control("AudioQualityRow", tr("ui.settings.audio_quality"), "audio_quality", _audio_quality_options())
		"display":
			_add_settings_option_control("DisplayModeRow", tr("ui.settings.display_mode"), "display_mode", _display_mode_options())
			_add_settings_option_control("ResolutionRow", tr("ui.settings.resolution"), "resolution", _resolution_options())
			_add_settings_toggle_control("VsyncRow", tr("ui.settings.vsync"), "vsync")
			_add_settings_slider_control("BrightnessRow", tr("ui.settings.brightness"), "brightness")
			_add_settings_toggle_control("ScreenShakeRow", tr("ui.settings.screen_shake"), "screen_shake")
		"accessibility":
			_add_settings_option_control("FontSizeRow", tr("ui.settings.font_size"), "font_size", _font_size_options())
			_add_settings_toggle_control("ColorblindRow", tr("ui.settings.colorblind"), "colorblind")
			_add_settings_toggle_control("HighContrastTextRow", tr("ui.settings.high_contrast_text"), "high_contrast_text")
			_add_settings_toggle_control("ReducedMotionRow", tr("ui.settings.reduced_motion"), "reduced_motion")
			_add_settings_toggle_control("HoverTooltipsRow", tr("ui.settings.hover_tooltips"), "hover_tooltips")
		"language":
			_add_settings_option_control("LanguageRow", tr("ui.settings.language"), "language", _language_options())


func _on_settings_category_selected(category: String) -> void:
	current_settings_category = category
	for key in settings_category_buttons.keys():
		var button := settings_category_buttons[key] as Button
		if button != null:
			button.set_pressed_no_signal(str(key) == current_settings_category)
	_build_settings_page(current_settings_category)


func _refresh_settings_texts() -> void:
	if settings_screen_root == null:
		return
	var title_label := settings_screen_root.get_node_or_null("MainPanelLayer/CentralMainPanel/LayoutRoot/TitleLayer/TitleLabel") as Label
	if title_label != null:
		title_label.text = tr("ui.settings")
	for key in settings_category_buttons.keys():
		var button := settings_category_buttons[key] as Button
		if button != null:
			button.text = _settings_category_title(str(key))
	var apply_button := settings_screen_root.get_node_or_null("MainPanelLayer/CentralMainPanel/LayoutRoot/BottomButtonArea/ApplyButton") as Button
	if apply_button != null:
		apply_button.text = tr("ui.settings.apply")
	var reset_button := settings_screen_root.get_node_or_null("MainPanelLayer/CentralMainPanel/LayoutRoot/BottomButtonArea/ResetButton") as Button
	if reset_button != null:
		reset_button.text = tr("ui.settings.reset_defaults")
	var back_button := settings_screen_root.get_node_or_null("MainPanelLayer/CentralMainPanel/LayoutRoot/BottomButtonArea/BackButton") as Button
	if back_button != null:
		back_button.text = tr("ui.back")
	_build_settings_page(current_settings_category)
	_update_settings_apply_state()


func _refresh_current_settings_page() -> void:
	_build_settings_page(current_settings_category)
	_update_settings_apply_state()


func _display_mode_options() -> Array:
	return [
		{"value": DISPLAY_MODE_WINDOWED, "text_key": "ui.settings.option.display.windowed"},
		{"value": DISPLAY_MODE_FULLSCREEN, "text_key": "ui.settings.option.display.fullscreen"},
		{"value": DISPLAY_MODE_BORDERLESS, "text_key": "ui.settings.option.display.borderless"}
	]


func _language_options() -> Array:
	return [
		{"value": LANGUAGE_SYSTEM, "text_key": "ui.settings.option.language.system"},
		{"value": LANGUAGE_ZH_CN, "text_key": "ui.settings.option.language.zh_cn"},
		{"value": LANGUAGE_EN, "text_key": "ui.settings.option.language.en"},
		{"value": LANGUAGE_JA, "text_key": "ui.settings.option.language.ja"},
		{"value": LANGUAGE_KO, "text_key": "ui.settings.option.language.ko"},
		{"value": LANGUAGE_ZH_TW, "text_key": "ui.settings.option.language.zh_tw"}
	]


func _output_device_options() -> Array:
	return [
		{"value": OUTPUT_DEVICE_DEFAULT, "text_key": "ui.settings.option.output.default"},
		{"value": OUTPUT_DEVICE_SPEAKERS, "text_key": "ui.settings.option.output.speakers"},
		{"value": OUTPUT_DEVICE_HEADPHONES, "text_key": "ui.settings.option.output.headphones"}
	]


func _audio_quality_options() -> Array:
	return [
		{"value": AUDIO_QUALITY_STANDARD, "text_key": "ui.settings.option.audio_quality.standard"},
		{"value": AUDIO_QUALITY_HIGH, "text_key": "ui.settings.option.audio_quality.high"},
		{"value": AUDIO_QUALITY_LOW_LATENCY, "text_key": "ui.settings.option.audio_quality.low_latency"}
	]


func _font_size_options() -> Array:
	return [
		{"value": FONT_SIZE_STANDARD, "text_key": "ui.settings.option.font_size.standard"},
		{"value": FONT_SIZE_LARGE, "text_key": "ui.settings.option.font_size.large"},
		{"value": FONT_SIZE_EXTRA_LARGE, "text_key": "ui.settings.option.font_size.extra_large"}
	]


func _resolution_options() -> Array:
	var current := "%dx%d" % [int(get_viewport_rect().size.x), int(get_viewport_rect().size.y)]
	var screen_size := DisplayServer.screen_get_size()
	var options := []
	for candidate in SETTINGS_RESOLUTION_CANDIDATES:
		var resolution := _parse_resolution(candidate)
		if resolution.x <= screen_size.x and resolution.y <= screen_size.y:
			options.append(candidate)
	if _resolution_fits_screen(_parse_resolution(current)) and not options.has(current):
		options.insert(0, current)
	if options.is_empty():
		options.append(_validated_resolution_text(current))
	return options


func _validated_resolution_text(value: String) -> String:
	var requested := _parse_resolution(value)
	if _resolution_fits_screen(requested):
		return "%dx%d" % [requested.x, requested.y]

	var current := Vector2i(int(get_viewport_rect().size.x), int(get_viewport_rect().size.y))
	if _resolution_fits_screen(current):
		return "%dx%d" % [current.x, current.y]

	var fallback := _largest_supported_resolution()
	return "%dx%d" % [fallback.x, fallback.y]


func _resolution_fits_screen(resolution: Vector2i) -> bool:
	if resolution.x <= 0 or resolution.y <= 0:
		return false
	var screen_size := DisplayServer.screen_get_size()
	return resolution.x <= screen_size.x and resolution.y <= screen_size.y


func _largest_supported_resolution() -> Vector2i:
	var best := Vector2i(1280, 720)
	var best_area := 0
	var screen_size := DisplayServer.screen_get_size()
	for candidate in SETTINGS_RESOLUTION_CANDIDATES:
		var resolution := _parse_resolution(candidate)
		if resolution.x <= screen_size.x and resolution.y <= screen_size.y:
			var area := resolution.x * resolution.y
			if area > best_area:
				best = resolution
				best_area = area
	if best_area > 0:
		return best
	return Vector2i(max(640, screen_size.x), max(360, screen_size.y))


func _mark_settings_dirty() -> void:
	settings_dirty = settings_pending != settings_values
	_update_settings_apply_state()


func _update_settings_apply_state() -> void:
	if settings_apply_button == null:
		return
	settings_apply_button.disabled = not settings_dirty
	settings_apply_button.modulate = Color(1.18, 1.08, 0.82, 1.0) if settings_dirty else Color(0.76, 0.70, 0.64, 1.0)


func _apply_settings() -> void:
	_normalize_settings_dictionary(settings_pending)
	settings_values = settings_pending.duplicate(true)
	settings_dirty = false
	_save_settings_config()
	_apply_runtime_settings()
	_note_reserved_settings_status()
	_update_settings_apply_state()


func _reset_current_settings_category() -> void:
	for key in _settings_keys_for_category(current_settings_category):
		settings_pending[key] = settings_defaults[key]
	_mark_settings_dirty()
	_refresh_current_settings_page()


func _settings_keys_for_category(category: String) -> Array:
	match category:
		"audio":
			return ["master_volume", "music_volume", "sfx_volume", "ambient_volume", "mute", "subtitles", "dialogue_voice", "output_device", "audio_quality"]
		"display":
			return ["display_mode", "resolution", "vsync", "brightness", "screen_shake"]
		"accessibility":
			return ["font_size", "colorblind", "high_contrast_text", "reduced_motion", "hover_tooltips"]
		"language":
			return ["language"]
		_:
			return []


func _request_settings_back() -> void:
	if not settings_dirty:
		_show_start_screen()
		return
	_show_settings_unsaved_confirm()


func _show_settings_unsaved_confirm() -> void:
	_show_overlay(tr("ui.settings.unsaved_title"), tr("ui.settings.unsaved_body"), [
		{"text": tr("ui.settings.save_changes"), "callable": Callable(self, "_save_settings_and_back")},
		{"text": tr("ui.settings.discard_changes"), "callable": Callable(self, "_discard_settings_and_back")},
		{"text": tr("ui.settings.cancel"), "callable": Callable(self, "_cancel_settings_back")}
	])


func _save_settings_and_back() -> void:
	_apply_settings()
	_show_start_screen()


func _discard_settings_and_back() -> void:
	settings_pending = settings_values.duplicate(true)
	settings_dirty = false
	_show_start_screen()


func _cancel_settings_back() -> void:
	overlay_panel.visible = false


func _apply_language_setting() -> void:
	var language := _normalize_language(str(settings_values.get("language", LANGUAGE_SYSTEM)))
	match language:
		LANGUAGE_SYSTEM:
			_change_locale(OS.get_locale())
		LANGUAGE_ZH_CN:
			_change_locale(LANGUAGE_ZH_CN)
		LANGUAGE_EN:
			_change_locale(LANGUAGE_EN)
		LANGUAGE_JA:
			_change_locale(LANGUAGE_JA)
		LANGUAGE_KO:
			_change_locale(LANGUAGE_KO)
		LANGUAGE_ZH_TW:
			_change_locale(LANGUAGE_ZH_TW)
		_:
			pass
	if settings_screen_root != null:
		_refresh_settings_texts()


func _apply_runtime_settings() -> void:
	_apply_audio_settings()
	_apply_display_settings()
	_apply_language_setting()
	_apply_accessibility_settings()


func _apply_audio_settings() -> void:
	_ensure_audio_bus(AUDIO_BUS_MUSIC)
	_ensure_audio_bus(AUDIO_BUS_SFX)
	_ensure_audio_bus(AUDIO_BUS_AMBIENT)
	_route_existing_audio_players()

	var muted := bool(settings_values.get("mute", false))
	_apply_audio_bus_volume("Master", int(settings_values.get("master_volume", 80)), muted)
	_apply_audio_bus_volume(AUDIO_BUS_MUSIC, int(settings_values.get("music_volume", 70)), muted)
	_apply_audio_bus_volume(AUDIO_BUS_SFX, int(settings_values.get("sfx_volume", 80)), muted)
	_apply_audio_bus_volume(AUDIO_BUS_AMBIENT, int(settings_values.get("ambient_volume", 70)), muted)


func _ensure_audio_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var bus_index := AudioServer.get_bus_count() - 1
	AudioServer.set_bus_name(bus_index, bus_name)
	AudioServer.set_bus_send(bus_index, "Master")


func _route_existing_audio_players() -> void:
	_route_audio_players_in_branch(get_tree().root)


func _route_audio_players_in_branch(node: Node) -> void:
	if node is AudioStreamPlayer or node is AudioStreamPlayer2D or node is AudioStreamPlayer3D:
		var target_bus := _audio_bus_for_player(node)
		if target_bus != "":
			node.set("bus", target_bus)
	for child in node.get_children():
		_route_audio_players_in_branch(child)


func _audio_bus_for_player(node: Node) -> String:
	if node.is_in_group("music") or node.is_in_group("audio_music"):
		return AUDIO_BUS_MUSIC
	if node.is_in_group("sfx") or node.is_in_group("ui_sfx") or node.is_in_group("audio_sfx"):
		return AUDIO_BUS_SFX
	if node.is_in_group("ambient") or node.is_in_group("ambience") or node.is_in_group("audio_ambient"):
		return AUDIO_BUS_AMBIENT

	var node_name := str(node.name).to_lower()
	if node_name.contains("music") or node_name.contains("bgm"):
		return AUDIO_BUS_MUSIC
	if node_name.contains("sfx") or node_name.contains("effect") or node_name.contains("ui"):
		return AUDIO_BUS_SFX
	if node_name.contains("ambient") or node_name.contains("ambience") or node_name.contains("environment"):
		return AUDIO_BUS_AMBIENT
	return ""


func _apply_audio_bus_volume(bus_name: String, percent: int, muted: bool) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index == -1:
		push_warning("Audio bus not found: %s" % bus_name)
		return
	AudioServer.set_bus_mute(bus_index, muted)
	var linear_volume := clampf(float(percent) / 100.0, 0.0, 1.0)
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(linear_volume))


func _apply_display_settings() -> void:
	var mode := _normalize_display_mode(str(settings_values.get("display_mode", DISPLAY_MODE_WINDOWED)))
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)

	var resolution := _parse_resolution(_validated_resolution_text(str(settings_values.get("resolution", ""))))
	if _resolution_fits_screen(resolution) and mode != DISPLAY_MODE_FULLSCREEN:
		settings_values["resolution"] = "%dx%d" % [resolution.x, resolution.y]
		DisplayServer.window_set_size(resolution)
		var screen_size := DisplayServer.screen_get_size()
		DisplayServer.window_set_position((screen_size - resolution) / 2)

	match mode:
		DISPLAY_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		DISPLAY_MODE_BORDERLESS:
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
		_:
			pass
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(settings_values.get("vsync", true)) else DisplayServer.VSYNC_DISABLED)


func _apply_accessibility_settings() -> void:
	_update_runtime_font_overrides()
	if settings_screen_root != null:
		settings_screen_root.theme = _build_settings_theme()
		var title_label := settings_screen_root.get_node_or_null("MainPanelLayer/CentralMainPanel/LayoutRoot/TitleLayer/TitleLabel") as Label
		if title_label != null:
			title_label.add_theme_font_size_override("font_size", _scaled_font_size(44))
		_refresh_current_settings_page()


func _update_runtime_font_overrides() -> void:
	if log_label != null:
		log_label.add_theme_font_size_override("normal_font_size", _scaled_font_size(17))
	for label in [node_label, hp_label, block_label, ap_label, supply_label, gold_label, draw_label, discard_label]:
		if label != null:
			label.add_theme_font_size_override("font_size", _scaled_font_size(15))
	if end_turn_button != null:
		end_turn_button.add_theme_font_size_override("font_size", _scaled_font_size(17))


func _font_size_scale(value: String = "") -> float:
	var font_size := _normalize_font_size(value)
	if font_size == "":
		font_size = _normalize_font_size(str(settings_values.get("font_size", FONT_SIZE_STANDARD)))
	match font_size:
		FONT_SIZE_LARGE:
			return 1.15
		FONT_SIZE_EXTRA_LARGE:
			return 1.30
		_:
			return 1.0


func _scaled_font_size(base_size: int) -> int:
	return int(round(float(base_size) * _font_size_scale(str(settings_values.get("font_size", FONT_SIZE_STANDARD)))))


func _parse_resolution(value: String) -> Vector2i:
	var parts := value.split("x")
	if parts.size() != 2:
		return Vector2i.ZERO
	return Vector2i(int(parts[0]), int(parts[1]))


func _note_reserved_settings_status() -> void:
	print("Reserved settings kept as data only -> output_device=", str(settings_values.get("output_device", OUTPUT_DEVICE_DEFAULT)), ", audio_quality=", str(settings_values.get("audio_quality", AUDIO_QUALITY_STANDARD)))


func _show_campaign_victory() -> void:
	battle = null
	_update_status()
	_show_overlay(tr("ui.campaign_victory"), tr("ui.campaign_victory_body"), [{"text": tr("ui.restart"), "callable": Callable(self, "_start_campaign")}])


func _show_campaign_defeat() -> void:
	_show_overlay(tr("ui.campaign_defeat"), tr("ui.campaign_defeat_body"), [
		{"text": tr("ui.restart"), "callable": Callable(self, "_start_campaign")},
		{"text": tr("ui.back_home"), "callable": Callable(self, "_show_start_screen")}
	])


func _show_overlay(title: String, body: String, buttons: Array) -> void:
	overlay_panel.visible = true
	overlay_content.visible = true
	overlay_panel.move_to_front()
	_configure_overlay_frame(false, buttons.size())
	_rebuild_overlay_content(false)

	var frame := Control.new()
	frame.name = "DialogueFrame"
	frame.custom_minimum_size = Vector2(1120, min(620, 300 + max(0, buttons.size() - 2) * 48))
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	overlay_content.add_child(frame)

	var frame_texture := TextureRect.new()
	frame_texture.name = "DialogueFrameTexture"
	frame_texture.texture = _get_overlay_dialogue_texture()
	frame_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame_texture.stretch_mode = TextureRect.STRETCH_SCALE
	frame_texture.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(frame_texture)

	var content_margin := MarginContainer.new()
	content_margin.name = "DialogueContent"
	content_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	content_margin.add_theme_constant_override("margin_left", 54)
	content_margin.add_theme_constant_override("margin_top", 36)
	content_margin.add_theme_constant_override("margin_right", 54)
	content_margin.add_theme_constant_override("margin_bottom", 36)
	frame.add_child(content_margin)

	var content_box := VBoxContainer.new()
	content_box.name = "DialogueContentBox"
	content_box.alignment = BoxContainer.ALIGNMENT_CENTER
	content_box.add_theme_constant_override("separation", 12)
	content_margin.add_child(content_box)

	if not title.strip_edges().is_empty():
		var title_label := _plain_label(title, 30)
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_label.add_theme_color_override("font_color", Color.html("#E5C982"))
		title_label.add_theme_color_override("font_outline_color", Color.html("#24180F"))
		title_label.add_theme_constant_override("outline_size", 2)
		content_box.add_child(title_label)
	if not body.strip_edges().is_empty():
		var body_label := _plain_label(body, 18)
		body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body_label.custom_minimum_size = Vector2(760, 0)
		body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		content_box.add_child(body_label)
	var button_box: BoxContainer
	if buttons.size() > 2:
		button_box = VBoxContainer.new()
		button_box.name = "DialogueButtonColumn"
		button_box.add_theme_constant_override("separation", 8)
	else:
		button_box = HBoxContainer.new()
		button_box.name = "DialogueButtonRow"
		button_box.add_theme_constant_override("separation", 18)
	button_box.alignment = BoxContainer.ALIGNMENT_CENTER
	button_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_box.add_child(button_box)
	for spec in buttons:
		var button := _button(str(spec.get("text", "")))
		button.custom_minimum_size = Vector2(520, 48) if buttons.size() > 2 else Vector2(240, 54)
		button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		button.disabled = bool(spec.get("disabled", false))
		var pressed_callable: Callable = spec.get("callable", Callable())
		if not button.disabled and pressed_callable.is_valid():
			button.pressed.connect(pressed_callable)
		button_box.add_child(button)
	_update_status()


func _rebuild_overlay_content(is_home_menu: bool) -> void:
	_clear_children(overlay_content)


func _get_overlay_dialogue_texture() -> Texture2D:
	if overlay_dialogue_texture == null:
		var global_path := ProjectSettings.globalize_path(DIALOGUE_BOX_TEXTURE_PATH)
		if not FileAccess.file_exists(global_path):
			push_warning("Dialogue UI texture source file missing: %s" % global_path)
		else:
			var image := Image.new()
			var err := image.load(global_path)
			if err != OK:
				push_warning("Failed to load dialogue UI texture: %s (err=%d)" % [global_path, err])
			else:
				overlay_dialogue_texture = ImageTexture.create_from_image(image)
	return overlay_dialogue_texture


func _clear_settings_screen() -> void:
	if settings_screen_root != null:
		remove_child(settings_screen_root)
		settings_screen_root.queue_free()
		settings_screen_root = null
	settings_body_container = null
	settings_apply_button = null
	settings_category_buttons.clear()
	overlay_content.visible = true


func _configure_overlay_frame(is_home_menu: bool, button_count: int = 0) -> void:
	if is_home_menu:
		overlay_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
		overlay_panel.offset_left = 0
		overlay_panel.offset_top = 0
		overlay_panel.offset_right = 0
		overlay_panel.offset_bottom = 0
		_style_panel(overlay_panel, Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0))
	else:
		overlay_content.set_anchors_preset(Control.PRESET_FULL_RECT)
		overlay_panel.offset_left = 0
		overlay_panel.offset_top = 0
		overlay_panel.offset_right = 0
		overlay_panel.offset_bottom = 0
		_style_panel(overlay_panel, Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0))


func _status_label(text_value: String) -> Label:
	var label := _plain_label(text_value, 15)
	label.custom_minimum_size = Vector2(250, 34)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color(0.90, 0.83, 0.65, 1.0))
	return label


func _plain_label(text_value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text_value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", _scaled_font_size(font_size))
	label.add_theme_color_override("font_color", Color(0.92, 0.86, 0.70, 1.0))
	return label


func _load_font(path: String) -> FontFile:
	var font_resource = load(path)
	if font_resource == null:
		push_warning("Failed to load font: %s" % path)
		return null
	return font_resource as FontFile


func _button(text_value: String) -> Button:
	var button := Button.new()
	button.text = text_value
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", _scaled_font_size(17))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.18, 0.14, 0.10, 1.0)
	normal.border_color = Color(0.64, 0.45, 0.24, 1.0)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(4)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.24, 0.18, 0.12, 1.0)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	var disabled_style := normal.duplicate() as StyleBoxFlat
	disabled_style.bg_color = Color(0.08, 0.08, 0.08, 1.0)
	disabled_style.border_color = Color(0.20, 0.18, 0.16, 1.0)
	button.add_theme_stylebox_override("disabled", disabled_style)
	button.add_theme_color_override("font_color", Color(0.94, 0.86, 0.66, 1.0))
	button.add_theme_color_override("font_disabled_color", Color(0.46, 0.43, 0.38, 1.0))
	return button


func _build_settings_theme() -> Theme:
	var theme := Theme.new()
	if heavy_font != null:
		theme.set_font("font", "Button", heavy_font)
		theme.set_font("font", "Label", heavy_font)
	if regular_font != null:
		theme.set_font("font", "OptionButton", regular_font)

	theme.set_font_size("font_size", "Button", _scaled_font_size(20))
	theme.set_font_size("font_size", "Label", _scaled_font_size(18))
	theme.set_font_size("font_size", "OptionButton", _scaled_font_size(17))
	theme.set_color("font_color", "Button", Color.html("#D8BE7A"))
	theme.set_color("font_hover_color", "Button", Color.html("#FFF0B8"))
	theme.set_color("font_pressed_color", "Button", Color.html("#FFF0B8"))
	theme.set_color("font_disabled_color", "Button", Color.html("#7B6848"))
	theme.set_color("font_color", "Label", Color.html("#3A2110"))
	theme.set_color("font_outline_color", "Label", Color.html("#E4C783"))
	theme.set_color("font_color", "OptionButton", Color.html("#2A1A10"))
	theme.set_color("font_hover_color", "OptionButton", Color.html("#2A1A10"))
	theme.set_color("font_pressed_color", "OptionButton", Color.html("#1F1108"))
	theme.set_color("font_disabled_color", "OptionButton", Color.html("#6B563A"))

	theme.set_constant("outline_size", "Button", 2)
	theme.set_constant("outline_size", "Label", 1)
	theme.set_color("font_outline_color", "Button", Color.html("#24180F"))
	# TODO art: replace generated bronze plates with dedicated settings tab and footer button textures.
	theme.set_stylebox("normal", "Button", _settings_plate_stylebox(Color.html("#5A1F13"), Color.html("#B88A38"), Color.html("#24180F"), 3))
	theme.set_stylebox("hover", "Button", _settings_plate_stylebox(Color.html("#743019"), Color.html("#E0B857"), Color.html("#2A140B"), 3))
	theme.set_stylebox("pressed", "Button", _settings_plate_stylebox(Color.html("#3B140D"), Color.html("#8E6428"), Color.html("#160A05"), 3))
	theme.set_stylebox("hover_pressed", "Button", _settings_plate_stylebox(Color.html("#4B1A0F"), Color.html("#D2A04A"), Color.html("#160A05"), 3))
	theme.set_stylebox("checked", "Button", _settings_plate_stylebox(Color.html("#7F2A17"), Color.html("#F0C66A"), Color.html("#24180F"), 4))
	theme.set_stylebox("checked_hover", "Button", _settings_plate_stylebox(Color.html("#943820"), Color.html("#FFE08A"), Color.html("#24180F"), 4))
	theme.set_stylebox("checked_pressed", "Button", _settings_plate_stylebox(Color.html("#632012"), Color.html("#D8A84C"), Color.html("#160A05"), 4))
	theme.set_stylebox("disabled", "Button", _settings_plate_stylebox(Color.html("#392A1E"), Color.html("#75633F"), Color.html("#1A140E"), 2))
	theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())

	var slider_track := _flat_settings_stylebox(Color.html("#2B180D"), Color.html("#8A6326"), 2, 3)
	slider_track.content_margin_top = 6
	slider_track.content_margin_bottom = 6
	theme.set_stylebox("slider", "HSlider", slider_track)
	theme.set_stylebox("grabber_area", "HSlider", _flat_settings_stylebox(Color.html("#7F2A17"), Color.html("#B88A38"), 1, 2))
	theme.set_stylebox("grabber_area_highlight", "HSlider", _flat_settings_stylebox(Color.html("#9A321D"), Color.html("#E0B857"), 1, 2))
	theme.set_icon("grabber", "HSlider", _slider_grabber_texture(Color.html("#7F2A17"), Color.html("#D1A04C"), Vector2i(24, 28)))
	theme.set_icon("grabber_highlight", "HSlider", _slider_grabber_texture(Color.html("#A73A20"), Color.html("#F0C66A"), Vector2i(28, 32)))
	theme.set_icon("grabber_disabled", "HSlider", _slider_grabber_texture(Color.html("#4B3428"), Color.html("#7C6945"), Vector2i(24, 28)))

	# TODO art: generated toggle and dropdown textures are temporary; swap for bronze/scroll pixel UI assets later.
	theme.set_icon("checked", "CheckButton", _toggle_texture(true))
	theme.set_icon("unchecked", "CheckButton", _toggle_texture(false))
	theme.set_icon("checked_hover", "CheckButton", _toggle_texture(true, true))
	theme.set_icon("unchecked_hover", "CheckButton", _toggle_texture(false, true))
	theme.set_icon("checked_pressed", "CheckButton", _toggle_texture(true, true))
	theme.set_icon("unchecked_pressed", "CheckButton", _toggle_texture(false, true))
	theme.set_icon("checked_disabled", "CheckButton", _toggle_texture(true, false, true))
	theme.set_icon("unchecked_disabled", "CheckButton", _toggle_texture(false, false, true))
	theme.set_color("font_color", "CheckButton", Color.html("#3A2110"))
	theme.set_color("font_disabled_color", "CheckButton", Color.html("#8E7548"))

	var option_style := _settings_plate_stylebox(Color.html("#D0A862"), Color.html("#6C401B"), Color.html("#A97E43"), 2)
	option_style.content_margin_left = 10
	option_style.content_margin_right = 10
	option_style.content_margin_top = 5
	option_style.content_margin_bottom = 5
	theme.set_stylebox("normal", "OptionButton", option_style)
	theme.set_stylebox("hover", "OptionButton", _settings_plate_stylebox(Color.html("#E1BB72"), Color.html("#8C5628"), Color.html("#B98C46"), 2))
	theme.set_stylebox("pressed", "OptionButton", _settings_plate_stylebox(Color.html("#A97E43"), Color.html("#3E2412"), Color.html("#7E5A2B"), 2))
	theme.set_stylebox("disabled", "OptionButton", _settings_plate_stylebox(Color.html("#6B563A"), Color.html("#403020"), Color.html("#5A4A31"), 2))
	theme.set_stylebox("focus", "OptionButton", StyleBoxEmpty.new())
	theme.set_icon("arrow", "OptionButton", _dropdown_arrow_texture())
	theme.set_icon("arrow_margin", "OptionButton", _dropdown_arrow_texture())
	return theme


func _get_settings_parchment_texture() -> Texture2D:
	if settings_parchment_texture == null:
		settings_parchment_texture = _settings_parchment_texture(SETTINGS_PARCHMENT_SIZE)
	return settings_parchment_texture


func _settings_parchment_texture(texture_size: Vector2i) -> Texture2D:
	var image := Image.create(texture_size.x, texture_size.y, false, Image.FORMAT_RGBA8)
	var base := Color.html("#C9A86A")
	var edge := Color.html("#5A3218")
	var line := Color.html("#8A6326")
	for y in range(texture_size.y):
		for x in range(texture_size.x):
			var t := float((x * 17 + y * 31) % 37) / 37.0
			var color := base.lerp(Color.html("#E0C18A"), t * 0.18)
			var edge_distance = min(min(x, texture_size.x - 1 - x), min(y, texture_size.y - 1 - y))
			if edge_distance < 26:
				color = color.lerp(edge, 1.0 - float(edge_distance) / 26.0)
			if x % 96 < 2 or y % 78 < 2:
				color = color.lerp(line, 0.08)
			image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)


func _settings_plate_stylebox(bg: Color, border: Color, shadow: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.shadow_color = shadow
	style.shadow_size = 2
	style.shadow_offset = Vector2(1, 2)
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(3)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style


func _flat_settings_stylebox(bg: Color, border: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	return style


func _slider_grabber_texture(bg: Color, border: Color, size: Vector2i) -> Texture2D:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var center := Vector2(size.x / 2.0, size.y / 2.0)
	var radius: float = float(min(size.x, size.y)) * 0.42
	for y in range(size.y):
		for x in range(size.x):
			var point := Vector2(x + 0.5, y + 0.5)
			var dist := point.distance_to(center)
			if dist <= radius:
				var color := bg
				if dist > radius - 3.0:
					color = border
				elif abs(point.x - center.x) < 1.2 or abs(point.y - center.y) < 1.2:
					color = bg.lerp(border, 0.45)
				image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)


func _toggle_texture(enabled: bool, highlighted: bool = false, disabled: bool = false) -> Texture2D:
	var size := Vector2i(54, 26)
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var bg := Color.html("#7F2A17") if enabled else Color.html("#3A271A")
	var border := Color.html("#D1A04C") if enabled else Color.html("#7C6945")
	var knob := Color.html("#D8BE7A") if enabled else Color.html("#8F7A55")
	if highlighted:
		bg = Color.html("#9A321D") if enabled else Color.html("#4D3421")
		border = Color.html("#F0C66A") if enabled else Color.html("#A88B54")
		knob = Color.html("#FFF0B8") if enabled else Color.html("#B9A06F")
	if disabled:
		bg = Color.html("#4B3324") if enabled else Color.html("#262018")
		border = Color.html("#7C6B4B")
		knob = Color.html("#7C6B4B")
	for x in range(3, size.x - 3):
		for y in range(4, size.y - 4):
			var color := border if x < 6 or x >= size.x - 6 or y < 7 or y >= size.y - 7 else bg
			image.set_pixel(x, y, color)
	var knob_x := 32 if enabled else 8
	for x in range(knob_x, knob_x + 16):
		for y in range(6, 22):
			var color := border if x == knob_x or x == knob_x + 15 or y == 6 or y == 21 else knob
			image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)


func _dropdown_arrow_texture() -> Texture2D:
	var size := Vector2i(18, 14)
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var color := Color.html("#5C3518")
	for y in range(4, 11):
		for x in range(y - 2, size.x - y + 2):
			if x >= 0 and x < size.x:
				image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)


func _style_panel(panel: PanelContainer, bg: Color, border: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(4)
	style.content_margin_left = 12
	style.content_margin_top = 10
	style.content_margin_right = 12
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)


func _clear_children(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()


func _data_text(data: Dictionary, field: String, fallback: String = "") -> String:
	var key := str(data.get("%s_key" % field, ""))
	if key != "":
		return tr(key)
	return str(data.get(field, fallback))


func _locale_label(locale: String) -> String:
	match locale:
		"zh_CN":
			return tr("ui.language_zh_cn")
		"en":
			return tr("ui.language_en")
		_:
			return locale
