extends Control

@onready var coins_label = $coins
@onready var hp_button = $VBoxContainer/HP
@onready var damage_button = $VBoxContainer/DAMAGE
@onready var speed_button = $VBoxContainer/SPEED
@onready var coinmagnet_button = $"VBoxContainer/COIN MAGNET"


func _ready() -> void:
	update_shop_ui()


func update_shop_ui():
	coins_label.text = "Avaiable coins: " + str(GameData.coins)
	
	var hp_cost = get_cost(GameData.upg_hp_level)
	hp_button.text = "Add 20HP to your health! (LEVEL UPGRADE: " + str(GameData.upg_hp_level) + " - COST UPGRADE: " + str(hp_cost) + " coins)"
	hp_button.disabled = GameData.coins < hp_cost
	
	var damage_cost = get_cost(GameData.upg_damage_level)
	damage_button.text = "Add Laser damage by +1! (LEVEL UPGRADE: " + str(GameData.upg_damage_level) + " - COST UPGRADE: " + str(damage_cost) + " coins)"
	damage_button.disabled = GameData.coins < damage_cost
	
	var speed_cost = get_cost(GameData.upg_speed_level)
	speed_button.text = "Add 30% speed to your movement! (LEVEL UPGRADE: " + str(GameData.upg_speed_level) + " - COST UPGRADE: " + str(speed_cost) + " coins)"
	speed_button.disabled = GameData.coins < speed_cost
	
	var coin_magnet_cost = get_cost(GameData.upg_coin_magnet_level)
	coinmagnet_button.text = "Add 20HP to your health! (LEVEL UPGRADE: " + str(GameData.upg_coin_magnet_level) + " - COST UPGRADE: " + str(coin_magnet_cost) + " coins)"
	coinmagnet_button.disabled = GameData.coins < coin_magnet_cost


func get_cost(level):
	return 50 + (level*50)   #parte da 50 coins e aumenta di 50 ogni livello


func _on_hp_pressed() -> void:
	var cost = get_cost(GameData.upg_hp_level)
	
	if GameData.coins >= cost:
		GameData.coins -= cost
		GameData.upg_hp_level += 1
		GameData.save_data()
		update_shop_ui()


func _on_damage_pressed() -> void:
	var cost = get_cost(GameData.upg_damage_level)
	
	if GameData.coins >= cost:
		GameData.coins -= cost
		GameData.upg_damage_level += 1
		GameData.save_data()
		update_shop_ui()


func _on_speed_pressed() -> void:
	var cost = get_cost(GameData.upg_speed_level)
	
	if GameData.coins >= cost:
		GameData.coins -= cost
		GameData.upg_speed_level += 1
		GameData.save_data()
		update_shop_ui()


func _on_coin_magnet_pressed() -> void:
	var cost = get_cost(GameData.upg_coin_magnet_level)
	
	if GameData.coins >= cost:
		GameData.coins -= cost
		GameData.upg_coin_magnet_level += 1
		GameData.save_data()
		update_shop_ui()


func _on_backtomenu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
