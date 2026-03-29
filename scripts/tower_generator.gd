extends Node3D

@export var segment_scene: PackedScene
@export var segment_variants: Array[PackedScene] = []
@export var variant_pick_chance: float = 0.5
@export var segment_height: float = 6.0
@export var preload_count: int = 8
@export var cleanup_distance: float = 24.0

@onready var game_manager: Node = get_node("/root/GameManager")
@onready var player: Node3D = get_tree().get_first_node_in_group("player")

var _next_spawn_y: float = 0.0
var _segments: Array[Node3D] = []

func _ready() -> void:
	for _i in preload_count:
		_spawn_segment()

func _process(_delta: float) -> void:
	if game_manager.state != game_manager.State.RUNNING:
		return
	if player == null:
		return
	while player.global_position.y + (segment_height * 4.0) > _next_spawn_y:
		_spawn_segment()
	_cleanup_segments()

func _pick_segment_scene() -> PackedScene:
	if segment_variants.is_empty():
		return segment_scene
	if randf() < variant_pick_chance:
		return segment_variants[randi() % segment_variants.size()]
	return segment_scene


func _spawn_segment() -> void:
	var scene := _pick_segment_scene()
	if scene == null:
		return
	var segment := scene.instantiate() as Node3D
	segment.position = Vector3(0.0, _next_spawn_y, 0.0)
	add_child(segment)
	_segments.append(segment)
	_next_spawn_y += segment_height

func _cleanup_segments() -> void:
	for i in range(_segments.size() - 1, -1, -1):
		var segment := _segments[i]
		if segment.global_position.y < player.global_position.y - cleanup_distance:
			_segments.remove_at(i)
			segment.queue_free()
