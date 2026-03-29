extends Node3D

@export var obstacle_scene: PackedScene
@export var spawn_interval: float = 2.0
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
	var dynamic_interval := max(0.5, spawn_interval - (game_manager.elapsed_time / 120.0))
	if _timer <= 0.0:
		_spawn_obstacle()
		_timer = dynamic_interval
	_cleanup()

func _spawn_obstacle() -> void:
	if obstacle_scene == null or player == null:
		return
	if _obstacles.size() >= max_obstacles:
		return
	var obstacle := obstacle_scene.instantiate() as Node3D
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
