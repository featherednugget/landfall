extends StaticBody3D
class_name Attachment

@export var rotation_speed:float = 8

func _ready() -> void:
	input_event.connect(_on_input_event)
	GlobalInput.toggle_attachment_edit_mode.connect(_on_mode_toggle)

func _on_mode_toggle(_on:bool)->void:
	rotation = Vector3.ZERO 

func _physics_process(_delta: float) -> void:
	if Global.view_mode != Global.ViewModes.DRONE_MODIFICATION:
		var _coords = Global.game.get_selected_world_coords()
		if _coords:
			_coords.y = global_position.y - 0.5
			var ntransform = global_transform.looking_at(_coords, Vector3.UP, true)
			global_transform = global_transform.interpolate_with(ntransform, _delta*rotation_speed)


func _on_input_event(_camera, event, _click_position, _click_normal, _shape_idx):
	var mouse_click = event as InputEventMouseButton
	if mouse_click and mouse_click.button_index == MOUSE_BUTTON_LEFT and mouse_click.pressed:
		print("Attachemnt selected - %s" % self.name)
	#var mouse_move = event as InputEventMouseMotion
	
	
