extends CanvasLayer

@onready var game_manager: Node = get_node("/root/GameManager")
@onready var score_label: Label = $MarginContainer/VBoxContainer/ScoreLabel
@onready var combo_label: Label = $MarginContainer/VBoxContainer/ComboLabel
@onready var state_label: Label = $MarginContainer/VBoxContainer/StateLabel
@onready var button_restart: Button = $MarginContainer/VBoxContainer/RestartButton
@onready var button_reward: Button = $MarginContainer/VBoxContainer/RewardButton
@onready var sfx: Node = get_tree().get_first_node_in_group("sfx")

func _ready() -> void:
	game_manager.score_changed.connect(_on_score_changed)
	game_manager.game_state_changed.connect(_on_game_state_changed)
	button_restart.pressed.connect(_on_restart_pressed)
	button_reward.pressed.connect(_on_reward_pressed)
	_on_score_changed(game_manager.score, game_manager.combo, game_manager.multiplier)
	_on_game_state_changed(game_manager.State.keys()[game_manager.state])

func _on_score_changed(score: int, combo: int, multiplier: float) -> void:
	score_label.text = "SCORE: %d" % score
	combo_label.text = "COMBO: %d  x%.1f" % [combo, multiplier]

func _on_game_state_changed(new_state: String) -> void:
	state_label.text = "STATE: %s" % new_state
	var game_over := new_state == "GAME_OVER"
	button_restart.visible = game_over
	button_reward.visible = game_over

func _on_restart_pressed() -> void:
	if sfx and sfx.has_method("play_ui"):
		sfx.play_ui()
	game_manager.restart_game()

func _on_reward_pressed() -> void:
	if sfx and sfx.has_method("play_ui"):
		sfx.play_ui()
	if Ads.show_rewarded("continue_after_death"):
		game_manager.start_game()
