extends Marker3D
class_name PlayerAttackOrigin

@export var bullet: PackedScene


@export_range(1,20,1) var volley:int = 1 
@export_range(0.0, 1.0,0.01) var volley_wait: float = 0.1
@export_range(1,20,1) var burst:int = 1
@export_range(1.0, 120.0, 1.0) var burst_spread: float = 60.0

@export var cooldown: float = 1.5
@export var audio_stream: AudioStream

@export var rotation_speed := 10
@export_flags_3d_physics var collision_mask

@export var disabled : bool = false

var cooldown_timer := Timer.new()
var _spread:float = 0.0
var _target_coords:=Vector3.ZERO

func _ready():
	if disabled:
		return
	add_to_group("player_attack_origin")
	cooldown_timer.wait_time = cooldown
	cooldown_timer.autostart = false
	cooldown_timer.one_shot = true
	add_child(cooldown_timer)
	_spread = burst_spread/burst

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var _coords = Global.game.get_selected_world_coords()
	if _coords:
		_coords.y = self.global_position.y - 0.5
		_target_coords = _coords
		var ntransform = global_transform.looking_at(_coords, Vector3.UP, true)
		global_transform = global_transform.interpolate_with(ntransform, _delta*rotation_speed)
		#var nrotation = Quaternion(global_transform.basis).slerpni(Quaternion(ntransform.basis), rotation_speed)
		#global_transform = nrotation
		#rotation.y=lerp(rotation.y, Vector2(global_position.x,global_position.z).angle_to(Vector2(_target_coords.x, _target_coords.z)), _delta * rotation_speed)
		#look_at(l)
		#global_transform = global_transform.interpolate_with(ntransform, rotation_speed)

func _attack():
	if cooldown_timer.time_left == 0.0:
		for i in volley:
			if audio_stream:
				AudioManager.play_sfx(audio_stream)
			for j in burst:
				var k = j+0.5-float(burst)/2.0
				var b:Area3D = bullet.instantiate()
				b.origin = Global.game.player.node
				b.collision_mask = collision_mask
				Global.game.world_root.add_child(b)
				b.transform = global_transform
				b.rotation_degrees.y += (_spread*k)
			cooldown_timer.start()
			await get_tree().create_timer(volley_wait).timeout
