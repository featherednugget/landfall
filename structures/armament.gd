extends Structure
class_name Armament

signal attack

var target : Node3D

@export var turret:Node3D
@export var attack_range:Area3D
@export var rotation_speed:float = 8
@export var rotation_error:float = 5.0

@export var hp:Node3D
@export var vp:Node3D

var attack_origin_group:String=""

var _rotation_error:float = 0.1

func _structure_ready() -> void:
	attack_range.body_entered.connect(_on_body_enter)
	attack_range.body_exited.connect(_on_body_exit)
	find_closest_target()
	attack_origin_group = str(self)+"_attack_origin"
	print("t %s" % attack_origin_group)
	_rotation_error = deg_to_rad(rotation_error)

func find_closest_target():
	var new_targets = attack_range.get_overlapping_bodies()
	if !new_targets.is_empty():
		new_targets.sort_custom( func(a,b): return a.global_position.distance_squared_to(global_position)<b.global_position.distance_squared_to(global_position) )
		target = new_targets[0]

func _process(_delta: float) -> void:
	if target:
		var target_coords = target.position+Vector3(0,0.5,0)

		var direction = target_coords.direction_to(vp.global_position)
		direction = global_basis.inverse() *direction
		direction = direction.normalized()
		# toa
		var target_yaw = atan2(direction.x,direction.z)-PI
		hp.rotation.y = lerp_angle(hp.rotation.y, target_yaw, _delta*rotation_speed)
		
		var h_dist = Vector2(direction.x,direction.z).length()
		var target_pitch = atan2(direction.y,h_dist)
		vp.rotation.x = lerp_angle(vp.rotation.x, target_pitch, _delta*rotation_speed)
		
		if abs(hp.rotation.y - target_yaw) <= _rotation_error:
			if abs(vp.rotation.x - target_pitch) <= _rotation_error:
				get_tree().call_group(attack_origin_group,"_attack")
		

func _reacquire():
	if !target:
		find_closest_target()

func _on_body_exit(body):
	if body == target:
		target = null
		print('lost target')
		find_closest_target()

func _on_body_enter(body):
	if !target:
		if body is Enemy:
			target = body
			print('target acquired')
		
