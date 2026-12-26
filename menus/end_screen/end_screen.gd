extends Control


@onready var _main_menu_btn = $Panel/MarginContainer/VBoxContainer/CenterContainer/VBoxContainer/MainMenu
@onready var _desktop_btn = $Panel/MarginContainer/VBoxContainer/CenterContainer/VBoxContainer/Desktop

func _ready() -> void:
	_main_menu_btn.connect('pressed', _exit_to_main_menu)
	_desktop_btn.connect('pressed', _exit_to_desktop)

func _exit_to_main_menu():
	Global.main_root.add_child(preload("res://menus/main_menu.tscn").instantiate())
	Global.game_root.queue_free()
	Global.game_root = null

func _exit_to_desktop():
	get_tree().quit()
