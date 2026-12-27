extends CharacterBody2D

@onready var muzzle = $muzzle
@onready var visuals = $visuals
@onready var drone_orbit = $"drone orbit"

@export var immunity_time = 0.4

signal player_hit                           #segnale personalizzato che avvisa l'Arena quando prende danno
signal dash_cooldown_updated(can_dash_now)     #segnale per dire all ui se il dash è disponibile

var speed = 350.0
var dash_speed = 1100.0
var dash_duration = 0.2
var dash_cooldown = 15.0
var fire_rate = 0.2                   #secondi di attesa tra un colpo e l'altro
var bullet_count = 1                  #numero di laser sparati contemporaneamente
var can_shoot = true
var is_invulnerable = false
var is_dashing = false
var can_dash = true
var drone_angle = 0.0

var is_overdrive = false

var bullet_scene = preload("res://scenes/bullet.tscn")
var drone_scene = preload("res://scenes/drone.tscn")


func _ready():
	speed += GameData.upg_speed_level * 30
	spawn_drones()


func spawn_drones():
	#crea i droni comprati nello shop
	var count = GameData.drone_count
	
	if count <= 0:
		return
	
	var orbit_radius = 250.0      #distanza dei droni dal centro della navicella
	
	for i in range(count):
		var d = drone_scene.instantiate()
		var angle = (360.0 / count) * i
		d.position = Vector2.RIGHT.rotated(deg_to_rad(angle)) * orbit_radius
		drone_orbit.add_child(d)


func activate_overdrive():
	if is_overdrive:
		return
	
	is_overdrive = true
	var old_fire_rate = fire_rate
	fire_rate = fire_rate /3
	modulate = Color(0.651, 0.63, 0.114, 1.0)
	
	await get_tree().create_timer(6).timeout
	fire_rate = old_fire_rate
	modulate = Color(1,1,1)
	is_overdrive = false


func _physics_process(_delta):
	drone_angle += 3.5 * _delta
	drone_orbit.global_rotation = drone_angle
	
	var direction = Input.get_vector("left", "right", "up", "down")
	
	if Input.is_action_just_pressed("dash") and can_dash:
		start_dash(direction)
	
	if not is_dashing:
		velocity = direction * speed
	
	move_and_slide()
	
	look_at(get_global_mouse_position())
	
	#spara finché tieni premuto il tasto sinistro del mouse
	if Input.is_action_pressed("shoot") and can_shoot:
		shoot()


func shoot():
	can_shoot = false
	
	#crea un nuovo proiettile nella posizione e rotazione della punta della navicella
	var start_deg = rotation_degrees - (5.0 * (bullet_count - 1))
	
	for i in range(bullet_count):
		var b = bullet_scene.instantiate()
		b.global_position = muzzle.global_position
		b.rotation_degrees = start_deg + (i * 10.0)
		get_tree().current_scene.add_child(b)
	
	#aspetta il tempo di ricarica prima del prossimo colpo
	await get_tree().create_timer(fire_rate).timeout
	can_shoot = true


func start_dash(move_dir):
	can_dash = false
	is_dashing = true
	is_invulnerable = true
	dash_cooldown_updated.emit(false)
	
	#se il player è fermo fa dash verso mouse
	var dash_dir = move_dir
	
	if dash_dir == Vector2.ZERO:
		dash_dir = Vector2.RIGHT.rotated(global_rotation)
	
	velocity = dash_dir * dash_speed
	modulate = Color(2, 2, 3)
	
	for i in range(4):
		spawn_ghost()
		await get_tree().create_timer(dash_duration).timeout
	
	#durata dello scatto
	is_dashing = false
	is_invulnerable = false
	modulate = Color(1,1,1)
	
	#attesa ricarica
	await get_tree().create_timer(dash_cooldown).timeout
	can_dash = true
	dash_cooldown_updated.emit(true)


func spawn_ghost():
	#duplica nodo visuals
	var ghost = visuals.duplicate()
	ghost.global_position = global_position
	ghost.global_rotation = global_rotation
	ghost.modulate = Color(0.134, 1.769, 1.587, 0.706)
	get_tree().current_scene.add_child(ghost)
	
	#fa scomparire il duplicato
	var tween = create_tween()
	tween.tween_property(ghost, "modulate:a", 0, .2)      #fa sparire il duplicato in trasparenza(modulate a)
	tween.tween_callback(ghost.queue_free)


func apply_upgrade(upgrade_id: String):
	if upgrade_id == "multishot":
		bullet_count += 1
	elif upgrade_id == "firerate":
		fire_rate = max(0.05, fire_rate * 0.75) # Riduce il tempo di ricarica del 25%
	elif upgrade_id == "speed":
		speed += 50.0


#si attiva quando un nemico tocca la Hitbox del giocatore
func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies") and not is_invulnerable:
		player_hit.emit(20)                 #toglie 20 HP
		start_invulnerability()

func start_invulnerability():
	is_invulnerable = true                                                
	modulate.a = 0.4
	await get_tree().create_timer(immunity_time).timeout            #fa immune la navicella per 0.8sec
	
	#ripristina colore da opaco solo se non sta facendo dash
	if not is_dashing:
		modulate.a = 1
		is_invulnerable = false
