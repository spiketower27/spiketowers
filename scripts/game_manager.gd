extends Node

signal score_changed(score: int, combo: int, multiplier: float)
signal game_state_changed(new_state: String)

enum State { MENU, RUNNING, GAME_OVER, PAUSED }

@export var base_speed: float = 6.0
@export var speed_increase_per_minute: float = 1.2
@export var combo_timeout_sec: float = 1.2

var state: State = State.MENU
var score: int = 0
var combo: int = 0
var multiplier: float = 1.0
var elapsed_time: float = 0.0
var best_score: int = 0
var _combo_timer: float = 0.0

const SAVE_PATH := "user://save.cfg"

func _ready() -> void:
	_load_best_score()
	emit_signal("game_state_changed", _state_name())
	emit_signal("score_changed", score, combo, multiplier)

func _process(delta: float) -> void:
	if state != State.RUNNING:
		return
	elapsed_time += delta
	_combo_timer = max(0.0, _combo_timer - delta)
	if _combo_timer == 0.0 and combo > 0:
		combo = 0
		multiplier = 1.0
		emit_signal("score_changed", score, combo, multiplier)

func start_game() -> void:
	state = State.RUNNING
	score = 0
	combo = 0
	multiplier = 1.0
	elapsed_time = 0.0
	_combo_timer = 0.0
	emit_signal("game_state_changed", _state_name())
	emit_signal("score_changed", score, combo, multiplier)

func end_game() -> void:
	state = State.GAME_OVER
	best_score = max(best_score, score)
	_save_best_score()
	emit_signal("game_state_changed", _state_name())

func restart_game() -> void:
	get_tree().reload_current_scene()

func add_progress_points(points: int = 1) -> void:
	if state != State.RUNNING:
		return
	score += int(points * multiplier)
	emit_signal("score_changed", score, combo, multiplier)

func register_combo(successful_tight_pass: bool = false) -> void:
	if state != State.RUNNING:
		return
	combo += 1
	_combo_timer = combo_timeout_sec
	if combo >= 3:
		multiplier = 1.5
	if combo >= 6:
		multiplier = 2.0
	if successful_tight_pass:
		score += 5
	else:
		score += 3
	emit_signal("score_changed", score, combo, multiplier)

func current_speed() -> float:
	return base_speed + ((elapsed_time / 60.0) * speed_increase_per_minute)

func _state_name() -> String:
	return State.keys()[state]

func _load_best_score() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SAVE_PATH)
	if err == OK:
		best_score = int(cfg.get_value("stats", "best_score", 0))

func _save_best_score() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("stats", "best_score", best_score)
	cfg.save(SAVE_PATH)
