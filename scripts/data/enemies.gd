extends RefCounted


static func battle_setups() -> Dictionary:
	return {
		"coastal_march": {
			"name_key": "battle.name.coastal_march",
			"name": "沿岸行军",
			"enemy_ids": ["coastal_scout", "road_guard"]
		},
		"strait_outpost": {
			"name_key": "battle.name.strait_outpost",
			"name": "海峡前哨",
			"enemy_ids": ["coastal_scout", "dock_hoplite", "signal_captain"]
		},
		"asian_shore_landing": {
			"name_key": "battle.name.asian_shore_landing",
			"name": "亚洲岸登陆",
			"enemy_ids": ["landing_satrap_guard"]
		},
		"normal_ford": {
			"name_key": "battle.name.normal_ford",
			"name": "渡口遭遇",
			"enemy_ids": ["persian_archer", "mercenary_hoplite", "river_warlord"]
		},
		"elite_pass": {
			"name_key": "battle.name.elite_pass",
			"name": "山道伏击",
			"enemy_ids": ["persian_archer", "mercenary_hoplite", "mountain_veteran"]
		},
		"boss_river": {
			"name_key": "battle.name.boss_river",
			"name": "河岸决战",
			"enemy_ids": ["border_satrap"]
		}
	}


static func enemy_pool() -> Dictionary:
	var pool := {}
	for enemy in enemies():
		pool[enemy["id"]] = enemy
	return pool


