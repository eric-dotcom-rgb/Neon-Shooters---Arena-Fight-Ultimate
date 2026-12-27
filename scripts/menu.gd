extends Control

@onready var stats_label = $stats

func _ready():
	get_tree().paused = false
	stats_label.text = "Best Score: " + str(GameData.high_score) + "\n\nBest Stage: " + str(GameData.max_stage) + " \n\nCoins: " + str(GameData.coins)


func _on_arcade_pressed() -> void:
	GameData.game_mode = "arcade"
	get_tree().change_scene_to_file("res://scenes/arena.tscn")


func _on_fight_pressed() -> void:
	GameData.game_mode = "fight"
	get_tree().change_scene_to_file("res://scenes/arena.tscn")


func _on_upgshop_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/upgshop.tscn")


func _on_tekshop_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/tek_shop.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
