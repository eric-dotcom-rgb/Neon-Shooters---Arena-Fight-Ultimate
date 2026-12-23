extends CharacterBody2D

@onready var muzzle = $muzzle

signal player_hit                       #segnale personalizzato che avvisa l'Arena quando prendi danno

var speed = 350.0
var fire_rate = 0.2                   #secondi di attesa tra un colpo e l'altro
var can_shoot = true
var is_invulnerable = false

#carica la scena del proiettile
var bullet_scene = preload("res://scenes/bullet.tscn")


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
	var b = bullet_scene.instantiate()
	b.global_position = muzzle.global_position
	b.global_rotation = global_rotation
	get_tree().current_scene.add_child(b)
	
	#aspetta il tempo di ricarica prima del prossimo colpo
	await get_tree().create_timer(fire_rate).timeout
	can_shoot = true

#si attiva quando un nemico tocca la Hitbox del giocatore
func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies") and not is_invulnerable:
		player_hit.emit(20) # Toglie 20 HP
		start_invulnerability()

func start_invulnerability():
	is_invulnerable = true
	# Fa lampeggiare la navicella per 0.8 secondi
	modulate.a = 0.4
	await get_tree().create_timer(0.8).timeout
	modulate.a = 1.0
	is_invulnerable = false
