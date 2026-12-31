extends Node

var _task_progress = 0.0

var current_stage = 'movement'

var hint:Label3D=Label3D.new()

var hint_text = {
	"movement":"Use [WASD] to move around",
	"zoom": "Zoom the camera in/out using [Scroll]",
	"rotate" : "Orbit the camera by [MMB Drag]",
	"scan":"Send out a Scanner Pulse using [Q]",
	"guns":"Move the mouse to aim guns. [Click] to shoot",
	"resources":"Find resources using the Scanner Pulse. Shoot them to gain Resources. Press [TAB] to toggle inventory",
	"building":"Press [B] to toggle Build Mode"
}

func _ready() -> void:
	hint.billboard =BaseMaterial3D.BILLBOARD_ENABLED
	hint.no_depth_test = true
	hint.text = hint_text.get(current_stage)
	hint.font_size = 64
	Global.game.world_root.add_child(hint)
	hint.global_position = Global.game.player.primary_base.global_position + Vector3(-5,2,5)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.width = 1024

func _auto_advance():
	await get_tree().create_timer(2).timeout
	Global.game.objectives_director.next_objective()

func salvage_radar():
	var a = AttachmentRegistry.get_attachment('salvaged_radar')
	if a:
		Global.game.player.attachments.append(a)
		Global.game.update_attachments.emit()
	current_stage = "scan"

func salvage_guns():
	Global.game.player.attachment_manager.recieve_stock_guns()
	current_stage = "guns"



func build_nexus():
	var lp = Global.game.player.primary_base
	lp.hide()
	var b:Nexus = preload('res://structures/nexus/nexus_starter.tscn').instantiate()
	Global.game.world_root.add_child(b)
	b.global_position = lp.global_position
	lp.queue_free()

	Global.game.enemy_wave_director._start_waves()

func _update_stage(stage):
	current_stage = stage
	AudioManager.play_sfx(preload("res://assets/audio/ping_1.mp3"))
	hint.global_position = Global.game.player.node.global_position + Vector3(-2,2,-3)

func _process(delta: float) -> void:
	hint.text = hint_text.get(current_stage,'')
	match current_stage:
		"movement":
			if GlobalInput.raw_movement_input != Vector2.ZERO:
				_task_progress += delta
			if _task_progress >= 4.0:
				_update_stage("zoom")
				_task_progress = 0.0
		"zoom":
			if Input.is_action_just_pressed("zoom_in") or Input.is_action_just_pressed("zoom_out"):
				_task_progress += 1
			if _task_progress >= 15.0:
				_update_stage("rotate")
				_task_progress = 0.0
		"rotate":
			if Input.is_action_pressed("rotate_camera"):
				_task_progress += delta
			if _task_progress >= 1.5:
				_update_stage("salvage")
				_task_progress = 0.0
				Global.game.objectives_director.next_objective()
		"scan":
			if Input.is_action_just_pressed("scanner_pulse"):
				Global.game.objectives_director.next_objective()
				_update_stage("armaments")
		"guns":
			if Input.is_action_just_pressed("left_click"):
				_update_stage("resources")
		"resources":
			if Global.game.player.inventory.has_resource('copper', 20) and Global.game.player.inventory.has_resource('iron', 40):
				Global.game.objectives_director.next_objective()
				_update_stage("building")
				Global.game.built_structure.connect(_check_built)
		"nexus":
			Global.game.objectives_director.next_objective()
			_update_stage("nexus")

func _check_built(id):
	if id== "turret_basic":
		_update_stage("nexus")
