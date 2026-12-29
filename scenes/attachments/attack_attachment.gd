extends Attachment
class_name AttackAttachment

@export var rotation_speed:float = 8

@export var horizontal_pivot:Node3D
@export var vertical_pivot:Node3D


func _on_mode_toggle(_on:bool)->void:
	horizontal_pivot.rotation = Vector3.ZERO 
	vertical_pivot.rotation = Vector3.ZERO

func _physics_process(_delta: float) -> void:
	if !_in_edit_mode():
		var _coords = Global.game.get_selected_world_coords()
		if _coords:
			_coords.y = global_position.y - 0.5
			#var pos = global_position
			#var vertical_angle:float = pos.angle_to(_coords)
			#vertical_pivot.rotation.x = lerp_angle(vertical_pivot.rotation.x, vertical_angle, _delta*rotation_speed)
#
			##var h_pos = Vector2(global_position.x, global_position.z)
			#var horizontal_angle= pos.direction_to(_coords)
			#horizontal_pivot.global_rotation.y = lerp_angle(horizontal_pivot.global_rotation.y, horizontal_angle, _delta*rotation_speed)
			#

			#var ntransform = global_transform.looking_at(_coords, Vector3.UP, true)
			#global_transform = global_transform.interpolate_with(ntransform, _delta*rotation_speed)
			var n_transform = vertical_pivot.transform.looking_at(to_local(_coords), Vector3.UP, true)
			var vp_rotation :Quaternion= n_transform.basis.get_rotation_quaternion()
			#vp_transform.basis.x = Vector3(1,0,0)
			var vp_angle = vertical_pivot.rotation.signed_angle_to(to_local(_coords), Vector3.RIGHT)*_delta*rotation_speed
			vertical_pivot.transform.basis = vertical_pivot.transform.basis.rotated(Vector3.RIGHT, 0.0)
			
			#global_transform = global_transform.interpolate_with(ntransform, _delta*rotation_speed)
			var hp_transform = n_transform
			#hp_transform.basis.y = Vector3(0,1,0)
			#global_transform = global_transform.interpolate_with(ntransform, _delta*rotation_speed)
			#horizontal_pivot.transform.basis.y = horizontal_pivot.transform.basis.y.slerp(hp_transform.basis.y, _delta*rotation_speed)
