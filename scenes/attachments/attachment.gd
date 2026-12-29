extends StaticBody3D
class_name Attachment

@export var rotation_speed:float = 8

func _ready() -> void:
	input_event.connect(_on_input_event)
	mouse_entered.connect(_on_mouse_enter)
	mouse_exited.connect(_on_mouse_exit)
	GlobalInput.toggle_attachment_edit_mode.connect(_on_mode_toggle)
	$MeshInstance3D.mesh.material.stencil_mode = StandardMaterial3D.STENCIL_MODE_DISABLED
	

func _on_mode_toggle(_on:bool)->void:
	rotation = Vector3.ZERO 

func _physics_process(_delta: float) -> void:
	if !_in_edit_mode():
		var _coords = Global.game.get_selected_world_coords()
		if _coords:
			_coords.y = global_position.y - 0.5
			var ntransform = global_transform.looking_at(_coords, Vector3.UP, true)
			global_transform = global_transform.interpolate_with(ntransform, _delta*rotation_speed)


func _on_input_event(_camera, event, _click_position, _click_normal, _shape_idx):
	if _in_edit_mode():
		var mouse_click = event as InputEventMouseButton
		if mouse_click and mouse_click.button_index == MOUSE_BUTTON_LEFT and mouse_click.pressed:
			print("Attachment selected - %s" % self.name)
		#var mouse_move = event as InputEventMouseMotion
	
func _on_mouse_enter()->void:
	if _in_edit_mode():
		$MeshInstance3D.material_override = preload("res://assets/materials/attachment_hovered.tres")

func _on_mouse_exit()->void:
	if _in_edit_mode():
		$MeshInstance3D.material_override = null

func _in_edit_mode()->bool:
	return Global.view_mode == Global.ViewModes.DRONE_MODIFICATION
