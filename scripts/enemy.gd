extends CharacterBody2D

@onready var sprite = $Polygon2D

var speed = 150.0
var hp = 2                   #quanti colpi servono per distruggerlo
var player = null

func _ready():
	player = get_tree().current_scene.find_child("player", true, false)

func _physics_process(_delta):
	if player != null:
		#calcola la direzione verso il giocatore e si muove
		var direction = global_position.direction_to(player.global_position)
		velocity = direction * speed
		move_and_slide()
		look_at(player.global_position)

#questa funzione viene chiamata dal proiettile quando lo colpisce
func take_damage(amount):
	hp -= amount
	if hp <= 0:
		queue_free()
		return
	
	#salva il colore originale del nemico e lo fa lampeggiare di bianco puro
	var original_color = sprite.color
	sprite.color = Color(5, 5, 5)                        #bianco super luminoso
	await get_tree().create_timer(0.1).timeout
	if is_instance_valid(sprite):
		sprite.color = original_color
