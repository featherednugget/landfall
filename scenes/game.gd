extends Node3D
class_name GameRoot

@export var loading_screen:PackedScene
@export var directors : Directors
@export var world_root: Node3D
@export_flags_3d_physics var ground_collision_mask = 1
@export_flags_3d_physics var colliders_mask = 30


var open_menus = []
var is_menu_open:
	get():return !open_menus.is_empty()

## Player vars
@warning_ignore("unused_signal")
signal spawn_player
signal respawn_player
@warning_ignore("unused_signal")
signal player_loaded
var player:PlayerData
var player_base_position : Vector3 = Vector3.ZERO
signal player_base_destroyed
signal update_attachments

## World Vars
var terrain_seed :int = randi()
var resource_seed: int = randi()
var structure_seed = 0
var world_director: ThreadedWorldDirector
var chunk_director: ChunkDirector
var world_ground_rid:RID
signal fog_of_war(enabled:bool)

## Production
var production_director: ProductionDirector

signal built_structure(structure_id:String)

## Objectives
var current_stage:int = 0
@warning_ignore("unused_signal")
signal directors_loaded
var objectives_director: ObjectivesDirector
var objectives_target:int = -1
var objectives_current:int = 0
var environment_director: EnvironmentDirector
var enemy_wave_director:EnemyWavesDirector

var stats: GameStats

func _ready() -> void:
	
	stats = GameStats.new()
	
	Global.game.player_base_destroyed.connect(_on_player_base_destroyed)
	Global.game.directors_loaded.connect(_on_directors_loaded)
	print('initialising Directors')
	var ls = loading_screen.instantiate()
	add_child(ls)
	ls.setup()
	directors.initialise()

	AudioManager.play_music(load("res://assets/audio/bgm/Sacred.mp3"))

	Commands.register_game_commands()


func _process(delta: float) -> void:
	stats.time_alive += delta

func _on_directors_loaded():
	var g:PlayerUI = preload("res://entities/player/ui.tscn").instantiate()
	self.add_child(g)
	Global.game.spawn_player.emit()
	g.setup()
	if Global.debug_mode:
		Commands._fog_of_war("off")
		Commands._skip_tutorial()
		Commands._change_build_reqs("on")

func _on_player_base_destroyed():
	var es = preload("res://menus/end_screen/end_screen.tscn").instantiate()
	self.add_child(es)
	await get_tree().create_timer(.8).timeout
	self.process_mode = Node.PROCESS_MODE_DISABLED

# func _respawn_player(wait_time:float=1.0):
# 	if wait_time>0.0:
# 		await get_tree().create_timer(wait_time).timeout
# 	respawn_player.emit()

## Functions

func chunk_idx_to_chunk_coord(idx:int)->Vector2i:
	if idx == 0:
		return Vector2i.ZERO
		
	var ring_idx:int = ceili((sqrt(idx+1)-1)/2)

	var max_idx:int = (2*ring_idx+1)**2 - 1
	var offset:int = max_idx - idx
	var side:int = floori(offset / (2.0*ring_idx))
	var pos:int = offset % (2 * ring_idx)

	var cx:int
	var cy:int

	if side == 0:
		cx = ring_idx - pos
		cy = -ring_idx
	elif side == 1:
		cx = -ring_idx
		cy = -ring_idx + pos
	elif side == 2:
		cx = -ring_idx + pos
		cy = ring_idx
	else:
		cx = ring_idx
		cy = ring_idx - pos
	
	return Vector2i(cx,cy)

func chunk_coord_to_chunk_idx(coord:Vector2i):
	if coord == Vector2i.ZERO:
		return 0
	
	var ring_idx: int = max(abs(coord.x),abs(coord.y))
	var side:int
	var pos: int
	
	if coord.y == -ring_idx:
		side = 0
		pos = ring_idx -coord.x
	elif coord.x == -ring_idx:
		side = 1
		pos = coord.y + ring_idx
	elif coord.y == ring_idx:
		side = 2
		pos = coord.y + ring_idx
	else:
		side = 3
		pos = ring_idx -coord.y
	
	var max_idx:int = (2*ring_idx + 1)**2 - 1
	var offset:int = side * (2*ring_idx) + pos
	
	return max_idx - offset

func global_to_chunk_coord(coord:Vector3)->Vector2i:
	var cx = int(coord.x / Global.game.world_director.chunk_side_length)
	var cy = int(coord.z / Global.game.world_director.chunk_side_length)
	return Vector2i(cx,cy)
	

func get_selected_coords():
	if get_viewport().gui_get_hovered_control() or not player.node:
		return null
	
	var mouse_pos: Vector2
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		mouse_pos = GlobalInput._previous_mouse_position
	else:
		mouse_pos = get_viewport().get_mouse_position()
	var from = player.node._camera.project_ray_origin(mouse_pos)
	var to = from + player.node._camera.project_ray_normal(mouse_pos) * 1000
	
	var space_state = player.node.get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(from, to,ground_collision_mask)
	var collision = space_state.intersect_ray(query)
	if collision:
		var cx = int(collision.position.x-0.25)
		var cy = snappedf(collision.position.y,0.1)
		var cz = int(collision.position.z-0.25)
		return Vector3(cx, cy, cz)
	else:
		return null
	
func get_selected_world_coords():
	if get_viewport().gui_get_hovered_control() or not player.node:
		return null
	
	var mouse_pos: Vector2
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		mouse_pos = GlobalInput._previous_mouse_position
	else:
		mouse_pos = get_viewport().get_mouse_position()
	var from = player.node._camera.project_ray_origin(mouse_pos)
	var to = from + player.node._camera.project_ray_normal(mouse_pos) * 1000
	
	var space_state = player.node.get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(from, to,ground_collision_mask)
	var collision = space_state.intersect_ray(query)
	if collision:
		#var cx = snappedi(collision.position.x,1)
		#var cz = snappedi(collision.position.z,1)
		return collision.position
	else:
		return null


func get_selected_collider(ignore:Array[RID]=[]):
	if get_viewport().gui_get_hovered_control() or not player.node:
		return null
	
	var mouse_pos: Vector2
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		mouse_pos = GlobalInput._previous_mouse_position
	else:
		mouse_pos = get_viewport().get_mouse_position()
	var from = player.node._camera.project_ray_origin(mouse_pos)
	var to = from + player.node._camera.project_ray_normal(mouse_pos) * 1000
	var space_state = player.node.get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(from, to, colliders_mask)
	var collision = space_state.intersect_ray(query)
	if collision:
		#var cx = snappedi(collision.position.x,1)
		#var cz = snappedi(collision.position.z,1)
		return collision.collider
	else:
		return null

func get_nearest_node_in_group(group:StringName, _position:Vector3):
	var nodes = get_tree().get_nodes_in_group(group)
	nodes.sort_custom( func(a,b): return a.global_position.distance_to_squared(_position)<b.global_position.distance_to_squared(_position) )
	return nodes[0]

func _exit_tree() -> void:
	#Global.game.directors_loaded.disconnect(_on_directors_loaded)
	Commands.unregister_game_commands()
