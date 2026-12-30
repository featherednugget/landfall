extends Control
class_name PlayerUI

@export var pause_menu : Control
@export var cursor: Control
@export var _settings_scene:PackedScene 
@export var _database_scene:PackedScene

@onready var _continue_btn := $PauseMenu/CenterContainer/VBoxContainer/Continue
@onready var _settings_btn := $PauseMenu/CenterContainer/VBoxContainer/Settings
@onready var _database_btn := $PauseMenu/CenterContainer/VBoxContainer/Database
@onready var _main_menu_btn := $PauseMenu/CenterContainer/VBoxContainer/MainMenu
@onready var _desktop_btn := $PauseMenu/CenterContainer/VBoxContainer/Desktop
@onready var o_title :Label= $MarginContainer/Objectives/Title
@onready var o_desc :RichTextLabel= $MarginContainer/Objectives/Description
@onready var o_banner := $MarginContainer/ObjectivesBanner
@onready var _coordinates_display := $MarginContainer/Coordinates
@onready var _build_menu := $MarginContainer/BuildMenu
@onready var _world_map := $WorldMap
@onready var _health_bar:ProgressBar = $MarginContainer/HealthBar

@onready var _wave_label:=$MarginContainer/WaveLabel
@onready var _enemy_label:=$MarginContainer/EnemyLabel


@export var _player_inventory_panel : Panel
@export var _player_inventory : InventoryUI

@onready var _production_ui:ProductionUI = $ProductionUI

@onready var _tooltip:= $Tooltip
@onready var _tooltip_label:= $Tooltip/MarginContainer/VBoxContainer/Label
@onready var _tooltip_content:= $Tooltip/MarginContainer/VBoxContainer/RichTextLabel

@onready var _interaction_prompts:=$InteractionPrompts

var open_menus = Global.game.open_menus

var interaction_prompt_registry = {}

func _ready()-> void:
	## On scene instantiate
	GlobalInput.add_interaction_prompt.connect(_add_interaction_prompt)
	GlobalInput.remove_interaction_prompt.connect(_remove_interaction_prompt)
	
	Global.game.player_loaded.connect(player_setup)
	
	GlobalInput.show_cursor.connect(cursor.show)
	GlobalInput.hide_cursor.connect(cursor.hide)

	_continue_btn.connect('pressed', _toggle_pause_menu)
	_settings_btn.connect('pressed', _open_settings)
	_database_btn.connect('pressed', _open_database)
	_main_menu_btn.connect('pressed', _exit_to_main_menu)
	_desktop_btn.connect('pressed', _exit_to_desktop)
	o_banner.hide()
	Global.game.objectives_director.connect('objective_updated', _update_objectives)

	_wave_label.text = ''
	_enemy_label.text = ''

func setup() -> void:
	## After player
	Global.game.player.ui = self
	
	pause_menu.hide()
	GlobalInput.connect('toggle_pause_menu', _toggle_pause_menu)
	
	
	_build_menu.hide()
	GlobalInput.connect('toggle_build_mode', _toggle_build_menu)

	_production_ui.hide()
	GlobalInput.connect('open_production_ui', _open_production_ui)
	
	_player_inventory_panel.hide()
	GlobalInput.toggle_player_inventory.connect(_toggle_player_inventory)
	_player_inventory.setup(Global.game.player.inventory)
	
	GlobalInput.connect('close_menu', _close_top_menu)
	
	GlobalInput.open_map.connect(_open_world_map)
	
	GlobalInput.update_tooltip.connect(_update_tooltip)
	GlobalInput.show_tooltip.connect(_tooltip.show)
	GlobalInput.hide_tooltip.connect(_tooltip.hide)
	_tooltip.hide()
	

func player_setup():
	Global.game.player.health_component.damaged.connect(_on_damage)
	_health_bar.max_value = Global.game.player.health_component.max_health
	_health_bar.value = Global.game.player.health_component.health

func _process(_delta: float) -> void:
	cursor.position = get_window().get_mouse_position()
	if Global.game.player.node:
		_coordinates_display.text = str(round(Global.game.player.node.global_position))
	if Global.game.enemy_wave_director.spawning_enemies:
		_wave_label.text = "Wave spawns in %s" % int(Global.game.enemy_wave_director.wave_timer.time_left)
		_enemy_label.text = "%s Enemies Remaining" % get_tree().get_node_count_in_group('enemy')
	if _tooltip.visible:
		_tooltip.position = get_viewport().get_mouse_position()

func _on_damage():
	_health_bar.value = Global.game.player.health_component.health

func _close_top_menu():
	var m = open_menus.pop_back()
	if m:
		m.hide()

func _open_database():
	Global.main_root.add_child(_database_scene.instantiate())
	Global.update_view_mode(Global.ViewModes.EXTERNAL_UI)

func _open_production_ui(structure:Structure):
	open_menus.append(_production_ui)
	_production_ui.setup(structure)
	_production_ui.show()

func _toggle_build_menu(on:bool)->void:
	if on:
		_build_menu.show()
	else:
		_build_menu.hide()

func _open_settings():
	Global.main_root.add_child(_settings_scene.instantiate())
	Global.update_view_mode(Global.ViewModes.EXTERNAL_UI)

func _toggle_player_inventory(open:bool):
	if open:
		_player_inventory_panel.show()
		open_menus.append(_player_inventory_panel)
	else:
		_player_inventory_panel.hide()
		open_menus.erase(_player_inventory_panel)
	

func _update_objectives(title:String, desc: String):
	AudioManager.play_sfx(preload("res://assets/audio/ping_1.mp3"))
	print('[OBJECTIVE] Recieved "%s":"%s"'%[title, desc])
	o_title.text = title
	o_desc.text = ""
	o_desc.append_text(desc)
	o_title.label_settings.font_color = Color.RED
	await get_tree().create_timer(0.1).timeout
	o_title.label_settings.font_color = Color.WHITE
	await get_tree().create_timer(0.1).timeout
	o_title.label_settings.font_color = Color.RED
	await get_tree().create_timer(0.1).timeout
	o_title.label_settings.font_color = Color.WHITE
	await get_tree().create_timer(0.1).timeout
	o_title.label_settings.font_color = Color.RED
	await get_tree().create_timer(0.1).timeout
	o_title.label_settings.font_color = Color.WHITE
	await get_tree().create_timer(0.1).timeout

	#o_banner.show()
	#await get_tree().create_timer(1).timeout
	#o_banner.hide()

func _toggle_pause_menu():
	if pause_menu.is_visible_in_tree():
		Global.update_view_mode(Global.ViewModes.NORMAL)
		pause_menu.hide()
	else:
		Global.update_view_mode(Global.ViewModes.GUI)
		pause_menu.show()

func _exit_to_main_menu():
	Global.exit_game_to_main_menu()

func _exit_to_desktop():
	get_tree().quit()

func _open_world_map():
	_world_map.show()
	open_menus.append(_world_map)

func _update_tooltip(label, content):
	_tooltip_label.text = label
	_tooltip_content.parse_bbcode(content)

func _add_interaction_prompt(source, content:String):
	var prompt = Label.new()
	prompt.text = content
	interaction_prompt_registry.set(source, prompt)
	_interaction_prompts.add_child(prompt)
	
func _remove_interaction_prompt(source):
	var prompt = interaction_prompt_registry.get(source)
	if prompt:
		prompt.queue_free()
		interaction_prompt_registry.erase(source)
