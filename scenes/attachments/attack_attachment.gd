extends Attachment
class_name AttackAttachment

@export var rotation_speed:float = 8

@export var horizontal_pivot:Node3D
@export var vertical_pivot:Node3D

func _on_mode_toggle(_on:bool)->void:
	rotation = Vector3.ZERO 

func _physics_process(_delta: float) -> void:
	if !_in_edit_mode():
		var _coords = Global.game.get_selected_world_coords()
		if _coords:
			_coords.y = global_position.y - 0.5
			var ntransform = global_transform.looking_at(_coords, Vector3.UP, true)
			global_transform = global_transform.interpolate_with(ntransform, _delta*rotation_speed)
