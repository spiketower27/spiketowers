extends Node

signal score_changed(score: int, combo: int, multiplier: float)
signal game_state_changed(new_state: String)

enum State { MENU, READY, RUNNING, DYING, GAME_OVER, PAUSED }

@export var base_speed: float = 6.0
@export var speed_increase_per_minute: float = 1.5
@export var combo_timeout_sec: float = 1.2

var state: State = State.MENU
var score: int = 0
var combo: int = 0
var multiplier: float = 1.0
var elapsed_time: float = 0.0
var best_score: int = 0
var coins: int = 0
var run_coins_earned: int = 0
var is_new_best: bool = false
var _combo_timer: float = 0.0

const SAVE_PATH := "user://save.cfg"


func _ready() -> void:
	_load_save()
	emit_signal("game_state_changed", state_name())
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


func prepare_run() -> void:
	state = State.READY
	score = 0
	combo = 0
	multiplier = 1.0
	elapsed_time = 0.0
	_combo_timer = 0.0
	run_coins_earned = 0
	is_new_best = false
	emit_signal("game_state_changed", state_name())
	emit_signal("score_changed", score, combo, multiplier)


func start_run() -> void:
	if state != State.READY:
		return
	state = State.RUNNING
	emit_signal("game_state_changed", state_name())
	emit_signal("score_changed", score, combo, multiplier)


## Eski davranış: yeni koşu (ödüllü devam veya tam sıfırlama).
func start_game() -> void:
	prepare_run()
	start_run()


func end_game() -> void:
	if state != State.RUNNING:
		return
	state = State.DYING
	await _death_sequence()
	state = State.GAME_OVER
	var prev_best := best_score
	is_new_best = score > prev_best
	best_score = max(best_score, score)
	run_coins_earned = max(1, score / 10 + int(elapsed_time / 5.0))
	coins += run_coins_earned
	_save_save()
	emit_signal("game_state_changed", state_name())


func _death_sequence() -> void:
	Engine.time_scale = 0.38
	await get_tree().create_timer(0.42, true).timeout
	Engine.time_scale = 1.0


func restart_game() -> void:
	get_tree().reload_current_scene()


func go_to_main_menu() -> void:
	state = State.MENU
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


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


func add_risk_bonus(points: int) -> void:
	if state != State.RUNNING:
		return
	score += points
	emit_signal("score_changed", score, combo, multiplier)


func current_speed() -> float:
	return base_speed + ((elapsed_time / 60.0) * speed_increase_per_minute)


func state_name() -> String:
	return State.keys()[state]


func _load_save() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SAVE_PATH)
	if err != OK:
		return
	best_score = int(cfg.get_value("stats", "best_score", 0))
	coins = int(cfg.get_value("stats", "coins", 0))


func _save_save() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("stats", "best_score", best_score)
	cfg.set_value("stats", "coins", coins)
	cfg.save(SAVE_PATH)
