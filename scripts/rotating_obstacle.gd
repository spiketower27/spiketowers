extends Node3D

@export var rotation_speed: float = 180.0

func _process(delta: float) -> void:
	rotate_z(deg_to_rad(rotation_speed) * delta)
