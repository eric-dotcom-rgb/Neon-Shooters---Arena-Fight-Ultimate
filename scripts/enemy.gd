extends CharacterBody2D

signal enemy_died(points)           #il segnale passa anche quanti punti vale il nemico

@export var speed = 150.0
@export var hp = 2
@export var score_value = 10
@onready var visuals = $visuals

var explosion_scene = preload("res://scenes/explosion.tscn")

var player = null

var base_color = Color.WHITE


func _ready():
	player = get_tree().current_scene.find_child("player", true, false)
	if visuals.get_child_count() > 0:
		base_color = visuals.get_child(0).color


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
	
	#salva il colore originale del nemico e lo fa lampeggiare di bianco
	if hp <= 0:
		var exp_instance = explosion_scene.instantiate()
		exp_instance.global_position = global_position
		
		#colora l'esplosione dello stesso colore del nemico appena distrutto!
		exp_instance.color = base_color
		get_tree().current_scene.add_child(exp_instance)
		
		enemy_died.emit(score_value)
		queue_free()
		return
	
	visuals.modulate = Color(10, 10, 10)        #moltiplica la luminosità, non colore  
	
	await get_tree().create_timer(0.1).timeout
	
	if is_instance_valid(visuals):
		visuals.modulate = Color(1, 1, 1)    #riporta il colore originale
