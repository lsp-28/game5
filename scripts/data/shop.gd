extends RefCounted


static func shop_data() -> Dictionary:
	return {
		"name_key": "shop.name",
		"name": "前线整备",
		"description_key": "shop.desc",
		"description": "军需官把羊皮账册摊在箱盖上。你只有一次短暂停顿。",
		"cards": [
			{"card_id": "flank_maneuver", "cost": 45, "label_key": "shop.buy.flank_maneuver", "label": "购买：侧翼包抄"},
			{"card_id": "field_medic", "cost": 35, "label_key": "shop.buy.field_medic", "label": "购买：随军医护"},
			{"card_id": "scout_pass", "cost": 40, "label_key": "shop.buy.scout_pass", "label": "购买：狭道侦察"},
			{"card_id": "pursuit_lowest", "cost": 35, "label_key": "shop.buy.pursuit_lowest", "label": "购买：追击溃兵"}
		],
		"services": [
			{
				"id": "upgrade",
				"name_key": "shop.service.upgrade.name",
				"name": "升级一张牌",
				"cost": 40,
				"text_key": "shop.service.upgrade.text",
				"text": "把牌组中第一张未升级卡变为升级版。"
			},
			{
				"id": "supply",
				"name_key": "shop.service.supply.name",
				"name": "购买补给",
				"cost": 25,
				"text_key": "shop.service.supply.text",
				"text": "获得 2 补给。"
			},
			{
				"id": "recover",
				"name_key": "shop.service.recover.name",
				"name": "军医整队",
				"cost": 30,
				"text_key": "shop.service.recover.text",
				"text": "清除下一战惩罚，并记录一次战前恢复。"
			}
		]
	}
