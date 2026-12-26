extends Area2D

var speed = 500             #velocità del laser
var damage = 15

func _physics_process(delta):
	position += transform.x * speed * delta           #avanza nella direzione in cui è ruotato il proiettile

#quando esce dallo schermo, si elimina da solo
func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	#fa danno al player 
	if body.name == "player" and not body.is_invulnerable:
		body.player_hit.emit(damage)
		body.start_invulnerability()
		queue_free()
