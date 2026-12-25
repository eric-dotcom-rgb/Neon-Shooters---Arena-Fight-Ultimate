extends Area2D

var speed = 800.0             #velocità del laser

func _physics_process(delta):
	position += transform.x * speed * delta           #avanza nella direzione in cui è ruotato il proiettile

#quando esce dallo schermo, si elimina da solo
func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	#se l'oggetto colpito appartiene al gruppo "enemies", gli fa danno e distrugge il proiettile
	if body.is_in_group("enemies"):
		var tot_damage = 1 + GameData.upg_damage_level
		body.take_damage(tot_damage)
		queue_free()
