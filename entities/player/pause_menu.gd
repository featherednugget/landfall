extends ColorRect

@onready var _continue_btn := 	$CenterContainer/VBoxContainer/Continue
@onready var _settings_btn := 	$CenterContainer/VBoxContainer/Settings
@onready var _database_btn := 	$CenterContainer/VBoxContainer/Database
@onready var _main_menu_btn := 	$CenterContainer/VBoxContainer/MainMenu
@onready var _desktop_btn := 	$CenterContainer/VBoxContainer/Desktop

func _ready() -> void:
	_continue_btn.connect('pressed', _toggle_pause_menu)
	_settings_btn.connect('pressed', _open_settings)
	_database_btn.connect('pressed', _open_database)
	_main_menu_btn.connect('pressed', _exit_to_main_menu)
	_desktop_btn.connect('pressed', _exit_to_desktop)
	hide()
	GlobalInput.connect('toggle_pause_menu', _toggle_pause_menu)

func _open_database():
	Global.main_root.add_child(load('res://menus/database/database_ui.tscn').instantiate())
	Global.update_view_mode(Global.ViewModes.EXTERNAL_UI)
	
func _open_settings():
	Global.main_root.add_child(load("res://menus/settings/settings.tscn").instantiate())
	Global.update_view_mode(Global.ViewModes.EXTERNAL_UI)

func _toggle_pause_menu():
	if is_visible_in_tree():
		Global.update_view_mode(Global.ViewModes.NORMAL)
		hide()
	else:
		Global.update_view_mode(Global.ViewModes.GUI)
		show()

func _exit_to_main_menu():
	Global.exit_game_to_main_menu()

func _exit_to_desktop():
	get_tree().quit()
