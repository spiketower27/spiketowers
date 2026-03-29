extends Node3D

@export var obstacle_scene: PackedScene
@export var alternate_obstacle_scene: PackedScene
@export var alternate_obstacle_after_sec: float = 35.0
@export var alternate_spawn_chance: float = 0.38
@export var spawn_interval: float = 2.0
@export var min_spawn_interval: float = 0.38
@export var milestone_60s_interval_sub: float = 0.12
@export var lane_limit_x: float = 2.2
@export var spawn_ahead_distance: float = 22.0
@export var max_obstacles: int = 30

@onready var player: Node3D = get_tree().get_first_node_in_group("player")
@onready var game_manager: Node = get_node("/root/GameManager")

var _timer: float = 0.0
var _obstacles: Array[Node3D] = []

func _process(delta: float) -> void:
	if game_manager.state != game_manager.State.RUNNING:
		return
	_timer -= delta
	var t: float = game_manager.elapsed_time
	var dynamic_interval: float = max(
		min_spawn_interval,
		spawn_interval - (t / 75.0) - (t * t / 90000.0)
	)
	if t >= 60.0:
		dynamic_interval = max(min_spawn_interval, dynamic_interval - milestone_60s_interval_sub)
	if _timer <= 0.0:
		_spawn_obstacle()
		_timer = dynamic_interval
	_cleanup()

func _spawn_obstacle() -> void:
	if obstacle_scene == null or player == null:
		return
	if _obstacles.size() >= max_obstacles:
		return
	var scene: PackedScene = obstacle_scene
	if (
		alternate_obstacle_scene != null
		and game_manager.elapsed_time >= alternate_obstacle_after_sec
		and randf() < alternate_spawn_chance
	):
		scene = alternate_obstacle_scene
	var obstacle := scene.instantiate() as Node3D
	obstacle.position = Vector3(
		randf_range(-lane_limit_x, lane_limit_x),
		player.global_position.y + spawn_ahead_distance,
		0.0
	)
	add_child(obstacle)
	_obstacles.append(obstacle)

func _cleanup() -> void:
	if player == null:
		return
	for i in range(_obstacles.size() - 1, -1, -1):
		var obstacle := _obstacles[i]
		if obstacle.global_position.y < player.global_position.y - 10.0:
			_obstacles.remove_at(i)
			obstacle.queue_free()