static func enemies() -> Array:
	return [
		{
			"id": "coastal_scout",
			"name_key": "enemy.coastal_scout.name",
			"name": "沿岸斥候",
			"rank": "minion",
			"max_hp": 30,
			"hp": 30,
			"block": 0,
			"intent_pool": [
				{"type": "attack", "amount": 7, "text_key": "enemy.coastal_scout.intent.0"},
				{"type": "debuff", "amount": 1, "text_key": "enemy.coastal_scout.intent.1"},
				{"type": "block", "amount": 5, "text_key": "enemy.coastal_scout.intent.2"}
			],
			"current_intent": {},
			"desc_key": "enemy.coastal_scout.desc",
			"flavor_text": "熟悉海岸小路，善于拖慢行军。"
		},
		{
			"id": "road_guard",
			"name_key": "enemy.road_guard.name",
			"name": "古道守卫",
			"rank": "minion",
			"max_hp": 42,
			"hp": 42,
			"block": 0,
			"intent_pool": [
				{"type": "block", "amount": 9, "text_key": "enemy.road_guard.intent.0"},
				{"type": "attack", "amount": 10, "text_key": "enemy.road_guard.intent.1"},
				{"type": "rally", "amount": 4, "text_key": "enemy.road_guard.intent.2"}
			],
			"current_intent": {},
			"desc_key": "enemy.road_guard.desc",
			"flavor_text": "守住沿岸古道的重装步兵。"
		},
		{
			"id": "dock_hoplite",
			"name_key": "enemy.dock_hoplite.name",
			"name": "码头重步兵",
			"rank": "minion",
			"max_hp": 48,
			"hp": 48,
			"block": 0,
			"intent_pool": [
				{"type": "block", "amount": 11, "text_key": "enemy.dock_hoplite.intent.0"},
				{"type": "attack", "amount": 12, "text_key": "enemy.dock_hoplite.intent.1"},
				{"type": "rally", "amount": 5, "text_key": "enemy.dock_hoplite.intent.2"}
			],
			"current_intent": {},
			"desc_key": "enemy.dock_hoplite.desc",
			"flavor_text": "铜盾堵在码头石阶前。"
		},
		{
			"id": "signal_captain",
			"name_key": "enemy.signal_captain.name",
			"name": "前哨旗官",
			"rank": "elite",
			"max_hp": 86,
			"hp": 86,
			"block": 0,
			"intent_pool": [
				{"type": "debuff", "amount": 2, "text_key": "enemy.signal_captain.intent.0"},
				{"type": "attack", "amount": 17, "text_key": "enemy.signal_captain.intent.1"},
				{"type": "rally", "amount": 8, "text_key": "enemy.signal_captain.intent.2"},
				{"type": "attack", "amount": 20, "text_key": "enemy.signal_captain.intent.3"}
			],
			"current_intent": {},
			"desc_key": "enemy.signal_captain.desc",
			"flavor_text": "用旗语指挥海峡前哨的防线。"
		},
		{
			"id": "landing_satrap_guard",
			"name_key": "enemy.landing_satrap_guard.name",
			"name": "登陆守备官",
			"rank": "boss",
			"max_hp": 145,
			"hp": 145,
			"block": 0,
			"intent_pool": [
				{"type": "attack", "amount": 17, "text_key": "enemy.landing_satrap_guard.intent.0"},
				{"type": "rally", "amount": 12, "text_key": "enemy.landing_satrap_guard.intent.1"},
				{"type": "debuff", "amount": 3, "text_key": "enemy.landing_satrap_guard.intent.2"},
				{"type": "attack", "amount": 25, "text_key": "enemy.landing_satrap_guard.intent.3"}
			],
			"current_intent": {},
			"desc_key": "enemy.landing_satrap_guard.desc",
			"flavor_text": "守在亚洲岸登陆点前的地方军官。"
		},
		{
			"id": "persian_archer",
			"name_key": "enemy.persian_archer.name",
			"name": "波斯弓手",
			"rank": "minion",
			"max_hp": 32,
			"hp": 32,
			"block": 0,
			"intent_pool": [
				{"type": "attack", "amount": 8, "text_key": "enemy.persian_archer.intent.0"},
				{"type": "attack", "amount": 6, "text_key": "enemy.persian_archer.intent.1"},
				{"type": "block", "amount": 5, "text_key": "enemy.persian_archer.intent.2"}
			],
			"current_intent": {},
			"desc_key": "enemy.persian_archer.desc",
			"flavor_text": "河岸轻兵，擅长消耗。"
		},
		{
			"id": "mercenary_hoplite",
			"name_key": "enemy.mercenary_hoplite.name",
			"name": "雇佣重步兵",
			"rank": "minion",
			"max_hp": 46,
			"hp": 46,
			"block": 0,
			"intent_pool": [
				{"type": "block", "amount": 10, "text_key": "enemy.mercenary_hoplite.intent.0"},
				{"type": "attack", "amount": 11, "text_key": "enemy.mercenary_hoplite.intent.1"},
				{"type": "rally", "amount": 5, "text_key": "enemy.mercenary_hoplite.intent.2"}
			],
			"current_intent": {},
			"desc_key": "enemy.mercenary_hoplite.desc",
			"flavor_text": "铜盾厚重，推进缓慢。"
		},
		{
			"id": "river_warlord",
			"name_key": "enemy.river_warlord.name",
			"name": "河岸督军",
			"rank": "leader",
			"max_hp": 62,
			"hp": 62,
			"block": 0,
			"intent_pool": [
				{"type": "attack", "amount": 13, "text_key": "enemy.river_warlord.intent.0"},
				{"type": "rally", "amount": 7, "text_key": "enemy.river_warlord.intent.1"},
				{"type": "debuff", "amount": 2, "text_key": "enemy.river_warlord.intent.2"}
			],
			"current_intent": {},
			"desc_key": "enemy.river_warlord.desc",
			"flavor_text": "守着渡口的地方军官。"
		},
		{
			"id": "mountain_veteran",
			"name_key": "enemy.mountain_veteran.name",
			"name": "山道精锐",
			"rank": "elite",
			"max_hp": 92,
			"hp": 92,
			"block": 0,
			"intent_pool": [
				{"type": "attack", "amount": 16, "text_key": "enemy.mountain_veteran.intent.0"},
				{"type": "block", "amount": 14, "text_key": "enemy.mountain_veteran.intent.1"},
				{"type": "attack", "amount": 20, "text_key": "enemy.mountain_veteran.intent.2"},
				{"type": "debuff", "amount": 2, "text_key": "enemy.mountain_veteran.intent.3"}
			],
			"current_intent": {},
			"desc_key": "enemy.mountain_veteran.desc",
			"flavor_text": "熟悉狭路和伏击节奏。"
		},
		{
			"id": "border_satrap",
			"name_key": "enemy.border_satrap.name",
			"name": "边境总督",
			"rank": "boss",
			"max_hp": 150,
			"hp": 150,
			"block": 0,
			"intent_pool": [
				{"type": "attack", "amount": 18, "text_key": "enemy.border_satrap.intent.0"},
				{"type": "rally", "amount": 12, "text_key": "enemy.border_satrap.intent.1"},
				{"type": "attack", "amount": 24, "text_key": "enemy.border_satrap.intent.2"},
				{"type": "debuff", "amount": 3, "text_key": "enemy.border_satrap.intent.3"}
			],
			"current_intent": {},
			"desc_key": "enemy.border_satrap.desc",
			"flavor_text": "不是帝国最强的将军，但很会拖住远征军。"
		}
	]
