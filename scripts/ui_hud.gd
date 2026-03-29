extends CanvasLayer

@onready var game_manager: Node = get_node("/root/GameManager")
@onready var score_label: Label = $TopBar/ScoreLabel
@onready var combo_label: Label = $TopBar/ComboLabel
@onready var tap_to_start: Label = $TapToStart
@onready var game_over_panel: Control = $GameOverPanel
@onready var go_score: Label = $GameOverPanel/Margin/VBox/ScoreRow
@onready var go_best: Label = $GameOverPanel/Margin/VBox/BestRow
@onready var go_new_best: Label = $GameOverPanel/Margin/VBox/NewBestLabel
@onready var go_coins: Label = $GameOverPanel/Margin/VBox/CoinsRow
@onready var button_restart: Button = $GameOverPanel/Margin/VBox/RestartButton
@onready var button_reward: Button = $GameOverPanel/Margin/VBox/RewardButton
@onready var button_home: Button = $GameOverPanel/Margin/VBox/HomeButton
@onready var sfx: Node = get_tree().get_first_node_in_group("sfx")

var _last_combo: int = 0


func _ready() -> void:
	game_manager.score_changed.connect(_on_score_changed)
	game_manager.game_state_changed.connect(_on_game_state_changed)
	button_restart.pressed.connect(_on_restart_pressed)
	button_reward.pressed.connect(_on_reward_pressed)
	button_home.pressed.connect(_on_home_pressed)
	_on_score_changed(game_manager.score, game_manager.combo, game_manager.multiplier)
	_on_game_state_changed(game_manager.state_name())


func _on_score_changed(score: int, combo: int, multiplier: float) -> void:
	score_label.text = "%d" % score
	combo_label.text = "x%.1f  COMBO %d" % [multiplier, combo]
	if combo > _last_combo and combo > 0:
		var t := create_tween()
		combo_label.scale = Vector2(1.35, 1.35)
		combo_label.modulate = Color(1.2, 1.15, 0.85)
		t.tween_property(combo_label, "scale", Vector2.ONE, 0.18).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(combo_label, "modulate", Color.WHITE, 0.25)
	_last_combo = combo


func _on_game_state_changed(new_state: String) -> void:
	var ready := new_state == "READY"
	var running := new_state == "RUNNING"
	var over := new_state == "GAME_OVER"
	tap_to_start.visible = ready
	game_over_panel.visible = over
	if over:
		go_score.text = "Skor: %d" % game_manager.score
		go_best.text = "En iyi: %d" % game_manager.best_score
		go_new_best.visible = game_manager.is_new_best
		go_coins.text = "+%d coin" % game_manager.run_coins_earned


func _on_restart_pressed() -> void:
	if sfx and sfx.has_method("play_ui"):
		sfx.play_ui()
	game_manager.restart_game()


func _on_reward_pressed() -> void:
	if sfx and sfx.has_method("play_ui"):
		sfx.play_ui()
	if Ads.show_rewarded("continue_after_death"):
		game_manager.restart_game()


func _on_home_pressed() -> void:
	if sfx and sfx.has_method("play_ui"):
		sfx.play_ui()
	game_manager.go_to_main_menu()
