extends CharacterBody2D

signal enemy_died(points, coins)

@export var speed= 110
@export var hp = 4
@export var score_value = 25
@export var coin_value = 2

@onready var visuals = $visuals
var explosion_scene = preload("res://scenes/explosion.tscn")
var mini_enemy_scene = preload("res://scenes/mini enemy.tscn")

var player = null
var original_colors = []


func _ready():
	player = get_tree().current_scene.find_child("player", true, false)
	
	for polygons in visuals.get_children():
		if polygons is Polygon2D:
			original_colors.append(polygons.color)


func _physics_process(_delta: float) -> void:
	if player != null:
		var direction = global_position.direction_to(player.global_position)
		velocity = direction * speed
		move_and_slide()
		look_at(player.global_position)


func take_damage(amount):
	hp -= amount
	
	if hp <= 0:
		var exp_instance = explosion_scene.instantiate()
		exp_instance.global_position = global_position
		
		if original_colors.size() > 0:
			exp_instance.color = original_colors[0]
		
		get_tree().current_scene.add_child.call_deferred(exp_instance)
		
		spawn_splits()
		
		enemy_died.emit(score_value, coin_value)
		queue_free()
		return
	
	for polygons in visuals.get_children():
		if polygons is Polygon2D:
			polygons.color = Color(5,5,5)
	
	await get_tree().create_timer(0.1).timeout
	
	if is_instance_valid(visuals):
		var polygons = visuals.get_children()
		
		for i in range(polygons.size()):
			if polygons[i] is Polygon2D and i < original_colors.size():
				polygons[i].color = original_colors[i]


func spawn_splits():
	var offsets = [Vector2(-150, -90), Vector2(150, 90)]
	
	for offset in offsets:
		var mini_enemy = mini_enemy_scene.instantiate()
		mini_enemy.global_position = global_position + offset
		
		mini_enemy.scale = Vector2(.75, .75)         #li mette in scala per farli un po piu piccoli
		
		#collega i punti ai mini enemies
		var arena = get_tree().current_scene
		
		if arena.has_method("_on_enemy_died"):
			mini_enemy.enemy_died.connect(arena._on_enemy_died)
		
		arena.add_child.call_deferred(mini_enemy)
