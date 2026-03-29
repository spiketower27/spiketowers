extends Camera3D

## OYUN.MD: sol çapraz — yukarıdaki tehlike ve spike mesafesi için derinlik.
@export var offset_from_player := Vector3(-4.6, 5.2, 6.8)
@export var focus_height_offset: float = 1.0
@export var smooth_speed: float = 7.0

var _player: Node3D


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player:
		global_position = _player.global_position + offset_from_player


func _physics_process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player == null:
		return
	var target_pos := _player.global_position + offset_from_player
	global_position = global_position.lerp(target_pos, clampf(smooth_speed * delta, 0.0, 1.0))
	var look_at_point := _player.global_position + Vector3(0.0, focus_height_offset, 0.0)
	look_at(look_at_point, Vector3.UP)
