extends Node2D

var enemy_scene = preload("res://scenes/enemy.tscn")

@onready var hp_label = $"ui/hp label"
@onready var score_label = $"ui/score label"
@onready var game_over_panel = $"ui/gameover panel"
@onready var player = $player
@onready var camera = $Camera2D

var enemy_basic = preload("res://scenes/enemy.tscn")
var enemy_fast = preload("res://scenes/enemy fast.tscn")
var enemy_slow = preload("res://scenes/enemy slow.tscn")

var spawn_delay = 1.5               #tempo iniziale tra uno spawn e l'altro

var shake_strength = 0.0

var hp = 100
var score = 0


func _ready():
	get_tree().paused = false
	game_over_panel.visible = false
	update_ui()
	
	#collega il segnale del danno del giocatore
	player.player_hit.connect(_on_player_hit)
	spawn_loop()


func update_ui():
	hp_label.text = "HP: " + str(hp)
	score_label.text = "Score: " + str(score)


func _on_player_hit(damage):
	hp -= damage
	shake_strength = 18.0
	
	if hp < 0:
		hp = 0
	update_ui()
	
	if hp == 0:
		trigger_game_over()


func _on_enemy_died(points):
	score += points
	shake_strength = 6.0
	update_ui()
	
	#ogni volta che fai punti, riduce leggermente l'attesa (fino a un minimo di 0.45 secondi)
	spawn_delay = max(0.45, spawn_delay - 0.015)


func trigger_game_over():
	game_over_panel.visible = true
	get_tree().paused = true # Mette in pausa tutta l'azione di gioco


func _process(delta):
	if shake_strength > 0:
		shake_strength = lerpf(shake_strength, 0.0, 10.0 * delta)
		camera.offset = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)


func spawn_loop():
	while not get_tree().paused:
		await get_tree().create_timer(spawn_delay).timeout
		if get_tree().paused:
			return
		spawn_enemy()


func spawn_enemy():
	# Estrae a sorte quale nemico far apparire
	var roll = randf()
	var chosen_scene = enemy_basic
	if roll < 0.15:
		chosen_scene = enemy_slow     #15% di probabilità
	elif roll < 0.45:
		chosen_scene = enemy_fast      #30% di probabilità
	
	var enemy = chosen_scene.instantiate()
	enemy.enemy_died.connect(_on_enemy_died)         #collega il segnale di morte del singolo nemico per aumentare i punti
	
	#sceglie un lato casuale dello schermo (0=sopra, 1=sotto, 2=sinistra, 3=destra) da cui far entrare il nemico
	var viewport_size = get_viewport_rect().size
	var side = randi() % 4
	var spawn_pos = Vector2.ZERO
	
	if side == 0:                                #sopra
		spawn_pos = Vector2(randf_range(0, viewport_size.x), -40)
	elif side == 1:                               #sotto
		spawn_pos = Vector2(randf_range(0, viewport_size.x), viewport_size.y + 40)
	elif side == 2:                            #sinistra
		spawn_pos = Vector2(-40, randf_range(0, viewport_size.y))
	else:                                       #destra
		spawn_pos = Vector2(viewport_size.x + 40, randf_range(0, viewport_size.y))
	
	enemy.global_position = spawn_pos
	add_child(enemy)


#si attiva quando premi il pulsante "restart" nel pannello Game Over
func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
