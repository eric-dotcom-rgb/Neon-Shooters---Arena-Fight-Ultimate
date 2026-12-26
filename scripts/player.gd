extends CharacterBody2D

@onready var muzzle = $muzzle

@export var immunity_time = .4

signal player_hit                       #segnale personalizzato che avvisa l'Arena quando prende danno

var speed = 350.0
var fire_rate = 0.2                   #secondi di attesa tra un colpo e l'altro
var bullet_count = 1 # Numero di laser sparati contemporaneamente
var can_shoot = true
var is_invulnerable = false

var bullet_scene = preload("res://scenes/bullet.tscn")



func _ready():
	speed += GameData.upg_speed_level * 30


func _physics_process(_delta):
	var direction = Input.get_vector("left", "right", "up", "down")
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
	modulate.a = 1
	is_invulnerable = false
