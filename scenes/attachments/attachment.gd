extends StaticBody3D
class_name Attachment

@export var attachment_id: StringName = &""

func _ready() -> void:
	input_event.connect(_on_input_event)
	mouse_entered.connect(_on_mouse_enter)
	mouse_exited.connect(_on_mouse_exit)
	GlobalInput.toggle_attachment_edit_mode.connect(_on_mode_toggle)
	

func _on_mode_toggle(_on:bool)->void:
	_on_mouse_exit()


func _on_input_event(_camera, event, _click_position, _click_normal, _shape_idx):
	if _in_edit_mode():
		var mouse_click = event as InputEventMouseButton
		if mouse_click and mouse_click.button_index == MOUSE_BUTTON_LEFT and mouse_click.pressed:
			print("Attachment selected - %s" % self.name)
			GlobalInput.attachment_selected.emit(attachment_id)
		#var mouse_move = event as InputEventMouseMotion


func _on_mouse_enter()->void:
	if _in_edit_mode():
		$MeshInstance3D.material_override = preload("res://assets/materials/attachment_hovered.tres")

func _on_mouse_exit()->void:
	if _in_edit_mode():
		$MeshInstance3D.material_override = null

func _in_edit_mode()->bool:
	return Global.view_mode == Global.ViewModes.DRONE_MODIFICATION
