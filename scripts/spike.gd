extends RigidBody3D

signal stuck_to_tower
signal destroyed_by_obstacle

@export var launch_speed: float = 28.0
@export var life_time_sec: float = 6.0

var _stuck := false
var _life_timer := 0.0

func launch(direction: Vector3) -> void:
	_stuck = false
	_life_timer = life_time_sec
	visible = true
	freeze = false
	sleeping = false
	linear_velocity = direction.normalized() * launch_speed

func _physics_process(delta: float) -> void:
	if _stuck:
		return
	_life_timer -= delta
	if _life_timer <= 0.0:
		_deactivate()

func _on_body_entered(body: Node) -> void:
	if _stuck:
		return
	if body.is_in_group("tower"):
		_stick_to_surface()
	elif body.is_in_group("obstacle"):
		emit_signal("destroyed_by_obstacle")
		_deactivate()

func _stick_to_surface() -> void:
	_stuck = true
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	freeze = true
	emit_signal("stuck_to_tower")

func _deactivate() -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	freeze = true
	visible = false
