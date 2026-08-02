extends RefCounted

const Cards = preload("res://scripts/data/cards.gd")
const Enemies = preload("res://scripts/data/enemies.gd")

var card_pool := {}
var enemy_pool := {}
var battle_name := ""
var deck := []
var draw_pile := []
var discard_pile := []
var hand := []
var enemies := []
var turn := 0
var player_hp := 100
var player_block := 0
var action_points := 10
var next_action_points := 0
var draw_per_turn := 7
var supply := 0
var duplicate_next := false
var next_card_bonus := 0
var battle_over := false
var winner := ""
var log_lines := []


func _t(key: String) -> String:
	return TranslationServer.translate(key)


func _tf(key: String, values: Array = []) -> String:
	var template := _t(key)
	if template == key or template.find("%") < 0:
		return template
	return template % values


func setup(battle_id: String, campaign_state: Dictionary) -> void:
	card_pool = Cards.card_pool()
	enemy_pool = Enemies.enemy_pool()
	var setup_data: Dictionary = Enemies.battle_setups().get(battle_id, {})
	battle_name = _data_text(setup_data, "name", battle_id)
	deck = campaign_state.get("deck", Cards.starting_deck()).duplicate()
	draw_pile = deck.duplicate()
	discard_pile = []
	hand = []
	enemies = []
	turn = 0
	player_hp = 100
	player_block = 0
	action_points = 10
	next_action_points = 0
	draw_per_turn = max(1, 7 + int(campaign_state.get("next_draw_modifier", 0)))
	supply = int(campaign_state.get("supply", 0))
	duplicate_next = false
	next_card_bonus = 0
	battle_over = false
	winner = ""
	log_lines = []
	for enemy_id in setup_data.get("enemy_ids", []):
		var source: Dictionary = enemy_pool.get(str(enemy_id), {})
		if source.is_empty():
			continue
		var enemy := source.duplicate(true)
		enemy["hp"] = int(enemy.get("max_hp", 1))
		enemy["block"] = 0
		enemy["weak"] = 0
		enemy["intent_index"] = 0
		enemy["current_intent"] = {}
		enemies.append(enemy)
	draw_pile.shuffle()
	_choose_intents(bool(campaign_state.get("next_enemy_aggressive", false)))
	_start_player_turn()
	_log(_tf("battle.log.start", [battle_name, draw_per_turn]))


func _start_player_turn() -> void:
	turn += 1
	player_block = 0
	action_points = max(0, 10 + next_action_points)
	next_action_points = 0
	draw_cards(draw_per_turn)
	_log(_tf("battle.log.turn", [turn]))


func draw_cards(count: int) -> void:
	for _i in range(count):
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				return
			draw_pile = discard_pile.duplicate()
			discard_pile.clear()
			draw_pile.shuffle()
			_log(_t("battle.log.shuffle"))
		hand.append(draw_pile.pop_back())


func can_play_card(hand_index: int, target_index: int) -> Dictionary:
	if battle_over:
		return {"ok": false, "reason": _t("battle.reason.over")}
	if hand_index < 0 or hand_index >= hand.size():
		return {"ok": false, "reason": _t("battle.reason.invalid_hand")}
	var card := get_card(hand[hand_index])
	if card.is_empty():
		return {"ok": false, "reason": _t("battle.reason.missing_card")}
	if action_points < int(card.get("cost", 0)):
		return {"ok": false, "reason": _t("battle.reason.no_ap")}
	var effect: Dictionary = card.get("effect", {})
	if effect.has("consume_supply") and supply < int(effect["consume_supply"]):
		return {"ok": false, "reason": _t("battle.reason.no_supply")}
	if _card_needs_target(card):
		var targets := _resolve_targets(card, target_index)
		if targets.is_empty():
			return {"ok": false, "reason": _t("battle.reason.need_target")}
	return {"ok": true, "reason": ""}


func play_card(hand_index: int, target_index: int) -> bool:
	var check := can_play_card(hand_index, target_index)
	if not bool(check["ok"]):
		_log(str(check["reason"]))
		return false
	var card_id := str(hand[hand_index])
	var card := get_card(card_id)
	var targets := _resolve_targets(card, target_index)
	var repeat_count := 2 if duplicate_next else 1
	var had_duplicate := duplicate_next
	duplicate_next = false
	action_points -= int(card.get("cost", 0))
	hand.remove_at(hand_index)
	discard_pile.append(card_id)
	_log(_tf("battle.log.play", [_card_name(card, card_id)]))
	for repeat in range(repeat_count):
		_apply_card_effect(card, targets)
		if had_duplicate and repeat == 0:
			_log(_t("battle.log.copy_resolve"))
	_check_victory()
	return true


