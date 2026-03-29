extends Area3D

## Oyuncu bu kadar saniye engel alanında kalırsa ölür; daha erken çıkarsa hayatta kalır.
@export var max_time_inside_sec: float = 0.75

var _tracked_player: Node = null
var _time_inside: float = 0.0


func _process(delta: float) -> void:
	if _tracked_player == null or not is_instance_valid(_tracked_player):
		_tracked_player = null
		_time_inside = 0.0
		return
	_time_inside += delta
	if _time_inside >= max_time_inside_sec:
		if _tracked_player.has_method("kill_player"):
			_tracked_player.kill_player()
		_tracked_player = null
		_time_inside = 0.0


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("kill_player"):
		_tracked_player = body
		_time_inside = 0.0


func _on_body_exited(body: Node) -> void:
	if body == _tracked_player:
		_tracked_player = null
		_time_inside = 0.0
