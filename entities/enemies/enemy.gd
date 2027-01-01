extends CharacterBody3D
class_name Enemy

var enemy_data:EnemyData
@export var id:StringName=&""
@export var speed:float = 3

@export_category("Components")
@export var hitbox:HitboxComponent
@export var health:HealthComponent

var _nav_agent:=NavigationAgent3D.new()

var pointer:=Node3D.new()

func _ready() -> void:
	var p = MeshInstance3D.new()
	p.mesh = preload("res://assets/misc/enemy_marker_mesh.res")
	pointer.add_child(p)
	pointer.top_level = true
	p.position.z -= 3
	p.layers = 512
	add_child(pointer)
	
	add_child(_nav_agent)
	_nav_agent.target_desired_distance = 10
	actor_setup.call_deferred()
	enemy_data=EnemyRegistry.get_enemy(id)
	if hitbox:
		pass
	if health:
		health.destroyed.connect(_on_destroy)
		if enemy_data:
			health.max_health = enemy_data.health
			health.update()

func actor_setup():
	await get_tree().physics_frame
	_nav_agent.target_position = Global.game.player_base_position

func _on_destroy(_attack:Attack):
	if _attack.origin is Player:
		Global.game.stats.enemy_killed_by_player += 1
	elif _attack.origin is Armament:
		Global.game.stats.enemy_killed_by_turrets += 1
	self.queue_free()

func _physics_process(_delta: float) -> void:
	if _nav_agent.is_navigation_finished():
		return
	var current_pos: Vector3 = global_position
	var next_path_pos:Vector3 = _nav_agent.get_next_path_position()
	velocity = current_pos.direction_to(next_path_pos) * speed + get_gravity()
	move_and_slide()
	var pos = Global.game.player.node.global_position
	pos.y = 20
	var gpos = global_position
	gpos.y = 20
	pointer.look_at_from_position(pos, gpos)
