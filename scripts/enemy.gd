extends CharacterBody2D

signal enemy_died(points, coins)           #il segnale passa anche quanti punti vale il nemico e le monete

@export var speed = 150.0
@export var hp = 2
@export var score_value = 10
@export var coin_value = 1

@onready var visuals = $visuals

var explosion_scene = preload("res://scenes/explosion.tscn")

var player = null

var base_color = Color.WHITE
var original_colors = []              #salva colore originale di ogni polygon

func _ready():
	player = get_tree().current_scene.find_child("player", true, false)
	
	for polygons in visuals.get_children():
		if polygons is Polygon2D:
			original_colors.append(polygons.color)
	
	if original_colors.size() > 0:
		base_color = original_colors[0]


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
		
		#colora l'esplosione dello stesso colore del nemico distrutto
		exp_instance.color = base_color
		get_tree().current_scene.add_child(exp_instance)
		
		enemy_died.emit(score_value, coin_value)
		queue_free()
		return
	
	for polygons in visuals.get_children():                #moltiplica la luminosità, non colore, dei poligoni
		if polygons is Polygon2D:
			polygons.color = Color(5,5,5)      
	
	await get_tree().create_timer(0.1).timeout
	
	if is_instance_valid(visuals):                          #riporta il colore originale
		var polygon = visuals.get_children()
		
		for i in range(polygon.size()):
			if polygon[i] is Polygon2D and i < original_colors.size():
				polygon[i].color = original_colors[i]
