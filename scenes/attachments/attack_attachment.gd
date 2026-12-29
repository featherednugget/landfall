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
			var pos = global_position
			var vertical_angle:float = pos.signed_angle_to(_coords, Vector3.RIGHT)
			vertical_pivot.rotation.x = lerp_angle(vertical_pivot.rotation.x, vertical_angle, _delta*rotation_speed)

			pos.y = 0
			var horizontal_angle:float = pos.signed_angle_to(_coords, Vector3.UP)
			horizontal_pivot.rotation.y = lerp_angle(horizontal_pivot.rotation.y, horizontal_angle, _delta*rotation_speed)
			

			#var ntransform = global_transform.looking_at(_coords, Vector3.UP, true)
			#global_transform = global_transform.interpolate_with(ntransform, _delta*rotation_speed)
