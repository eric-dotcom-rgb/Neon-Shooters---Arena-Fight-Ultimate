extends CharacterBody2D

@onready var muzzle = $muzzle

var speed = 350.0
var fire_rate = 0.2                   #secondi di attesa tra un colpo e l'altro
var can_shoot = true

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
