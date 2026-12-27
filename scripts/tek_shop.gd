extends Control

@onready var title_label = $title
@onready var text = $text
@onready var left_button = $leftbutton
@onready var right_button = $rightbutton
@onready var card_panel = $cardpanel
@onready var item = $cardpanel/VBoxContainer/item
@onready var item_description = $cardpanel/VBoxContainer/desc
@onready var item_bar = $cardpanel/VBoxContainer/itembar
@onready var buy_button = $cardpanel/VBoxContainer/buy
@onready var credits_label = $creditslabel
@onready var menu_button = $menu

@onready var fade_overlay = $fadeoverlay
@onready var fade_text = $fadeoverlay/fadetext

#indice del cardpanel(0:drone, 1:nuke, 2:overdrive)
var current_index = 0
var tot_items = 3

#stili per la barra(SOLO cosa fanno)
var bar_style_green = StyleBoxFlat.new()
var bar_style_red = StyleBoxFlat.new()

func _ready() -> void:
	#colora la barra in base alla var prendendo lo stile esistente di fill
	var base_fill = item_bar.get_theme_stylebox("fill")
	
	if base_fill is StyleBoxFlat:
		bar_style_green = base_fill.duplicate()
		bar_style_red = base_fill.duplicate()
	
	bar_style_green.bg_color = Color(0.0, 0.843, 0.0, 1.0)
	bar_style_red.bg_color = Color(1.353, 0.0, 0.0, 1.0)
	
	update_shop_ui()
	
	#controlla se è la prima volta che vedi l intro
	if GameData.tek_shop_intro_seen == false:
		play_cinematic_intro()
	else:
		fade_overlay.visible = false
		fade_text.visible = false


#-------------------------------------------------------SEQUENZA CINEMATOGRAFICA SUPERFIGA
func play_cinematic_intro():
	#nasconde tutto lo shop in modo che nell intro non si vedecosa ce nello shop
	left_button.visible = false
	right_button.visible = false
	menu_button.visible = false
	title_label.visible = false
	credits_label.visible = false
	card_panel.visible = false
	
	if is_instance_valid(text):
		text.visible = false
	
	fade_overlay.visible = true
	fade_overlay.modulate.a = 0.0
	fade_text.visible = true
	fade_text.modulate.a = 0.0
	
	#schermata nera
	var t = create_tween()
	t.tween_property(fade_overlay, "modulate:a", 1.0, 1.0)
	await t.finished
	
	#4 frasi dell effetto
	var phrases = [
		"Are you really prepared for...",
		"...what comes next?",
		"...introducing...",
		"The TEK SHOP"
	]
	
	for phrase in phrases:
		fade_text.text = phrase
		
		#tempo introduzione testo
		var t_in = create_tween()
		t_in.tween_property(fade_text, "modulate:a", 1.0, 0.8)
		await t_in.finished
		
		#tempo leggibile testo
		await get_tree().create_timer(3.0).timeout
		
		#tempo uscita testo
		var t_out = create_tween()
		t_out.tween_property(fade_text, "modulate:a", 0, 0.8)
		await t_out.finished
	
	fade_text.visible = false
	
	#segna come vista la intro
	GameData.tek_shop_intro_seen = true
	GameData.save_data()
	
	#preparazione dei controlli fuori dallo schermo
	var screen_w = get_viewport_rect().size.x
	  
	var orig_left_x = left_button.position.x                                    #a
	var orig_right_x = right_button.position.x                                  #b
	var orig_menu_x = menu_button.position.x                                    #c
	var orig_title_y = title_label.position.y                                   #d
	var orig_credits_y = credits_label.position.y                               #e
	
	left_button.position.x = -200                                               #a
	right_button.position.x = screen_w +200                                     #b
	menu_button.position.x = -250                                               #c
	title_label.position.y = -150                                               #d
	credits_label.position.y = get_viewport_rect().size.y +150                  #e
	card_panel.modulate.a = 0.0                                                 #f
	
	#rimostra tutto lo shop prima del testo finale
	left_button.visible = true
	right_button.visible = true
	menu_button.visible = true
	title_label.visible = true
	credits_label.visible = true
	card_panel.visible = true
	
	if is_instance_valid(text):
		text.visible = true
	
	#dissolvenza finale + animazione delle cose cbe entrano nel coso
	var final_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	final_tween.tween_property(fade_overlay, "modulate:a", 0.0, 1.0)            #x
	final_tween.tween_property(left_button, "position:x", orig_left_x, .9)      #a
	final_tween.tween_property(right_button, "position:x", orig_right_x, .9)    #b
	final_tween.tween_property(menu_button, "position:x", orig_menu_x, .9)     #c
	final_tween.tween_property(title_label, "position:y", orig_title_y, 0.9)    #d
	final_tween.tween_property(credits_label, "position:y", orig_credits_y, .9) #e
	final_tween.tween_property(card_panel, "modulate:a", 1.0, 1.0)              #f
	
	await final_tween.finished
	fade_overlay.visible = false

