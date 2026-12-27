extends Control


@onready var _main_menu_btn = $Panel/MarginContainer/VBoxContainer/CenterContainer/VBoxContainer/MainMenu
@onready var _desktop_btn = $Panel/MarginContainer/VBoxContainer/CenterContainer/VBoxContainer/Desktop

func _ready() -> void:
	_main_menu_btn.connect('pressed', _exit_to_main_menu)
	_desktop_btn.connect('pressed', _exit_to_desktop)

func _exit_to_main_menu():
	Global.exit_game_to_main_menu()

func _exit_to_desktop():
	get_tree().quit()
