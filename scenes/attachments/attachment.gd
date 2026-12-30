extends StaticBody3D
class_name Attachment

@export var attachment_id: StringName = &""
var _attachment_data:AttachmentData

func _ready() -> void:
	input_event.connect(_on_input_event)
	mouse_entered.connect(_on_mouse_enter)
	mouse_exited.connect(_on_mouse_exit)
	GlobalInput.toggle_attachment_edit_mode.connect(_on_mode_toggle)
	_attachment_data = AttachmentRegistry.get_attachment(attachment_id)

	for mesh_instance in find_children("*", "MeshInstance3D"):

		mesh_instance.add_to_group(str(get_parent())+'attachment_mesh')

func _on_mode_toggle(_on:bool)->void:
	get_tree().call_group(str(get_parent())+'attachment_mesh','set_material_override',  null)
	GlobalInput.hide_tooltip.emit()


func _on_input_event(_camera, event, _click_position, _click_normal, _shape_idx):
	if _in_edit_mode():
		var mouse_click = event as InputEventMouseButton
		if mouse_click and mouse_click.button_index == MOUSE_BUTTON_LEFT and mouse_click.pressed:
			print("Attachment selected - %s" % self.name)
			GlobalInput.attachment_selected.emit(attachment_id)
		#var mouse_move = event as InputEventMouseMotion


func _on_mouse_enter()->void:
	if _in_edit_mode():
		get_tree().call_group(str(get_parent())+'attachment_mesh','set_material_override',  preload("res://assets/materials/attachment_hovered.tres"))

		if _attachment_data:
			GlobalInput.update_tooltip.emit(_attachment_data.name, _attachment_data.description)
			GlobalInput.show_tooltip.emit()
		else:
			GlobalInput.hide_tooltip.emit()

func _on_mouse_exit()->void:
	if _in_edit_mode():
		get_tree().call_group(str(get_parent())+'attachment_mesh','set_material_override',  null)
		GlobalInput.hide_tooltip.emit()
		
func _in_edit_mode()->bool:
	return Global.view_mode == Global.ViewModes.DRONE_MODIFICATION
