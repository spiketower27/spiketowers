extends Area3D

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("kill_player"):
		body.kill_player()
