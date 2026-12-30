extends Node

signal toggle_pause_menu
signal toggle_build_mode
signal toggle_player_inventory
signal camera_zoom(zoom_in:bool)
signal build_rotate(cw:bool)
signal interact_left_click
signal interact_hold_left_click
signal build_left_click
signal close_menu
@warning_ignore("unused_signal")
signal b_selected_structure(structure_data:StructureData)
signal open_production_ui(structure: Structure)
signal scanner_pulse
signal open_map
signal world_map_zoom(zoom_in:bool)
signal hide_cursor
signal show_cursor
signal toggle_attachment_edit_mode
signal attachment_selected(attachment_id:String)
signal update_tooltip(label:String, content:String)
signal show_tooltip
signal hide_tooltip

signal add_interaction_prompt(source, content)
signal remove_interaction_prompt(source)
signal interact

var interacting:
	get(): return Input.is_action_pressed("interact");

var _previous_mouse_position: Vector2 = Vector2.ZERO
var _previous_mouse_mode:Input.MouseMode

var raw_movement_input := Vector2.ZERO
var raw_vertical_input := 0.0

func _ready() -> void:
	Global.view_mode_updated.connect(_on_view_mode_updated)

func _on_view_mode_updated(mode:Global.ViewModes)->void:
	match mode:
		Global.ViewModes.DISABLED:
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
			hide_cursor.emit()
		Global.ViewModes.NORMAL:
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
			show_cursor.emit()
		Global.ViewModes.BUILD:
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
			show_cursor.emit()
		Global.ViewModes.GUI:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			hide_cursor.emit()
		Global.ViewModes.MAP:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			hide_cursor.emit()
		Global.ViewModes.EXTERNAL_UI:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			hide_cursor.emit()
		Global.ViewModes.DRONE_MODIFICATION:
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
			show_cursor.emit()

func _process(_delta:float)->void:
	if !Global.is_in_game:
		return
		
	var hovering_control = get_viewport().gui_get_hovered_control() != null
	## Universal actions
	if Input.is_action_just_pressed("escape") and Global.view_mode != Global.ViewModes.EXTERNAL_UI:
		if Global.game.is_menu_open:
			close_menu.emit()
			if !Global.game.is_menu_open:
				Global.update_view_mode(Global.previous_view_mode)
		else:
			toggle_pause_menu.emit()

			
	## In interaction mode
	if Global.view_mode == Global.ViewModes.NORMAL:
		raw_movement_input = Input.get_vector("left", "right", "forward","back")
		if Input.is_action_just_pressed("attachment_edit_mode"):
			if Global.game.player.primary_base:
				if Global.game.player.node.global_position.distance_to(Global.game.player.primary_base.global_position) <= 10:
					toggle_attachment_edit_mode.emit(true)
					Global.update_view_mode(Global.ViewModes.DRONE_MODIFICATION)
		if Input.is_action_just_pressed("scanner_pulse"):
			scanner_pulse.emit()
		if Input.is_action_just_pressed("map"):
			open_map.emit()
			Global.update_view_mode(Global.ViewModes.MAP)
		if not hovering_control:
			if Input.is_action_just_pressed("zoom_in"):
				camera_zoom.emit(true)
			elif Input.is_action_just_pressed("zoom_out"):
				camera_zoom.emit(false)
			if Input.is_action_pressed("left_click"):
				interact_hold_left_click.emit()
			if Input.is_action_just_pressed("left_click"):
				interact_left_click.emit()
		if Input.is_action_just_pressed("rotate_camera"):
			_previous_mouse_mode = Input.mouse_mode
			_previous_mouse_position = get_window().get_mouse_position()
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			hide_cursor.emit()
		if Input.is_action_just_released("rotate_camera"):
			Input.mouse_mode = _previous_mouse_mode
			Input.warp_mouse(_previous_mouse_position)
			show_cursor.emit()
		if Input.is_action_just_pressed('build_mode'):
			Global.update_view_mode(Global.ViewModes.BUILD)
			toggle_build_mode.emit(true)
		if Input.is_action_just_pressed("toggle_inventory"):
			toggle_player_inventory.emit(true)
			Global.update_view_mode(Global.ViewModes.GUI)

	## In Build Mode
	elif Global.view_mode == Global.ViewModes.BUILD:
		raw_movement_input = Input.get_vector("left", "right", "forward","back")
		if not hovering_control:
			if Input.is_action_just_pressed('build_left_click'):
				build_left_click.emit()
				
			if Input.is_action_just_pressed("build_rotate_acw"):
				build_rotate.emit(false)
			if Input.is_action_just_pressed("build_rotate_cw"):
				build_rotate.emit(true)
		if Input.is_action_just_pressed('build_mode'):
			Global.update_view_mode(Global.ViewModes.NORMAL)
			toggle_build_mode.emit(false)

	elif Global.view_mode == Global.ViewModes.GUI:
		if Input.is_action_just_pressed("toggle_inventory"):
			if Global.game.player.ui._player_inventory_panel.visible:
				toggle_player_inventory.emit(false)
				Global.update_view_mode(Global.ViewModes.NORMAL)

	## World Map
	elif Global.view_mode == Global.ViewModes.MAP:
		raw_movement_input = Input.get_vector("left", "right", "forward","back")
		if Input.is_action_just_pressed("zoom_in"):
			world_map_zoom.emit(true)
		elif Input.is_action_just_pressed("zoom_out"):
			world_map_zoom.emit(false)
		if Input.is_action_just_pressed("scanner_pulse"):
			scanner_pulse.emit()
		if Input.is_action_just_pressed("map"):
			close_menu.emit()
			if !Global.game.is_menu_open:
				Global.update_view_mode(Global.previous_view_mode)
	elif Global.view_mode == Global.ViewModes.DRONE_MODIFICATION:
		raw_movement_input = Input.get_vector("left", "right", "forward","back")
		raw_vertical_input = Input.get_axis("attachment_mode_move_down","attachment_mode_move_up")
		if Input.is_action_just_pressed("attachment_edit_mode"):
			toggle_attachment_edit_mode.emit(false)
			Global.update_view_mode(Global.ViewModes.NORMAL)
		if Input.is_action_just_pressed("rotate_camera"):
			_previous_mouse_mode = Input.mouse_mode
			_previous_mouse_position = get_window().get_mouse_position()
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			hide_cursor.emit()
		if Input.is_action_just_released("rotate_camera"):
			Input.mouse_mode = _previous_mouse_mode
			Input.warp_mouse(_previous_mouse_position)
			show_cursor.emit()
	else:
		raw_movement_input = Vector2.ZERO
		raw_vertical_input = 0.0

func _open_production_ui(collider):
	Global.update_view_mode(Global.ViewModes.GUI)
	open_production_ui.emit(collider)
