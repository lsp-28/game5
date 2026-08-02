extends RefCounted


static func card_pool() -> Dictionary:
	var pool := {}
	for card in base_cards():
		pool[card["id"]] = card
		var upgraded := _build_upgrade(card)
		pool[upgraded["id"]] = upgraded
	return pool


static func starting_deck() -> Array:
	return [
		"sarissa_thrust",
		"sarissa_thrust",
		"companion_charge",
		"phalanx_push",
		"javelin_volley",
		"shield_wall",
		"sarissa_brace",
		"hold_line",
		"camp_order",
		"wagon_rations",
		"signal_horn",
		"war_council"
	]


static func reward_pool() -> Array:
	return [
		"ford_feint",
		"flank_maneuver",
		"pursuit_lowest",
		"dust_screen",
		"field_medic",
		"reserve_line",
		"scout_pass",
		"copy_orders",
		"satrap_map",
		"supply_push",
		"forced_march",
		"javelin_volley"
	]


static func base_cards() -> Array:
	return [
		{
			"id": "sarissa_thrust",
			"name_key": "card.sarissa_thrust.name",
			"name": "萨里沙刺击",
			"type": "attack",
			"cost": 1,
			"target_rule": "selected",
			"effect": {"damage": 9},
			"upgraded": false,
			"upgrade_to": "sarissa_thrust_up",
			"desc_key": "card.sarissa_thrust.desc",
			"flavor_text": "长矛先到，命令随后。"
		},
		{
			"id": "companion_charge",
			"name_key": "card.companion_charge.name",
			"name": "伙伴骑兵突击",
			"type": "attack",
			"cost": 2,
			"target_rule": "selected",
			"effect": {"damage": 18},
			"upgraded": false,
			"upgrade_to": "companion_charge_up",
			"desc_key": "card.companion_charge.desc",
			"flavor_text": "左翼扬尘，骑枪压低。"
		},
		{
			"id": "phalanx_push",
			"name_key": "card.phalanx_push.name",
			"name": "方阵推进",
			"type": "attack",
			"cost": 1,
			"target_rule": "front",
			"effect": {"damage": 11, "block": 4},
			"upgraded": false,
			"upgrade_to": "phalanx_push_up",
			"desc_key": "card.phalanx_push.desc",
			"flavor_text": "长矛如林，稳步逼近。"
		},
		{
			"id": "javelin_volley",
			"name_key": "card.javelin_volley.name",
			"name": "投枪齐射",
			"type": "attack",
			"cost": 2,
			"target_rule": "all",
			"effect": {"all_damage": 6},
			"upgraded": false,
			"upgrade_to": "javelin_volley_up",
			"desc_key": "card.javelin_volley.desc",
			"flavor_text": "轻兵在河雾里同时出手。"
		},
		{
			"id": "flank_maneuver",
			"name_key": "card.flank_maneuver.name",
			"name": "侧翼包抄",
			"type": "attack",
			"cost": 2,
			"target_rule": "lowest_hp",
			"effect": {"damage": 14, "weak": 1},
			"upgraded": false,
			"upgrade_to": "flank_maneuver_up",
			"desc_key": "card.flank_maneuver.desc",
			"flavor_text": "绕过盾墙，切向乱线。"
		},
		{
			"id": "ford_feint",
			"name_key": "card.ford_feint.name",
			"name": "渡河佯攻",
			"type": "attack",
			"cost": 1,
			"target_rule": "selected",
			"effect": {"damage": 10, "draw": 1},
			"upgraded": false,
			"upgrade_to": "ford_feint_up",
			"desc_key": "card.ford_feint.desc",
			"flavor_text": "先让对岸看见错误的旗。"
		},
		{
			"id": "pursuit_lowest",
			"name_key": "card.pursuit_lowest.name",
			"name": "追击溃兵",
			"type": "attack",
			"cost": 1,
			"target_rule": "lowest_hp",
			"effect": {"damage": 11, "ap": 1},
			"upgraded": false,
			"upgrade_to": "pursuit_lowest_up",
			"desc_key": "card.pursuit_lowest.desc",
			"flavor_text": "阵脚一散，骑兵便不再等待。"
		},
		{
			"id": "shield_wall",
			"name_key": "card.shield_wall.name",
			"name": "盾墙稳线",
			"type": "defense",
			"cost": 2,
			"target_rule": "self",
			"effect": {"block": 14},
			"upgraded": false,
			"upgrade_to": "shield_wall_up",
			"desc_key": "card.shield_wall.desc",
			"flavor_text": "铜盾相扣，号角压低。"
		},
		{
			"id": "sarissa_brace",
			"name_key": "card.sarissa_brace.name",
			"name": "长矛拒马",
			"type": "defense",
			"cost": 1,
			"target_rule": "all",
			"effect": {"block": 8, "weak": 1},
			"upgraded": false,
			"upgrade_to": "sarissa_brace_up",
			"desc_key": "card.sarissa_brace.desc",
			"flavor_text": "前排跪矛，后排顶进。"
		},
		{
			"id": "hold_line",
			"name_key": "card.hold_line.name",
			"name": "坚守阵线",
			"type": "defense",
			"cost": 2,
			"target_rule": "self",
			"effect": {"block": 13, "draw": 1},
			"upgraded": false,
			"upgrade_to": "hold_line_up",
			"desc_key": "card.hold_line.desc",
			"flavor_text": "后队递上水袋，前队不退。"
		},
		{
			"id": "camp_order",
			"name_key": "card.camp_order.name",
			"name": "鼓舞军心",
			"type": "defense",
			"cost": 1,
			"target_rule": "self",
			"effect": {"block": 7, "draw": 1},
			"upgraded": false,
			"upgrade_to": "camp_order_up",
			"desc_key": "card.camp_order.desc",
			"flavor_text": "把恐惧交给鼓声处理。"
		},
		{
			"id": "wagon_rations",
			"name_key": "card.wagon_rations.name",
			"name": "辎重整顿",
			"type": "support",
			"cost": 1,
			"target_rule": "self",
			"effect": {"consume_supply": 1, "heal": 16},
			"upgraded": false,
			"upgrade_to": "wagon_rations_up",
			"desc_key": "card.wagon_rations.desc",
			"flavor_text": "粮袋重新扎紧，伤兵回到队列。"
		},
		{
			"id": "signal_horn",
			"name_key": "card.signal_horn.name",
			"name": "号角传令",
			"type": "support",
			"cost": 1,
			"target_rule": "self",
			"effect": {"consume_supply": 1, "ap": 3},
			"upgraded": false,
			"upgrade_to": "signal_horn_up",
			"desc_key": "card.signal_horn.desc",
			"flavor_text": "号声越过盾缘，命令抵达后队。"
		},
		{
			"id": "supply_push",
			"name_key": "card.supply_push.name",
			"name": "补给前送",
			"type": "support",
			"cost": 1,
			"target_rule": "self",
			"effect": {"consume_supply": 1, "empower_next": 6},
			"upgraded": false,
			"upgrade_to": "supply_push_up",
			"desc_key": "card.supply_push.desc",
			"flavor_text": "车轮压过泥地，下一击更重。"
		},
		{
			"id": "field_medic",
			"name_key": "card.field_medic.name",
			"name": "随军医护",
			"type": "support",
			"cost": 1,
			"target_rule": "self",
			"effect": {"consume_supply": 1, "heal": 10, "draw": 1},
			"upgraded": false,
			"upgrade_to": "field_medic_up",
			"desc_key": "card.field_medic.desc",
			"flavor_text": "伤口包好，队列继续向前。"
		},
		{
			"id": "reserve_line",
			"name_key": "card.reserve_line.name",
			"name": "预备队接替",
			"type": "support",
			"cost": 2,
			"target_rule": "self",
			"effect": {"block": 8, "heal": 8},
			"upgraded": false,
			"upgrade_to": "reserve_line_up",
			"desc_key": "card.reserve_line.desc",
			"flavor_text": "疲兵退下，预备队填上缺口。"
		},
		{
			"id": "war_council",
			"name_key": "card.war_council.name",
			"name": "战前军议",
			"type": "strategy",
			"cost": 1,
			"target_rule": "self",
			"effect": {"draw": 2},
			"upgraded": false,
			"upgrade_to": "war_council_up",
			"desc_key": "card.war_council.desc",
			"flavor_text": "地图展开，争论只持续一盏灯。"
		},
		{
			"id": "scout_pass",
			"name_key": "card.scout_pass.name",
			"name": "狭道侦察",
			"type": "strategy",
			"cost": 1,
			"target_rule": "selected",
			"effect": {"change_intent": 1, "draw": 1},
			"upgraded": false,
			"upgrade_to": "scout_pass_up",
			"desc_key": "card.scout_pass.desc",
			"flavor_text": "斥候带回一把湿泥。"
		},
		{
			"id": "dust_screen",
			"name_key": "card.dust_screen.name",
			"name": "扬尘疑兵",
			"type": "strategy",
			"cost": 2,
			"target_rule": "all",
			"effect": {"weak": 2},
			"upgraded": false,
			"upgrade_to": "dust_screen_up",
			"desc_key": "card.dust_screen.desc",
			"flavor_text": "看似援军，实际只是风。"
		},
		{
			"id": "copy_orders",
			"name_key": "card.copy_orders.name",
			"name": "传令复诵",
			"type": "strategy",
			"cost": 1,
			"target_rule": "self",
			"effect": {"copy_next": 1},
			"upgraded": false,
			"upgrade_to": "copy_orders_up",
			"desc_key": "card.copy_orders.desc",
			"flavor_text": "同一道军令，传到两个方向。"
		},
		{
			"id": "satrap_map",
			"name_key": "card.satrap_map.name",
			"name": "总督地图",
			"type": "strategy",
			"cost": 2,
			"target_rule": "lowest_hp",
			"effect": {"damage": 8, "draw": 2},
			"upgraded": false,
			"upgrade_to": "satrap_map_up",
			"desc_key": "card.satrap_map.desc",
			"flavor_text": "敌人的粮道画在羊皮上。"
		},
		{
			"id": "forced_march",
			"name_key": "card.forced_march.name",
			"name": "急行军",
			"type": "strategy",
			"cost": 0,
			"target_rule": "self",
			"effect": {"draw": 1, "ap": 1},
			"upgraded": false,
			"upgrade_to": "forced_march_up",
			"desc_key": "card.forced_march.desc",
			"flavor_text": "少睡一刻，先占一段路。"
		}
	]


