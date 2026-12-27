extends Area2D

func _on_area_entered(area: Area2D) -> void:
	if area.scene_file_path.contains("bullet") and not area.scene_file_path.ends_with("bullet.tscn"):
		area.queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies") and body.has_method("take_damage"):
		body.take_damage(2)
