extends Marker3D
class_name AttackOrigin

var attack_group:String=""

@export var bullet: PackedScene

@export_range(1,20,1) var volley:int = 1 
@export_range(0.0, 1.0,0.01) var volley_wait: float = 0.1
@export_range(1,20,1) var burst:int = 1
@export_range(1.0, 120.0, 1.0) var burst_spread: float = 60.0

@export var cooldown: float = 1.5
@export var audio_stream: AudioStream

@export_flags_3d_physics var collision_mask

@export var disabled : bool = false

@export var origin:Node3D



var cooldown_timer := Timer.new()
var _spread:float = 0.0

func _ready():
	
	if disabled:
		return
	cooldown_timer.wait_time = cooldown
	cooldown_timer.autostart = false
	cooldown_timer.one_shot = true
	add_child(cooldown_timer)
	_spread = burst_spread/burst

	if !origin:
		origin = Global.game.player.node

	print(str(origin.get_instance_id())+"_attack_origin")
	add_to_group(str(origin.get_instance_id)+"_attack_origin")

func _attack():
	if cooldown_timer.is_stopped():
		#print('attack')
		for i in volley:
			if audio_stream:
				AudioManager.play_sfx(audio_stream)
			for j in burst:
				var k = j+0.5-float(burst)/2.0
				var b:Area3D = bullet.instantiate()
				b.origin = origin
				b.collision_mask = collision_mask
				Global.game.world_root.add_child(b)
				b.transform = global_transform
				b.rotation_degrees.y += (_spread*k)
			cooldown_timer.start()
			await get_tree().create_timer(volley_wait).timeout
