extends CharacterBody3D

@export var lane_limit_x: float = 2.5
@export var forward_axis := Vector3(0.0, 1.0, 0.0)

@onready var game_manager: Node = get_node("/root/GameManager")
@onready var sfx: Node = get_tree().get_first_node_in_group("sfx")
var _last_scored_y: float = 0.0

func _ready() -> void:
	_last_scored_y = global_position.y

func _physics_process(_delta: float) -> void:
	if game_manager.state != game_manager.State.RUNNING:
		velocity = Vector3.ZERO
		move_and_slide()
		return

	velocity = forward_axis * game_manager.current_speed()
	move_and_slide()
	position.x = clamp(position.x, -lane_limit_x, lane_limit_x)
	var traveled := global_position.y - _last_scored_y
	if traveled >= 1.0:
		var points := int(floor(traveled))
		_last_scored_y += float(points)
		game_manager.add_progress_points(points)

func kill_player() -> void:
	if game_manager.state == game_manager.State.RUNNING:
		if sfx and sfx.has_method("play_death"):
			sfx.play_death()
		await game_manager.end_game()
