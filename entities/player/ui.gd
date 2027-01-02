extends Control
class_name PlayerUI

@export var pause_menu : Control
@export var cursor: Control

@onready var _world_map := $WorldMap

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
	
	GlobalInput.show_cursor.connect(cursor.show)
	GlobalInput.hide_cursor.connect(cursor.hide)
	GlobalInput.connect('close_menu', _close_top_menu)
	
	GlobalInput.open_map.connect(_open_world_map)
	
	GlobalInput.update_tooltip.connect(_update_tooltip)
	GlobalInput.show_tooltip.connect(_tooltip.show)
	GlobalInput.hide_tooltip.connect(_tooltip.hide)
	_tooltip.hide()

	_production_ui.hide()
	GlobalInput.connect('open_production_ui', _open_production_ui)
	

func setup() -> void:
	## After player
	Global.game.player.ui = self
	
	_player_inventory_panel.hide()
	GlobalInput.toggle_player_inventory.connect(_toggle_player_inventory)
	_player_inventory.setup(Global.game.player.inventory)


func _process(_delta: float) -> void:
	cursor.position = get_window().get_mouse_position()
	if _tooltip.visible:
		_tooltip.position = get_viewport().get_mouse_position()

func _close_top_menu():
	var m = open_menus.pop_back()
	if m:
		m.hide()

func _open_production_ui(structure:Structure):
	open_menus.append(_production_ui)
	_production_ui.setup(structure)
	_production_ui.show()

func _toggle_player_inventory(open:bool):
	if open:
		_player_inventory_panel.show()
		open_menus.append(_player_inventory_panel)
	else:
		_player_inventory_panel.hide()
		open_menus.erase(_player_inventory_panel)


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
