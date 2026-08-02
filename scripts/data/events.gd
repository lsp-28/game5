extends RefCounted


static func event_pool() -> Dictionary:
	var pool := {}
	for event in events():
		pool[event["id"]] = event
	return pool


static func events() -> Array:
	return [
		{
			"id": "royal_muster",
			"name_key": "event.royal_muster.name",
			"name": "王都集结",
			"description_key": "event.royal_muster.desc",
			"description": "王旗下，军需官和将校等待你的第一道命令。远征队即将沿北爱琴海东行。",
			"options": [
				{
					"name_key": "event.royal_muster.option.0.name",
					"name": "整备辎重",
					"text_key": "event.royal_muster.option.0.text",
					"text": "获得 2 补给。",
					"effect": {"supply": 2}
				},
				{
					"name_key": "event.royal_muster.option.1.name",
					"name": "鼓舞军心",
					"text_key": "event.royal_muster.option.1.text",
					"text": "获得一张鼓舞军心，并获得 15 金币。",
					"effect": {"add_card": "camp_order", "gold": 15}
				}
			]
		},
		{
			"id": "crossing_preparation",
			"name_key": "event.crossing_preparation.name",
			"name": "渡航准备",
			"description_key": "event.crossing_preparation.desc",
			"description": "海峡风向正在改变。船匠催促士兵装载圆盾、长矛和最后一批粮袋。",
			"options": [
				{
					"name_key": "event.crossing_preparation.option.0.name",
					"name": "等待顺风",
					"text_key": "event.crossing_preparation.option.0.text",
					"text": "下一战多带 1 补给，并清除下一战惩罚。",
					"effect": {"supply": 1, "clear_next_penalty": true}
				},
				{
					"name_key": "event.crossing_preparation.option.1.name",
					"name": "趁夜装船",
					"text_key": "event.crossing_preparation.option.1.text",
					"text": "获得 35 金币，但下一战少抽 1 张牌。",
					"effect": {"gold": 35, "next_draw_modifier": -1}
				}
			]
		},
		{
			"id": "rain_ford",
			"name_key": "event.rain_ford.name",
			"name": "雨后渡口",
			"description_key": "event.rain_ford.desc",
			"description": "河水上涨，辎重车陷在泥里。斥候说上游有浅滩。",
			"options": [
				{
					"name_key": "event.rain_ford.option.0.name",
					"name": "抢修渡桥",
					"text_key": "event.rain_ford.option.0.text",
					"text": "消耗 1 补给，获得 25 金币。",
					"effect": {"supply": -1, "gold": 25}
				},
				{
					"name_key": "event.rain_ford.option.1.name",
					"name": "绕行浅滩",
					"text_key": "event.rain_ford.option.1.text",
					"text": "下一战少抽 1 张牌，但获得 2 补给。",
					"effect": {"supply": 2, "next_draw_modifier": -1}
				}
			]
		},
		{
			"id": "noble_gift",
			"name_key": "event.noble_gift.name",
			"name": "地方贵族的献礼",
			"description_key": "event.noble_gift.desc",
			"description": "一名小亚细亚贵族带来酒、马和过于恭敬的笑容。",
			"options": [
				{
					"name_key": "event.noble_gift.option.0.name",
					"name": "收下贡礼",
					"text_key": "event.noble_gift.option.0.text",
					"text": "获得 30 金币，下一战敌人第一回合更激进。",
					"effect": {"gold": 30, "next_enemy_aggressive": true}
				},
				{
					"name_key": "event.noble_gift.option.1.name",
					"name": "只取粮草",
					"text_key": "event.noble_gift.option.1.text",
					"text": "获得 2 补给。",
					"effect": {"supply": 2}
				}
			]
		},
		{
			"id": "lost_baggage",
			"name_key": "event.lost_baggage.name",
			"name": "迷失的辎重车",
			"description_key": "event.lost_baggage.desc",
			"description": "一辆辎重车在夜色里偏离队列，车夫声称听见了波斯骑兵。",
			"options": [
				{
					"name_key": "event.lost_baggage.option.0.name",
					"name": "派骑兵找回",
					"text_key": "event.lost_baggage.option.0.text",
					"text": "获得 2 补给。",
					"effect": {"supply": 2}
				},
				{
					"name_key": "event.lost_baggage.option.1.name",
					"name": "放弃拖慢的车",
					"text_key": "event.lost_baggage.option.1.text",
					"text": "获得 18 金币，移除下一战惩罚。",
					"effect": {"gold": 18, "clear_next_penalty": true}
				}
			]
		},
		{
			"id": "night_council",
			"name_key": "event.night_council.name",
			"name": "夜间军议",
			"description_key": "event.night_council.desc",
			"description": "将校们围着羊皮地图争论，灯油快烧完了。",
			"options": [
				{
					"name_key": "event.night_council.option.0.name",
					"name": "细化战术",
					"text_key": "event.night_council.option.0.text",
					"text": "升级牌组中第一张可升级卡。",
					"effect": {"upgrade_first": true}
				},
				{
					"name_key": "event.night_council.option.1.name",
					"name": "鼓舞军心",
					"text_key": "event.night_council.option.1.text",
					"text": "获得一张鼓舞军心并获得 1 补给。",
					"effect": {"add_card": "camp_order", "supply": 1}
				}
			]
		},
		{
			"id": "pass_scouting",
			"name_key": "event.pass_scouting.name",
			"name": "狭道侦察",
			"description_key": "event.pass_scouting.desc",
			"description": "山路只容两队并行，崖壁上有新踏出的碎石痕迹。",
			"options": [
				{
					"name_key": "event.pass_scouting.option.0.name",
					"name": "提前布置斥候",
					"text_key": "event.pass_scouting.option.0.text",
					"text": "获得一张狭道侦察。",
					"effect": {"add_card": "scout_pass"}
				},
				{
					"name_key": "event.pass_scouting.option.1.name",
					"name": "强行急进",
					"text_key": "event.pass_scouting.option.1.text",
					"text": "获得 35 金币，下一战少抽 1 张牌。",
					"effect": {"gold": 35, "next_draw_modifier": -1}
				}
			]
		}
	]
