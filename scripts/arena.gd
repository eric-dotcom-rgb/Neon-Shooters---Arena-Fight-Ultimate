extends Node2D

var enemy_scene = preload("res://scenes/enemy.tscn")

func _ready():
	spawn_loop()

func spawn_loop():
	while true:
		await get_tree().create_timer(1.5).timeout
		spawn_enemy()

func spawn_enemy():
	var enemy = enemy_scene.instantiate()
	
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
