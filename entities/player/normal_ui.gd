extends MarginContainer

@onready var _coordinates_display := 	$Coordinates
@onready var _build_menu := 			$BuildMenu

@onready var _o_title :Label= 			$Objectives/Title
@onready var _o_desc :RichTextLabel= 	$Objectives/Description
@onready var _o_banner := 				$ObjectivesBanner

@onready var _health_bar:ProgressBar = 	$HealthBar
@onready var _wave_label:=				$WaveLabel
@onready var _enemy_label:=				$EnemyLabel

func _ready() -> void:
	Global.game.player_loaded.connect(player_setup)

	_o_banner.hide()
	Global.game.objectives_director.connect('objective_updated', _update_objectives)

	_build_menu.hide()
	GlobalInput.connect('toggle_build_mode', _toggle_build_menu)

	_wave_label.text = ''
	_enemy_label.text = ''


func player_setup():
	Global.game.player.health_component.damaged.connect(_on_damage)
	_health_bar.max_value = Global.game.player.health_component.max_health
	_health_bar.value = Global.game.player.health_component.health


func _process(_delta: float) -> void:
	if Global.game.player.node:
		_coordinates_display.text = str(round(Global.game.player.node.global_position))
	if Global.game.enemy_wave_director.spawning_enemies:
		_wave_label.text = "Wave spawns in %s" % int(Global.game.enemy_wave_director.wave_timer.time_left)
		_enemy_label.text = "%s Enemies Remaining" % get_tree().get_node_count_in_group('enemy')

func _toggle_build_menu(on:bool)->void:
	if on:
		_build_menu.show()
	else:
		_build_menu.hide()

func _update_objectives(title:String, desc: String):
	AudioManager.play_sfx(preload("res://assets/audio/ping_1.mp3"))
	print('[OBJECTIVE] Recieved "%s":"%s"'%[title, desc])
	_o_title.text = title
	_o_desc.text = ""
	_o_desc.append_text(desc)
	_o_title.label_settings.font_color = Color.RED
	await get_tree().create_timer(0.1).timeout
	_o_title.label_settings.font_color = Color.WHITE
	await get_tree().create_timer(0.1).timeout
	_o_title.label_settings.font_color = Color.RED
	await get_tree().create_timer(0.1).timeout
	_o_title.label_settings.font_color = Color.WHITE
	await get_tree().create_timer(0.1).timeout
	_o_title.label_settings.font_color = Color.RED
	await get_tree().create_timer(0.1).timeout
	_o_title.label_settings.font_color = Color.WHITE
	await get_tree().create_timer(0.1).timeout

func _on_damage():
	_health_bar.value = Global.game.player.health_component.health
