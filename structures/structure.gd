extends StaticBody3D
class_name Structure

signal finished_building


@export var structure_id:StringName=&""
@export_category('Components')
@export var health_component: HealthComponent
@export var hitbox_component: HitboxComponent

@export var meshes: Node3D
@export var fog_clear: Node3D
@export var holo_free: Node3D
@export var prebuilt:=false


var powered : float = 0.0

var hologram:=false
var _built = false

var _current_build_time:float = 0.0

var build_time:float
var _mesh_group:String=""

func _ready() -> void:
	_built = prebuilt
	_mesh_group = str(self)+"_mesh"
	for m in find_children("*","StructureMesh"):
		if !m.skip_mesh:
			m.add_to_group(_mesh_group)
	if hologram:
		$CollisionShape3D.set_deferred('disabled', true)
		health_component.free()
		hitbox_component.free()
		if fog_clear:
			fog_clear.free()
		if holo_free:
			holo_free.queue_free()
	else:
		add_to_group('savable_structures')
		health_component.connect('damaged', _damaged)
		input_event.connect(_on_input_event)
		if prebuilt:
			set_all_material_overlay(load("res://assets/materials/structure_break.tres").duplicate())
			_structure_ready()
		else:
			set_all_material_override(load("res://assets/materials/structure_build.tres").duplicate())
			set_all_material_override_sp('dissolve_value',0.0)

func load_data(structure_data: StructureData)->void:
	build_time = structure_data.time_to_build
	health_component.max_health = structure_data.health
	health_component.update()
	structure_id = structure_data.id

func _structure_ready():
	pass

func _on_input_event(_camera, event, _click_position, _click_normal, _shape_idx):
	if _built:
		var mouse_click = event as InputEventMouseButton
		if mouse_click and mouse_click.button_index == MOUSE_BUTTON_LEFT and mouse_click.pressed:
			_structure_left_clicked()
func update_power(_power):
	pass

func _structure_left_clicked():
	pass

func set_all_material_override(material:Material)->void:
	get_tree().set_group(_mesh_group,'material_override', material)

func set_all_material_override_sp(shader_param:String, value)->void:
	get_tree().call_group(_mesh_group, "set_material_override_shader_parameter", shader_param, value)

func set_all_material_overlay(material:Material)->void:
	get_tree().set_group(_mesh_group,'material_overlay', material)

func set_all_material_overlay_sp(shader_param:String, value)->void:
	get_tree().call_group(_mesh_group, "set_material_overlay_shader_parameter", shader_param, value)


func can_build_material():
	set_all_material_override(preload("res://assets/materials/wireframe-green.tres"))

func no_resource_material():
	set_all_material_override(preload("res://assets/materials/wireframe-orange.tres"))

func cant_build_material():
	set_all_material_override(preload("res://assets/materials/wireframe-red.tres"))

func build(delta:float)->bool:
	_current_build_time += delta
	if _current_build_time >= build_time or Settings.instant_build:
		AudioManager.play_sfx(preload("res://assets/audio/structure_finished_build.wav"))
		set_all_material_override(null)
		set_all_material_overlay(load("res://assets/materials/structure_break.tres").duplicate())
		_built = true
		print('-BUILD- Finished building %s' % name)
		_structure_ready()
		Global.game.built_structure.emit(structure_id)
		return true
	var build_progress =  _current_build_time/build_time
	set_all_material_override_sp('dissolve_value',build_progress)
	#print(build_progress)	
	finished_building.emit()
	return false

func _damaged():
	if !_built:
		queue_free()
		return
	set_all_material_overlay_sp('dissolve_value',1.0-health_component.health/health_component.max_health)


func save_data(save_file: FileAccess):
	save_file.store_var(global_transform)
	
