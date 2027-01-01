extends Director
## Manages the player, such spawns and inventory, etc.
class_name PlayerDirector

@export_flags_3d_physics var spawn_checking_mask = 1

@export var ignore_spawn_checks: bool =false
var starter_base = load("res://structures/landing_pod.tscn")

var _spawn_coordinates: Vector3

func _ready() -> void:
	priority = 8
	Global.game.spawn_player.connect(spawn_player)
	Global.game.respawn_player.connect(respawn_player)
	Global.game.player = PlayerData.new()
	Global.game.player.inventory = Inventory.new(6,40)


func run():
	print('[PLAYER] Finding spawn coordinates')
	var spawn_coordinates
	var ground_ray := RayCast3D.new()
	ground_ray.collision_mask = spawn_checking_mask
	ground_ray.target_position = Vector3(0,-50,0)
	Global.game.world_director.add_child(ground_ray)
	var obstruction_tester := Area3D.new()
	var col_shape = CollisionShape3D.new()
	col_shape.shape = SphereShape3D.new()
	col_shape.shape.radius = 10
	obstruction_tester.collision_mask = Global.game.colliders_mask
	obstruction_tester.collision_layer = 0
	obstruction_tester.add_child(col_shape)
	Global.game.world_root.add_child(obstruction_tester)
	
	while true:
		spawn_coordinates = Vector3(randi_range(100,120)*[-1,1].pick_random(),0.0,randi_range(100, 120)*[-1,1].pick_random())
		spawn_coordinates.y = Global.game.world_director.get_height_at_coordinate(spawn_coordinates.x, spawn_coordinates.z)
		ground_ray.global_position = spawn_coordinates
		ground_ray.global_position.y += 20.0
		print('[PLAYER] Checking spawn coordinates ', spawn_coordinates)
		ground_ray.force_update_transform()
		ground_ray.force_raycast_update()
		if ground_ray.is_colliding() or ignore_spawn_checks:
			obstruction_tester.global_position = spawn_coordinates
			obstruction_tester.force_update_transform()
			await get_tree().physics_frame
			await get_tree().physics_frame
			await get_tree().physics_frame
			await get_tree().physics_frame
			if !obstruction_tester.has_overlapping_bodies() or ignore_spawn_checks:
				spawn_coordinates.y = snappedf(ground_ray.get_collision_point().y, 0.1)
				print("[PLAYER] Found spawn coordinates ", spawn_coordinates)
				break
		await get_tree().create_timer(0.5).timeout
	
	Global.game.player_base_position = spawn_coordinates
	_spawn_coordinates = spawn_coordinates

	var sb = starter_base.instantiate()
	Global.game.world_root.add_child(sb)
	sb.global_position= _spawn_coordinates
	#sb.rotate_y(PI/2 * randi_range(0,3))
	ground_ray.queue_free()
	obstruction_tester.queue_free()

#func _physics_process(delta: float) -> void:
	#obstruction_tester.has_overlapping_bodies()

func spawn_player():		
	var player :Player= load("res://entities/player/player.tscn").instantiate()
	print('[PLAYER] Spawning player %s' % player.get_instance_id())
	
	var sm:Marker3D = get_tree().get_first_node_in_group('player_spawn_marker')
	if sm:
		Global.game.world_root.add_child(player)
		var pcam_deg = player._third_person_pcam.get_third_person_rotation_degrees()
		pcam_deg.x = sm.global_rotation_degrees.x - 180
		player._third_person_pcam.set_third_person_rotation_degrees(pcam_deg)
		player.global_position = sm.global_position
	else:
		var p_spawn_x = randi_range(4,6)*[-1,1].pick_random()
		var p_spawn_z = randi_range(4,6)*[-1,1].pick_random()
		var p_spawn_y = Global.game.world_director.get_height_at_coordinate(p_spawn_x, p_spawn_z)+5
	
		Global.game.world_root.add_child(player)
		player.global_position = _spawn_coordinates + Vector3(p_spawn_x, p_spawn_y ,p_spawn_z)
	
	Global.game.player.node = player

func respawn_player():		
	var player :Player= load("res://entities/player/player.tscn").instantiate()
	print('[PLAYER] Spawning player %s' % player.get_instance_id())
	
	var p_spawn_x = randi_range(4,6)*[-1,1].pick_random()
	var p_spawn_z = randi_range(4,6)*[-1,1].pick_random()
	var p_spawn_y = Global.game.world_director.get_height_at_coordinate(p_spawn_x, p_spawn_z) + 5

	Global.game.world_root.add_child(player)
	player.global_position = _spawn_coordinates + Vector3(p_spawn_x, p_spawn_y ,p_spawn_z)
	
	Global.game.player.node = player
	Global.game.player.attachment_manager.receive_stock_guns()