#--------------------------------------------


#---------------------------------------LOGICA SCHEDE PANEL E BARRA VERDE/ROSSA


func update_shop_ui(animate_bar: bool = false):
	credits_label.text = "Stage Credits: " + str(GameData.stage_credits)
	
	var current_quantity = 0
	var max_quantity = 1
	var cost = 0
	
	#drone che gira
	if current_index == 0:
		item.text = "Orbital Drone"
		item_description.text = "Auto-rotating shield made of drones that protects you from potential enemy threats and bullets"
		current_quantity = GameData.drone_count
		max_quantity = 3
		cost = 10 + (GameData.drone_count *3)
	
	#nuke potente pazza
	elif current_index == 1:
		item.text = "Nuke Grenade"
		item_description.text = "Detonates a massive bomb which shockwave wipes every singular atom of enemy"
		current_quantity = GameData.nuke_charges
		max_quantity = 5
		cost = 3
	
	#overdrive che fa pazzza velocita le arrrrmi
	elif current_index == 2:
		item.text = "Overdrive"
		item_description.text = "Overclocks ship weapons to a concerning 3x rate for a whopping 6 seconds ( 10% of 1 minute :O )"
		current_quantity = GameData.overdrive_charges
		max_quantity = 3
		cost = 5
	
	item_bar.max_value = max_quantity
	
	#fa animazione se non hai ancora comprato, altrimenti mostra barra a seconda della qtita comprata
	if animate_bar:
		var bar_tween = create_tween()
		bar_tween.tween_property(item_bar, "value", float(current_quantity), .25)
	else:
		item_bar.value = current_quantity
	
	if current_quantity >= max_quantity:
		item_bar.add_theme_stylebox_override("fill", bar_style_red)
		buy_button.text = "MAX QUANTITY ( " + str(current_quantity) + " | " + str(max_quantity) + " )"
		buy_button.disabled = true
	else:
		item_bar.add_theme_stylebox_override("fill", bar_style_green)
		buy_button.text = "UPGRADE ( " + str(current_quantity) + " | " + str(max_quantity) + " ) - " + str(cost) + " Credits"
		buy_button.disabled = GameData.stage_credits < cost

#------------------------------------



#----------bottoni destra sinistra di scorrimento infiniti
func _on_leftbutton_pressed() -> void:
	current_index = (current_index - 1 + tot_items) % tot_items
	update_shop_ui(false)


func _on_rightbutton_pressed() -> void:
	current_index = (current_index + 1 + tot_items) % tot_items
	update_shop_ui(false)

#----------------

func _on_buy_pressed() -> void:
	if current_index == 0:
		var cost = 10 + (GameData.drone_count * 3)
		
		if GameData.drone_count < 3 and GameData.stage_credits >= cost:
			GameData.stage_credits -= cost
			GameData.drone_count += 1
	
	elif current_index == 1:
		if GameData.nuke_charges < 5 and GameData.stage_credits >= 3:
			GameData.stage_credits -= 3
			GameData.nuke_charges += 1
	
	elif current_index == 2:
		if GameData.overdrive_charges < 3 and GameData.stage_credits >= 5:
			GameData.stage_credits -= 5
			GameData.overdrive_charges += 1
	
	GameData.save_data()
	update_shop_ui(true)


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
