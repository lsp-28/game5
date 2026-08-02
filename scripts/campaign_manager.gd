extends RefCounted

const Cards = preload("res://scripts/data/cards.gd")

var state := {}
var nodes := []
var current_index := 0
var last_notice := ""


func start_new() -> void:
	nodes = default_campaign()["nodes"].duplicate(true)
	current_index = 0
	state = {
		"deck": Cards.starting_deck().duplicate(),
		"gold": 55,
		"supply": 3,
		"last_battle_hp": 100,
		"next_draw_modifier": 0,
		"next_enemy_aggressive": false,
		"recoveries": 0
	}
	last_notice = tr("campaign.notice.start")


func default_campaign() -> Dictionary:
	return {
		"id": "alexander_demo",
		"title_key": "campaign.title.chapter_1",
		"title": "王旗东行",
		"commander_key": "campaign.commander.macedonian",
		"commander": "马其顿指挥官",
		"nodes": [
			{
				"id": "coastal_march",
				"type": "battle",
				"battle_kind": "normal",
				"name_key": "campaign.node.coastal_march",
				"name": "沿岸行军",
				"battle_id": "coastal_march",
				"summary_key": "campaign.preview.coastal_march"
			},
			{
				"id": "rain_ford",
				"type": "event",
				"name_key": "campaign.node.event",
				"name": "事件",
				"event_id": "rain_ford",
				"summary_key": "campaign.preview.rain_ford"
			},
			{
				"id": "forward_camp",
				"type": "shop",
				"name_key": "campaign.node.forward_camp",
				"name": "前线整备",
				"summary_key": "campaign.preview.forward_camp"
			},
			{
				"id": "strait_outpost",
				"type": "battle",
				"battle_kind": "elite",
				"name_key": "campaign.node.strait_outpost",
				"name": "海峡前哨",
				"battle_id": "strait_outpost",
				"summary_key": "campaign.preview.strait_outpost"
			},
			{
				"id": "asian_shore_landing",
				"type": "battle",
				"battle_kind": "boss",
				"name_key": "campaign.node.asian_shore_landing",
				"name": "亚洲岸登陆",
				"battle_id": "asian_shore_landing",
				"summary_key": "campaign.preview.asian_shore_landing"
			},
			{
				"id": "victory",
				"type": "victory",
				"name_key": "campaign.node.victory",
				"name": "战役胜利"
			}
		]
	}


func current_node() -> Dictionary:
	if current_index < 0 or current_index >= nodes.size():
		return {"type": "victory", "name_key": "campaign.node.victory", "name": "战役胜利"}
	return nodes[current_index]


func current_node_title() -> String:
	var node := current_node()
	return "%d/%d  %s" % [current_index + 1, nodes.size(), _data_text(node, "name")]


func current_node_preview() -> String:
	var node := current_node()
	return _data_text(node, "summary", last_notice)


func advance() -> void:
	current_index += 1


func consume_next_battle_flags() -> void:
	state["next_draw_modifier"] = 0
	state["next_enemy_aggressive"] = false


func apply_battle_carryover(remaining_hp: int) -> void:
	state["last_battle_hp"] = remaining_hp
	if remaining_hp >= 75:
		state["gold"] = int(state["gold"]) + 20
		state["supply"] = int(state["supply"]) + 1
		last_notice = tr("campaign.notice.high_hp")
	elif remaining_hp <= 35:
		state["next_draw_modifier"] = -1
		state["next_enemy_aggressive"] = true
		last_notice = tr("campaign.notice.low_hp")
	else:
		state["gold"] = int(state["gold"]) + 10
		last_notice = tr("campaign.notice.mid_hp")


func preview_battle_carryover(remaining_hp: int) -> String:
	if remaining_hp >= 75:
		return tr("campaign.preview.high_hp")
	if remaining_hp <= 35:
		return tr("campaign.preview.low_hp")
	return tr("campaign.preview.mid_hp")


func apply_effect(effect: Dictionary) -> void:
	if effect.has("gold"):
		state["gold"] = max(0, int(state["gold"]) + int(effect["gold"]))
	if effect.has("supply"):
		state["supply"] = max(0, int(state["supply"]) + int(effect["supply"]))
	if effect.has("next_draw_modifier"):
		state["next_draw_modifier"] = int(state.get("next_draw_modifier", 0)) + int(effect["next_draw_modifier"])
	if bool(effect.get("next_enemy_aggressive", false)):
		state["next_enemy_aggressive"] = true
	if bool(effect.get("clear_next_penalty", false)):
		clear_next_penalty()
	if effect.has("add_card"):
		add_card(str(effect["add_card"]))
	if bool(effect.get("upgrade_first", false)):
		upgrade_first_card()
	last_notice = tr("campaign.notice.effect_applied")


func add_card(card_id: String) -> void:
	state["deck"].append(card_id)


func buy_card(card_id: String, cost: int) -> bool:
	if int(state["gold"]) < cost:
		last_notice = tr("campaign.notice.no_gold")
		return false
	state["gold"] = int(state["gold"]) - cost
	add_card(card_id)
	last_notice = tr("campaign.notice.card_added")
	return true


func has_upgradeable_card() -> bool:
	var pool := Cards.card_pool()
	for card_id in state["deck"]:
		var card: Dictionary = pool.get(str(card_id), {})
		if not bool(card.get("upgraded", false)) and str(card.get("upgrade_to", "")) != "":
			return true
	return false


func upgrade_first_card(cost: int = 0) -> bool:
	if cost > 0 and int(state["gold"]) < cost:
		last_notice = tr("campaign.notice.no_gold")
		return false
	var pool := Cards.card_pool()
	for index in range(state["deck"].size()):
		var card_id := str(state["deck"][index])
		var card: Dictionary = pool.get(card_id, {})
		if not bool(card.get("upgraded", false)) and str(card.get("upgrade_to", "")) != "":
			state["deck"][index] = str(card["upgrade_to"])
			if cost > 0:
				state["gold"] = int(state["gold"]) - cost
			last_notice = tr("campaign.notice.card_upgraded") % _data_text(card, "name", card_id)
			return true
	last_notice = tr("campaign.notice.no_upgrade")
	return false


func buy_supply(cost: int) -> bool:
	if int(state["gold"]) < cost:
		last_notice = tr("campaign.notice.no_gold")
		return false
	state["gold"] = int(state["gold"]) - cost
	state["supply"] = int(state["supply"]) + 2
	last_notice = tr("campaign.notice.supply_bought")
	return true


func recover(cost: int) -> bool:
	if int(state["gold"]) < cost:
		last_notice = tr("campaign.notice.no_gold")
		return false
	state["gold"] = int(state["gold"]) - cost
	state["recoveries"] = int(state.get("recoveries", 0)) + 1
	clear_next_penalty()
	state["last_battle_hp"] = min(100, int(state.get("last_battle_hp", 100)) + 25)
	last_notice = tr("campaign.notice.recovered")
	return true


func clear_next_penalty() -> void:
	state["next_draw_modifier"] = 0
	state["next_enemy_aggressive"] = false


func _data_text(data: Dictionary, field: String, fallback: String = "") -> String:
	var key := str(data.get("%s_key" % field, ""))
	if key != "":
		return tr(key)
	return str(data.get(field, fallback))