static func _build_upgrade(card: Dictionary) -> Dictionary:
	var upgraded := card.duplicate(true)
	upgraded["id"] = str(card["upgrade_to"])
	upgraded["name_key"] = str(card.get("name_key", ""))
	upgraded["name"] = "%s%s" % [str(card.get("name", "")), TranslationServer.translate("card.upgrade_suffix")]
	upgraded["upgraded"] = true
	upgraded["upgrade_to"] = ""
	upgraded["effect"] = _upgrade_effect(card.get("effect", {}))
	upgraded["desc_key"] = str(card.get("desc_key", ""))
	upgraded["flavor_text"] = "%s 升级后更适合关键回合。" % str(card.get("flavor_text", ""))
	if int(upgraded.get("cost", 0)) >= 2 and str(upgraded.get("type", "")) in ["strategy", "support"]:
		upgraded["cost"] = int(upgraded["cost"]) - 1
	return upgraded


static func _upgrade_effect(effect: Dictionary) -> Dictionary:
	var upgraded := effect.duplicate(true)
	if upgraded.has("damage"):
		upgraded["damage"] = int(upgraded["damage"]) + 5
	if upgraded.has("all_damage"):
		upgraded["all_damage"] = int(upgraded["all_damage"]) + 3
	if upgraded.has("block"):
		upgraded["block"] = int(upgraded["block"]) + 5
	if upgraded.has("heal"):
		upgraded["heal"] = int(upgraded["heal"]) + 8
	if upgraded.has("draw"):
		upgraded["draw"] = int(upgraded["draw"]) + 1
	if upgraded.has("weak"):
		upgraded["weak"] = int(upgraded["weak"]) + 1
	if upgraded.has("ap"):
		upgraded["ap"] = int(upgraded["ap"]) + 2
	if upgraded.has("empower_next"):
		upgraded["empower_next"] = int(upgraded["empower_next"]) + 5
	if upgraded.has("change_intent"):
		upgraded["weak"] = int(upgraded.get("weak", 0)) + 1
	if upgraded.has("copy_next"):
		upgraded["draw"] = int(upgraded.get("draw", 0)) + 1
	return upgraded
