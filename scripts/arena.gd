extends Node2D

var enemy_scene = preload("res://scenes/enemy.tscn")

@onready var hp_label = $"ui/hp label"
@onready var score_label = $"ui/score label"
@onready var game_over_panel = $"ui/gameover panel"
@onready var player = $player
@onready var camera = $Camera2D
@onready var level_label = $ui/level
@onready var levelup_panel = $"ui/levelup panel"
@onready var upgbuttons = [$"ui/levelup panel/VBoxContainer/upgbutton1", $"ui/levelup panel/VBoxContainer/upgbutton2", $"ui/levelup panel/VBoxContainer/upgbutton3"]
@onready var pause_panel = $"ui/pause panel"
@onready var boss_bar = $"ui/boss bar"
@onready var session_coins_label = $"ui/session coins label"
@onready var dash_label = $"ui/dash label"
@onready var tek_label = $"ui/tek label"

var enemy_basic = preload("res://scenes/enemy.tscn")
var enemy_fast = preload("res://scenes/enemy fast.tscn")
var enemy_slow = preload("res://scenes/enemy slow.tscn")
var boss_scene = preload("res://scenes/boss.tscn")
var enemy_sniper = preload("res://scenes/enemy sniper.tscn")
var enemy_splitter = preload("res://scenes/enemy splitter.tscn")

var spawn_delay = 1.5               #tempo iniziale tra uno spawn e l'altro

var shake_strength = 0

var hp = 100
var max_hp = 100
var score = 0
var session_coins = 0

var level = 1
var next_level_score = 200            #punti necessari per primo LevelUp

# semplice lista di testi per i potenziamenti
var all_upgrades = [
	"Multishot (+1 extra laser)",
	"Rapid Fire (+25% fire rate)",
	"Turbo Engine (+15% speed)",
	"Nano Repair (+30 HP)"
]

#variabili per fightmode
var stage = 1
var kills_in_stage = 0
var kills_needed = 15
var boss_active = false


func _ready():
	get_tree().paused = false
	game_over_panel.visible = false
	levelup_panel.visible = false
	pause_panel.visible = false
	boss_bar.visible = false
	
	max_hp = 100 + (GameData.upg_hp_level * 20)
	hp = max_hp
	update_ui()
	
	#collega il segnale del danno del giocatore
	player.player_hit.connect(_on_player_hit)
	
	player.dash_cooldown_updated.connect(_on_dash_cooldown_updated)
	_on_dash_cooldown_updated(true)
	spawn_loop()


func update_ui():
	hp_label.text = "HP: " + str(hp)
	score_label.text = "SCORE: " + str(score)
	session_coins_label.text = "COINS: +" + str(session_coins)
	tek_label.text = "[1] Nuke: " + str(GameData.nuke_charges) + " | [2] Overdrive: " + str(GameData.overdrive_charges)
	
	if GameData.game_mode == "fight":
		if boss_active == true:
			level_label.text = "STAGE "+ str(stage) + " - BOSS!"
		else:
			level_label.text = "STAGE " + str(stage) + " (" + str(kills_in_stage) + " | " + str(kills_needed) + ")"
	
	else:
		level_label.text = "LEVEL " + str(level)


func _on_player_hit(damage):
	hp -= damage
	shake_strength = 18
	
	if hp < 0:
		hp = 0
	update_ui()
	
	if hp == 0:
		trigger_game_over()


func _on_dash_cooldown_updated(is_ready):
	if is_ready:
		dash_label.text = "DASH: READY"
		dash_label.modulate = Color(0.0, 0.997, 0.0, 1.0)
	
	else:
		dash_label.text = "DASH: CHARGING..."
		dash_label.modulate = Color(1,1,1)


func trigger_game_over():
	game_over_panel.visible = true
	get_tree().paused = true                #mette in pausa tutta l'azione di gioco


