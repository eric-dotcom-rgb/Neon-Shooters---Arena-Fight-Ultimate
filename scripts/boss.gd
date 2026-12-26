extends CharacterBody2D

signal boss_died(points, coins)
signal boss_hp_changed(current_hp, max_hp)

@export var speed = 75
@export var max_hp = 80
@export var score_value = 500
@export var coin_value = 50

@onready var visuals = $visuals

var explosion_scene = preload("res://scenes/explosion.tscn")
var bullet_boss = preload("res://scenes/bullet boss.tscn")

var hp = 80
var player = null
var original_colors = []

#colpo boss variabili
var radial_bullets = 8
var bullet_damage = 15

func _ready() -> void:
	hp = max_hp
	player = get_tree().current_scene.find_child("player", true, false)
	
	for polygons in visuals.get_children():
		if polygons is Polygon2D:
			original_colors.append(polygons.color)
	
	attack_loop()


func _physics_process(delta: float) -> void:
	if player != null:
		var direction = global_position.direction_to(player.global_position)
		velocity = direction * speed
		move_and_slide()
		rotation += 0.5 * delta


func attack_loop():
	while hp > 0:
		await get_tree().create_timer(2.5).timeout
		
		if hp <= 0 or get_tree().paused:
			continue
		
		shoot_radial(radial_bullets)


func take_damage(amount):
	hp -= amount
	boss_hp_changed.emit(hp, max_hp)
	
	if hp <= 0:
		#proiettili alla morte
		shoot_radial(radial_bullets *2)
		
		for i in range(3):
			var exp_instance = explosion_scene.instantiate()
			exp_instance.global_position = global_position + Vector2(randf_range(-30, 30), randf_range(-30,30))
			
			if original_colors.size() > 0:
				exp_instance.color = original_colors[0]
			get_tree().current_scene.add_child(exp_instance)
		
		boss_died.emit(score_value, coin_value)
		queue_free()
		return
	
	for polygons in visuals.get_children():
		if polygons is Polygon2D:
			polygons.color = Color(5,5,5)
	
	await get_tree().create_timer(.1).timeout
	
	if is_instance_valid(visuals):
		var polygons = visuals.get_children()
		
		for i in range(polygons.size()):
			if polygons[i] is Polygon2D and i < original_colors.size():
				polygons[i].color = original_colors[i]



func shoot_radial(bullet_count = 8):
	var angle_step = 360.0/bullet_count
	
	for i in range(bullet_count):
		var b = bullet_boss.instantiate()
		b.global_position = global_position
		b.rotation_degrees = i * angle_step
		b.damage = bullet_damage
		get_tree().current_scene.add_child.call_deferred(b)
