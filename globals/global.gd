extends Node

var debug_mode:=true

var is_in_game = false

var main_root : Node
var game: GameRoot

enum ViewModes {
	DISABLED,
	NORMAL,
	BUILD,
	GUI,
	MAP,
	EXTERNAL_UI,
	DRONE_MODIFICATION
}
var previous_view_mode: ViewModes = ViewModes.EXTERNAL_UI
var view_mode: ViewModes = ViewModes.EXTERNAL_UI

signal view_mode_updated(mode: ViewModes)

var previous_mouse_mode : Input.MouseMode
func update_view_mode(mode: ViewModes):
	previous_view_mode = view_mode
	view_mode = mode
	view_mode_updated.emit(mode)

func exit_game():
	#player.node.queue_free()
	#player.node = null
	#world_root.queue_free()
	#world_root = null
	game.queue_free()
	game = null

## Gameplay
enum FACTIONS {
	PLAYER,
	ENEMY_FACTION_1,
	ENEMY_FACTION_2
}

func exit_game_to_main_menu():
	main_root.add_child(preload("res://menus/main_menu.tscn").instantiate())
	game.process_mode = Node.PROCESS_MODE_DISABLED
	game.queue_free()
	game = null