func end_turn() -> void:
	if battle_over:
		return
	discard_pile.append_array(hand)
	hand.clear()
	_log(_t("battle.log.end_turn"))
	_enemies_act()
	if battle_over:
		return
	_choose_intents(false)
	_start_player_turn()


func get_card(card_id: Variant) -> Dictionary:
	return card_pool.get(str(card_id), {})


func first_alive_enemy_index() -> int:
	for index in range(enemies.size()):
		if is_enemy_alive(index):
			return index
	return -1


func is_enemy_alive(index: int) -> bool:
	if index < 0 or index >= enemies.size():
		return false
	return int(enemies[index].get("hp", 0)) > 0


func log_text() -> String:
	var text := ""
	for line in log_lines:
		text += str(line) + "\n"
	return text.strip_edges()


func _card_needs_target(card: Dictionary) -> bool:
	var rule := str(card.get("target_rule", "selected"))
	return rule in ["selected", "front", "lowest_hp", "all"]


func _resolve_targets(card: Dictionary, target_index: int) -> Array:
	var rule := str(card.get("target_rule", "selected"))
	var targets := []
	match rule:
		"selected":
			if is_enemy_alive(target_index):
				targets.append(target_index)
		"front":
			var first := first_alive_enemy_index()
			if first >= 0:
				targets.append(first)
		"lowest_hp":
			var lowest := -1
			var lowest_hp := 999999
			for index in range(enemies.size()):
				if not is_enemy_alive(index):
					continue
				var hp := int(enemies[index].get("hp", 0))
				if hp < lowest_hp:
					lowest_hp = hp
					lowest = index
			if lowest >= 0:
				targets.append(lowest)
		"all":
			for index in range(enemies.size()):
				if is_enemy_alive(index):
					targets.append(index)
		_:
			pass
	return targets


func _apply_card_effect(card: Dictionary, targets: Array) -> void:
	var effect: Dictionary = card.get("effect", {})
	var bonus := next_card_bonus
	next_card_bonus = 0
	if effect.has("consume_supply"):
		var used_supply := int(effect["consume_supply"])
		supply = max(0, supply - used_supply)
		_log(_tf("battle.log.consume_supply", [used_supply]))
	if effect.has("block"):
		var block_gain := int(effect["block"]) + bonus
		player_block += block_gain
		_log(_tf("battle.log.block", [block_gain]))
	if effect.has("heal"):
		var healed := int(effect["heal"]) + bonus
		player_hp = min(100, player_hp + healed)
		_log(_tf("battle.log.heal", [healed]))
	if effect.has("ap"):
		action_points += int(effect["ap"])
		_log(_tf("battle.log.ap", [int(effect["ap"])]))
	if effect.has("draw"):
		draw_cards(int(effect["draw"]))
		_log(_tf("battle.log.draw", [int(effect["draw"])]))
	if effect.has("damage"):
		var damage := int(effect["damage"]) + bonus
		for target in targets:
			_damage_enemy(int(target), damage)
	if effect.has("all_damage"):
		var all_damage := int(effect["all_damage"]) + bonus
		for index in range(enemies.size()):
			if is_enemy_alive(index):
				_damage_enemy(index, all_damage)
	if effect.has("weak"):
		for target in targets:
			if is_enemy_alive(int(target)):
				enemies[int(target)]["weak"] = int(enemies[int(target)].get("weak", 0)) + int(effect["weak"])
		if not targets.is_empty():
			_log(_t("battle.log.weak"))
	if effect.has("change_intent"):
		for target in targets:
			_change_enemy_intent(int(target))
	if effect.has("empower_next"):
		next_card_bonus += int(effect["empower_next"])
		_log(_tf("battle.log.empower", [int(effect["empower_next"])]))
	if effect.has("copy_next"):
		duplicate_next = true
		_log(_t("battle.log.copy_next"))


