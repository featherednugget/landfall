extends Control


@onready var _main_menu_btn = $Panel/MarginContainer/VBoxContainer/CenterContainer/VBoxContainer/MainMenu
@onready var _desktop_btn = $Panel/MarginContainer/VBoxContainer/CenterContainer/VBoxContainer/Desktop

func _ready() -> void:
	_main_menu_btn.connect('pressed', _exit_to_main_menu)
	_desktop_btn.connect('pressed', _exit_to_desktop)

	$Panel/MarginContainer/VBoxContainer/HBoxContainer/VBoxContainer2/ekp.text = str(Global.game.stats.enemy_killed_by_player)
	$Panel/MarginContainer/VBoxContainer/HBoxContainer/VBoxContainer2/ekt.text = str(Global.game.stats.enemy_killed_by_turrets)
	$Panel/MarginContainer/VBoxContainer/HBoxContainer/VBoxContainer2/ektot.text = str(Global.game.stats.enemy_killed_by_player + Global.game.stats.enemy_killed_by_turrets)
	$Panel/MarginContainer/VBoxContainer/HBoxContainer/VBoxContainer2/pd.text = str(Global.game.stats.deaths)

	

func _exit_to_main_menu():
	Global.exit_game_to_main_menu()

func _exit_to_desktop():
	get_tree().quit()
