extends Attachment
class_name AttackAttachment

@export var rotation_speed:float = 8

@export var hp:Node3D
@export var vp:Node3D


func _on_mode_toggle(_on:bool)->void:
	hp.rotation = Vector3.ZERO 
	vp.rotation = Vector3.ZERO

func _physics_process(_delta: float) -> void:
	if !_in_edit_mode():
		var _coords = Global.game.get_selected_world_coords()
		if _coords:
			var target_coords := Vector3(_coords)
			target_coords.y = global_position.y - 0.5
			#var pos = global_position
			#var vertical_angle:float = pos.angle_to(target_coords)
			#vp.rotation.x = lerp_angle(vp.rotation.x, vertical_angle, _delta*rotation_speed)
#
			##var h_pos = Vector2(global_position.x, global_position.z)
			#var horizontal_angle= pos.direction_to(target_coords)
			#hp.global_rotation.y = lerp_angle(hp.global_rotation.y, horizontal_angle, _delta*rotation_speed)
			#

			#var ntransform = global_transform.looking_at(target_coords, Vector3.UP, true)
			#global_transform = global_transform.interpolate_with(ntransform, _delta*rotation_speed)
			#var n_transform = vp.transform.looking_at(to_local(target_coords), Vector3.UP, true)
			#var vp_rotation :Quaternion= n_transform.basis.get_rotation_quaternion()
			#vp_transform.basis.x = Vector3(1,0,0)
			#var vp_angle = vp.rotation.signed_angle_to(to_local(target_coords), Vector3.RIGHT)*_delta*rotation_speed
			#vp.transform.basis = vp.transform.basis.rotated(Vector3.RIGHT, 0.0)
			
			#global_transform = global_transform.interpolate_with(ntransform, _delta*rotation_speed)
			#var hp_transform = n_transform
			#hp_transform.basis.y = Vector3(0,1,0)
			#global_transform = global_transform.interpolate_with(ntransform, _delta*rotation_speed)
			#hp.transform.basis.y = hp.transform.basis.y.slerp(hp_transform.basis.y, _delta*rotation_speed)

			var direction = target_coords.direction_to(vp.global_position)
			direction = global_basis.inverse() *direction
			direction = direction.normalized()
			# toa
			var target_yaw = atan2(direction.x,direction.z)-PI
			hp.rotation.y = lerp_angle(hp.rotation.y, target_yaw, _delta*rotation_speed)
			
			var h_dist = Vector2(direction.x,direction.z).length()
			var target_pitch = atan2(direction.y,h_dist)
			vp.rotation.x = lerp_angle(vp.rotation.x, target_pitch, _delta*rotation_speed)
			
			
