extends Node3D

@export var spike_scene: PackedScene
@export var max_pool_size: int = 24
@export var spawn_offset := Vector3(0.0, 0.8, 0.0)
@export var initial_spikes: int = 1

@onready var game_manager: Node = get_node("/root/GameManager")
@onready var player: Node3D = get_tree().get_first_node_in_group("player")
@onready var sfx: Node = get_tree().get_first_node_in_group("sfx")

var available_spikes: int = 0
var _pool: Array = []

func _ready() -> void:
	available_spikes = initial_spikes
	_build_pool()

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventScreenTouch and event.pressed) and not (event is InputEventMouseButton and event.pressed):
		return
	if game_manager.state == game_manager.State.READY:
		game_manager.start_run()
		return
	if game_manager.state != game_manager.State.RUNNING:
		return
	if available_spikes <= 0:
		return
	if not _ensure_player():
		return
	available_spikes -= 1
	_fire_spike()

func _ensure_player() -> bool:
	if player != null and is_instance_valid(player):
		return true
	player = get_tree().get_first_node_in_group("player") as Node3D
	return player != null

func _fire_spike() -> void:
	if not _ensure_player():
		available_spikes += 1
		return
	var spike := _get_spike_from_pool()
	if spike == null:
		available_spikes += 1
		return
	spike.global_position = player.global_position + spawn_offset
	var direction := Vector3(0.0, 1.0, 0.0)
	spike.launch(direction)
	if sfx and sfx.has_method("play_spike"):
		sfx.play_spike()

func _build_pool() -> void:
	if spike_scene == null:
		return
	for _i in max_pool_size:
		var spike := spike_scene.instantiate()
		spike.visible = false
		if spike.has_signal("stuck_to_tower"):
			spike.connect("stuck_to_tower", _on_spike_stuck_to_tower)
		if spike.has_signal("destroyed_by_obstacle"):
			spike.connect("destroyed_by_obstacle", _on_spike_destroyed_by_obstacle)
		add_child(spike)
		_pool.append(spike)

func _get_spike_from_pool() -> Node:
	for spike in _pool:
		if not spike.visible:
			spike.visible = true
			return spike
	if spike_scene != null:
		var extra := spike_scene.instantiate()
		if extra.has_signal("stuck_to_tower"):
			extra.connect("stuck_to_tower", _on_spike_stuck_to_tower)
		if extra.has_signal("destroyed_by_obstacle"):
			extra.connect("destroyed_by_obstacle", _on_spike_destroyed_by_obstacle)
		add_child(extra)
		return extra
	return null

func _on_spike_stuck_to_tower() -> void:
	available_spikes += 1
	game_manager.register_combo(randf() < 0.1)
	if sfx and sfx.has_method("play_combo"):
		sfx.play_combo()

func _on_spike_destroyed_by_obstacle() -> void:
	available_spikes = max(0, available_spikes - 1)
