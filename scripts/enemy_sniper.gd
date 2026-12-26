extends CharacterBody2D

signal enemy_died(points,coins)

@export var speed = 130
@export var hp = 3
@export var score_value = 30
@export var coin_value = 3
@export var stop_distance = 320    #Distanza dal player a cui si ferma a sparare

@onready var visuals = $visuals
var explosion_scene = preload("res://scenes/explosion.tscn")
var bullet_sniper_scene = preload("res://scenes/bullet sniper.tscn")

var player = null
var original_colors = []


func _ready():
	player = get_tree().current_scene.find_child("player", true, false)
	
	for polygons in visuals.get_children():
		if polygons is Polygon2D:
			original_colors.append(polygons.color)
	
	shoot_loop()


func _physics_process(_delta: float) -> void:
	if player != null:
		look_at(player.global_position)
		var dist = global_position.distance_to(player.global_position)
		
		#va avanti finche non raggiunge la distanza
		if dist > stop_distance:
			var direction = global_position.direction_to(player.global_position)
			velocity = direction * speed
			move_and_slide()
		else:
			velocity = Vector2.ZERO


func shoot_loop():
	while hp > 0:
		await get_tree().create_timer(2).timeout
		
		if hp <=0 or get_tree().paused or player == null:
			continue
		
		#spara solo se è entrato nello schermo
		if get_viewport_rect().has_point(global_position):
			var b = bullet_sniper_scene.instantiate()
			b.global_position = global_position
			b.global_rotation = global_rotation
			b.damage = 10
			get_tree().current_scene.add_child.call_deferred(b)     #la riga fa comparire l'oggetto in modo sicuro


func take_damage(amount):
	hp -= amount
	
	if hp <= 0:
		var exp_instance = explosion_scene.instantiate()
		exp_instance.global_position = global_position
		
		if original_colors.size() > 0:
			exp_instance.color = original_colors[0]
		
		get_tree().current_scene.add_child.call_deferred(exp_instance)         #la riga fa comparire l'oggetto in modo sicuro
		
		enemy_died.emit(score_value, coin_value)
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
