extends Node3D
class_name GameRoot

@export var loading_screen:PackedScene
@export var directors : Directors

func _ready() -> void:
	Global.game_root = self
	Global.player_base_destroyed.connect(_on_player_base_destroyed)
	Global.directors_loaded.connect(_on_directors_loaded)
	print('initialising Directors')
	
	var ls = loading_screen.instantiate()
	add_child(ls)
	ls.setup()
	directors.initialise()

	AudioManager.play_music(load("res://assets/audio/bgm/Sacred.mp3"))

	Commands.register_game_commands()

func _on_directors_loaded():
	var g:PlayerUI = preload("res://entities/player/ui.tscn").instantiate()
	self.add_child(g)
	Global.spawn_player.emit()
	g.setup()

func _on_player_base_destroyed():
	var es = preload("res://menus/end_screen/end_screen.tscn").instantiate()
	self.add_child(es)
	

func _exit_tree() -> void:
	Global.directors_loaded.disconnect(_on_directors_loaded)
	Commands.unregister_game_commands()