func _on_enemy_died(points, coins):
	score += points
	var multiplier = 1 + (GameData.upg_coin_magnet_level * .2)       #calcola col moltiplicatore delle monete la quantita delle monete
	var tot_coins = roundi(coins * multiplier)
	
	session_coins += tot_coins
	GameData.coins += tot_coins
	
	if score > GameData.high_score:
		GameData.high_score = score
	GameData.save_data()
	
	shake_strength = 6
	
	update_ui()
	
	#ogni volta che fa punti riduce l'attesa(min 0.45 sec)
	spawn_delay = max(.45, spawn_delay - .015)
	
	if score >= next_level_score:
		trigger_level_up()
	
	if GameData.game_mode == "fight" and not boss_active:
		kills_in_stage += 1
		update_ui()
		
		if kills_in_stage >= kills_needed:
			spawn_boss()

func trigger_level_up():
	level += 1
	#aumenta la soglia per il liv successivo
	next_level_score += 200 + (level * 50)
	update_ui()
	
	#mescola i potenziamenti e prende i primi 3
	var pool = all_upgrades.duplicate()
	pool.shuffle()
	
	for i in range(3):
		upgbuttons[i].text = pool[i]
	
	levelup_panel.visible = true
	get_tree().paused = true


func select_upgrade(choice_index: int):
	var chosen = upgbuttons[choice_index].text
	
	if chosen == "Nano Repair (+30 HP)":
		hp = min(max_hp, hp + 30)
		update_ui()
	elif chosen == "Multishot (+1 extra laser)":
		player.apply_upgrade("multishot")
	elif chosen == "Rapid Fire (+25% fire rate)":
		player.apply_upgrade("firerate")
	elif chosen == "Turbo Engine (+15% speed)":
		player.apply_upgrade("speed")
	
	levelup_panel.visible = false
	get_tree().paused = false
	spawn_loop()                    #riavvia il ciclo di spawn(si era fermato durante il freeze)


func _on_upgbutton_1_pressed() -> void:
	select_upgrade(0)


func _on_upgbutton_2_pressed() -> void:
	select_upgrade(1)


func _on_upgbutton_3_pressed() -> void:
	select_upgrade(2)


func _process(delta):
	if shake_strength > 0:
		shake_strength -= 40 * delta
		camera.offset = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
	else:
		shake_strength = 0
		camera.offset = Vector2.ZERO


func spawn_loop():
	while not get_tree().paused:
		await get_tree().create_timer(spawn_delay).timeout
		
		if get_tree().paused:
			return
		
		if not boss_active:
			spawn_enemy()


func spawn_enemy():
	#estrae a sorte quale nemico far apparire
	var roll = randf()
	var chosen_scene = enemy_basic
	
	if roll < 0.12:
		chosen_scene = enemy_slow     #12% di probabilità per enemy lento
	elif roll < 0.26:
		chosen_scene = enemy_sniper        #14% di probabilità per enemy sniper
	elif roll < 0.40:
		chosen_scene = enemy_splitter         #14% di probabilità per enemy splitter
	elif roll < 0.65:
		chosen_scene = enemy_fast      #25% di probabilità per enemy veloce
	
	var enemy = chosen_scene.instantiate()
	enemy.enemy_died.connect(_on_enemy_died)         #collega il segnale di morte del singolo nemico per aumentare i punti
	
	#sceglie un lato casuale dello schermo da cui far entrare il nemico
	var viewport_size = get_viewport_rect().size
	var existing_enemies = get_tree().get_nodes_in_group("enemies")
	var found_free_spot = false
	var spawn_pos = Vector2.ZERO
	
	#prova fino a 10 volte di trovare spazio da enemies di 200px
	for attempt in range(10):
		var side = randi() % 4
		
		if side == 0:                                #sopra
			spawn_pos = Vector2(randf_range(0, viewport_size.x), -200)
		elif side == 1:                               #sotto
			spawn_pos = Vector2(randf_range(0, viewport_size.x), viewport_size.y + 200)
		elif side == 2:                            #sinistra
			spawn_pos = Vector2(-200, randf_range(0, viewport_size.y))
		else:                                       #destra
			spawn_pos = Vector2(viewport_size.x + 200, randf_range(0, viewport_size.y))
		
		#controlla se è troppo vicino ad un altro
		var too_close = false
		
		for other in existing_enemies:
			if is_instance_valid(other) and spawn_pos.distance_to(other.global_position) < 300:
				too_close = true
				break
		
		if too_close == false:
			found_free_spot = true
			break
	
	#se i bordi son pieni di enemies, lo spawna un po piu indietro di 400px
	if not found_free_spot:
		var side = randi() % 4
		
		if side == 0:                                #sopra
			spawn_pos = Vector2(randf_range(0, viewport_size.x), -400)
		elif side == 1:                               #sotto
			spawn_pos = Vector2(randf_range(0, viewport_size.x), viewport_size.y + 400)
		elif side == 2:                            #sinistra
			spawn_pos = Vector2(-400, randf_range(0, viewport_size.y))
		else:                                       #destra
			spawn_pos = Vector2(viewport_size.x + 400, randf_range(0, viewport_size.y))
	
	enemy.global_position = spawn_pos
	add_child(enemy)


