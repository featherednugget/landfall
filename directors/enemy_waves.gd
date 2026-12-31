extends Director
class_name EnemyWavesDirector

signal spawned_wave(enemy_count:int, wave_count:int)

#var _enemy_list:Array[Enemy] = []
var wave_size = 0
var wave_number = 0

var _enemy_data:EnemyData

var wave_timer := Timer.new()
@export var wave_wait:float = 90
var spawning_enemies:=false

func _ready() -> void:
	Global.game.enemy_wave_director = self
	priority = 1
	wave_timer.autostart = false
	wave_timer.one_shot = false
	wave_timer.wait_time = wave_wait
	wave_timer.timeout.connect(_spawn_wave)
	add_child(wave_timer)
	#Global.game.directors_loaded.connect(_start_waves)
	_enemy_data = EnemyRegistry.get_enemy('testing_enemy')


func _start_waves():
	_spawn_wave(4, false)
	spawning_enemies = true
	wave_timer.start()
	print("[ENEMY_WAVE] Started enemy wave spawning")

func _spawn_wave(enemy_count:int=-1, increment_wave:bool=true):
	Global.game.world_director.nav_region.bake_navigation_mesh()
	if increment_wave:
		wave_number += 1
	if enemy_count <= 0:
		wave_size = calculate_wave_size(wave_number)
	else:
		wave_size = enemy_count
	print("[ENEMY_WAVES] Spawing wave #%s with %s enemies" % [wave_number, wave_size])
	for i in wave_size:
		var _enemy_spawn_position = Vector3(randi_range(-10,10),randi_range(5,10),randi_range(-10,10))
		var e:Enemy = _enemy_data.scene.instantiate()
		add_child(e)
		e.global_position = _enemy_spawn_position
	spawned_wave.emit(wave_number)

func calculate_wave_size(wave:int)->int:
	return ceili(float(wave)/4.0)
