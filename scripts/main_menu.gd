extends Control

@onready var game_manager: Node = get_node("/root/GameManager")
@onready var best_label: Label = $VBox/BestScoreLabel
@onready var coins_label: Label = $VBox/CoinsLabel
@onready var sfx: Node = get_tree().get_first_node_in_group("sfx")


func _ready() -> void:
	_refresh_stats()


func _refresh_stats() -> void:
	best_label.text = "Best: %d" % game_manager.best_score
	coins_label.text = "Coins: %d" % game_manager.coins


func _on_play_pressed() -> void:
	if sfx and sfx.has_method("play_ui"):
		sfx.play_ui()
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _on_two_player_pressed() -> void:
	if sfx and sfx.has_method("play_ui"):
		sfx.play_ui()
	$TwoPlayerDialog.popup_centered()


func _on_skins_pressed() -> void:
	if sfx and sfx.has_method("play_ui"):
		sfx.play_ui()
	$SkinsDialog.popup_centered()


func _on_settings_pressed() -> void:
	if sfx and sfx.has_method("play_ui"):
		sfx.play_ui()
	$SettingsDialog.popup_centered()
