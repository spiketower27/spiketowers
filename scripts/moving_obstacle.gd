extends Node3D

@export var rotation_speed: float = 160.0
@export var travel_x: float = 1.15
@export var lateral_speed: float = 2.0

var _phase: float = 0.0
var _base_x: float = 0.0


func _ready() -> void:
	_base_x = position.x


func _process(delta: float) -> void:
	rotate_z(deg_to_rad(rotation_speed) * delta)
	_phase += delta * lateral_speed
	position.x = _base_x + sin(_phase) * travel_x