#si attiva quando premi il pulsante "restart" nel pannello Game Over
func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _unhandled_input(event):
	if event.is_action_pressed("pause") and not game_over_panel.visible and not levelup_panel.visible:
		toggle_pause()
	
	if not get_tree().paused:
		if event.is_action_pressed("use_nuke") and GameData.nuke_charges > 0:
			use_nuke()
		elif event.is_action_pressed("use_overdrive") and GameData.overdrive_charges > 0:
			use_overdrive()


func toggle_pause():
	var is_paused = not get_tree().paused
	get_tree().paused = is_paused
	pause_panel.visible = is_paused
	
	if not is_paused:
		spawn_loop()           #riavvia spawn quando esci da pause


func _on_resume_pressed() -> void:
	toggle_pause()


func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


#-------------------------------- BLOCCO BOSS(FIGHT MODE)
func spawn_boss():
	boss_active = true
	update_ui()
	
	var boss = boss_scene.instantiate()
	
	#varia vita/premi in base a stage attuale
	boss.max_hp = 80 * stage
	boss.score_value = 500 + ((stage -1) * 50)
	boss.coin_value = 50 + ((stage -1) * 20)
	
	boss.boss_hp_changed.connect(_on_boss_hp_changed)
	boss.boss_died.connect(_on_boss_died)
	
	#calcolo delle variabili dei colpi
	var bonus_steps = int((stage -1) / 2.0)    #ogni 2 stage aggiunge uno scatto(un bonus step)
	
	boss.radial_bullets = min(12, 8 + bonus_steps)     #massimo di 12 colpi, da 8 aggiunge 1 ogni scatto
	boss.bullet_damage = 15 + (bonus_steps * 5)      #aggiunge 5 di danno ogni scatto
	
	#entrata di boss
	var viewport_size = get_viewport_rect().size
	boss.global_position = Vector2(viewport_size.x/2, -60)
	
	add_child.call_deferred(boss)
	
	boss_bar.max_value = boss.max_hp
	boss_bar.value = boss.max_hp
	boss_bar.visible = true


func _on_boss_hp_changed(current_hp, boss_max_hp):
	boss_bar.max_value = boss_max_hp
	boss_bar.value = current_hp


func _on_boss_died(points,coins):
	boss_active = false
	boss_bar.visible = false
	shake_strength = 25
	
	#assegnazione punti|monete
	score += points
	var bonus_multiplier = 1 + (GameData.upg_coin_magnet_level * 0.2)
	var tot_coins = roundi(coins * bonus_multiplier)
	
	session_coins += tot_coins
	GameData.coins += tot_coins
	
	if score > GameData.high_score:
		GameData.high_score = score
	
	#stage successivo
	stage += 1
	
	#da la moneta stage al player per il tek shop
	GameData.stage_credits += 1
	
	if stage > GameData.max_stage:
		GameData.max_stage = stage
		
	GameData.save_data()
	
	kills_in_stage = 0
	kills_needed += 5
	update_ui()

func use_nuke():
	GameData.nuke_charges -= 1
	GameData.save_data()
	update_ui()
	shake_strength = 35
	
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and enemy.has_method("take_damage"):
			if enemy.name.contains("boss"):
				enemy.take_damage(100)
			else:
				enemy.take_damage(9999)


func use_overdrive():
	GameData.overdrive_charges -= 1
	GameData.save_data()
	update_ui()
	player.activate_overdrive()
