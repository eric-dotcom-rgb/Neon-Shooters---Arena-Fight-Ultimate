extends Node

var high_score = 0
var coins = 0
var game_mode = "arcade"

var max_stage = 1
var stage_credits = 0

var tek_shop_intro_seen = false

#livelli di potenziamenti dello shop
var upg_hp_level = 0
var upg_damage_level = 0
var upg_speed_level = 0
var upg_coin_magnet_level = 0

#potenziamenti del tech shop 
var drone_count = 0
var nuke_charges = 0
var overdrive_charges = 0

func _ready():
	load_data()


func save_data():
	var config = ConfigFile.new()
	config.set_value("player", "high_score", high_score)
	config.set_value("player", "coins", coins)
	config.set_value("player", "max_stage", max_stage)
	config.set_value("player", "stage_credits", stage_credits)
	config.set_value("upgrades", "hp", upg_hp_level)
	config.set_value("upgrades", "damage", upg_damage_level)
	config.set_value("upgrades", "speed", upg_speed_level)
	config.set_value("upgrades", "coin_magnet", upg_coin_magnet_level)
	config.set_value("tech", "drones", drone_count)
	config.set_value("tech", "nukes", nuke_charges)
	config.set_value("tech", "overdrive", overdrive_charges)
	config.set_value("settings", "tek_shop_intro_seen", tek_shop_intro_seen)
	config.save("user://gamedata-neonshooters.cfg")

func load_data():
	var config = ConfigFile.new()
	
	if config.load("user://gamedata-neonshooters.cfg") == OK:
		high_score = config.get_value("player", "high_score", 0)
		coins = config.get_value("player", "coins", 0)
		max_stage = config.get_value("player", "max_stage", 1)
		stage_credits = config.get_value("player", "stage_credits", 0)
		upg_hp_level = config.get_value("upgrades", "hp", 0)
		upg_damage_level = config.get_value("upgrades", "hp", 0)
		upg_speed_level = config.get_value("upgrades", "speed", 0)
		upg_coin_magnet_level = config.get_value("upgrades", "coin_magnet", 0)
		drone_count = config.get_value("tech", "drones", 0)
		nuke_charges = config.get_value("tech", "nukes", 0)
		tek_shop_intro_seen = config.get_value("settings", "tek_shop_intro_seen", false)
		overdrive_charges = config.get_value("tech", "overdrive", 0)
