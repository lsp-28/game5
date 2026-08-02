extends SceneTree

const CampaignManager = preload("res://scripts/campaign_manager.gd")
const BattleManager = preload("res://scripts/battle_manager.gd")
const LocalizationManager = preload("res://scripts/localization_manager.gd")

func _init() -> void:
	var localization := LocalizationManager.new()
	root.add_child(localization)
	await process_frame
	var campaign = CampaignManager.new()
	campaign.start_new()
	var battle = BattleManager.new()
	battle.setup("normal_ford", campaign.state)
	assert(battle.player_hp == 100)
	assert(battle.action_points == 10)
	assert(battle.hand.size() == 7)
	assert(battle.enemies.size() == 3)
	var played := false
	for index in range(battle.hand.size() - 1, -1, -1):
		var check: Dictionary = battle.can_play_card(index, battle.first_alive_enemy_index())
		if bool(check["ok"]):
			played = battle.play_card(index, battle.first_alive_enemy_index())
			break
	assert(played)
	battle.end_turn()
	assert(battle.turn >= 2 or battle.battle_over)
	print("BATTLE_SMOKE_OK hp=%d hand=%d enemies=%d" % [battle.player_hp, battle.hand.size(), battle.enemies.size()])
	quit()