func _damage_enemy(index: int, amount: int) -> void:
	if not is_enemy_alive(index):
		return
	var enemy: Dictionary = enemies[index]
	var blocked = min(int(enemy.get("block", 0)), amount)
	enemy["block"] = int(enemy.get("block", 0)) - blocked
	var damage = amount - blocked
	if damage > 0:
		enemy["hp"] = max(0, int(enemy.get("hp", 0)) - damage)
	_log(_tf("battle.log.enemy_damage", [_data_text(enemy, "name", _t("enemy.default_name")), damage]))
	if int(enemy.get("hp", 0)) <= 0:
		_log(_tf("battle.log.enemy_defeated", [_data_text(enemy, "name", _t("enemy.default_name"))]))


func _change_enemy_intent(index: int) -> void:
	if not is_enemy_alive(index):
		return
	enemies[index]["current_intent"] = {
		"type": "block",
		"amount": 0,
		"text_key": "battle.intent.changed"
	}
	_log(_t("battle.log.intent_changed"))


func _enemies_act() -> void:
	for index in range(enemies.size()):
		if not is_enemy_alive(index):
			continue
		var enemy: Dictionary = enemies[index]
		var intent: Dictionary = enemy.get("current_intent", {})
		var intent_type := str(intent.get("type", "attack"))
		var amount := int(intent.get("amount", 0))
		if int(enemy.get("weak", 0)) > 0 and intent_type == "attack":
			amount = int(ceil(float(amount) * 0.65))
			enemy["weak"] = max(0, int(enemy.get("weak", 0)) - 1)
		match intent_type:
			"attack":
				_damage_player(amount, _data_text(enemy, "name", _t("enemy.default_name")))
			"block":
				enemy["block"] = int(enemy.get("block", 0)) + amount
				_log(_tf("battle.log.enemy_block", [_data_text(enemy, "name", _t("enemy.default_name"))]))
			"rally":
				for ally_index in range(enemies.size()):
					if is_enemy_alive(ally_index):
						enemies[ally_index]["block"] = int(enemies[ally_index].get("block", 0)) + amount
				_log(_tf("battle.log.enemy_rally", [_data_text(enemy, "name", _t("enemy.default_name"))]))
			"debuff":
				next_action_points -= amount
				_log(_tf("battle.log.enemy_debuff", [_data_text(enemy, "name", _t("enemy.default_name"))]))
			_:
				_damage_player(amount, _data_text(enemy, "name", _t("enemy.default_name")))
		if battle_over:
			return


func _damage_player(amount: int, source: String) -> void:
	var blocked = min(player_block, amount)
	player_block -= blocked
	var damage = amount - blocked
	if damage > 0:
		player_hp = max(0, player_hp - damage)
	_log(_tf("battle.log.player_damage", [source, damage]))
	if player_hp <= 0:
		battle_over = true
		winner = "enemy"
		_log(_t("battle.log.defeat"))


func _choose_intents(force_aggressive: bool) -> void:
	for index in range(enemies.size()):
		if not is_enemy_alive(index):
			continue
		var enemy: Dictionary = enemies[index]
		var pool: Array = enemy.get("intent_pool", [])
		if pool.is_empty():
			enemy["current_intent"] = {"type": "attack", "amount": 6, "text_key": "battle.intent.default"}
			continue
		if force_aggressive:
			enemy["current_intent"] = _most_aggressive_intent(pool)
		else:
			var intent_index := int(enemy.get("intent_index", 0))
			enemy["current_intent"] = pool[intent_index % pool.size()].duplicate(true)
			enemy["intent_index"] = intent_index + 1


func _most_aggressive_intent(pool: Array) -> Dictionary:
	var best: Dictionary = pool[0]
	var best_amount := -1
	for intent in pool:
		var item: Dictionary = intent
		if str(item.get("type", "")) == "attack" and int(item.get("amount", 0)) > best_amount:
			best = item
			best_amount = int(item.get("amount", 0))
	return best.duplicate(true)


func _check_victory() -> void:
	for enemy in enemies:
		if int(enemy.get("hp", 0)) > 0:
			return
	battle_over = true
	winner = "player"
	_log(_t("battle.log.victory"))


func _log(text: String) -> void:
	log_lines.append(text)
	while log_lines.size() > 12:
		log_lines.pop_front()


func _data_text(data: Dictionary, field: String, fallback: String = "") -> String:
	var key := str(data.get("%s_key" % field, ""))
	if key != "":
		return _t(key)
	return str(data.get(field, fallback))


func _card_name(card: Dictionary, fallback: String = "") -> String:
	var value := _data_text(card, "name", fallback)
	if bool(card.get("upgraded", false)) and not value.ends_with(_t("card.upgrade_suffix")):
		value += _t("card.upgrade_suffix")
	return value
