extends Marker3D
class_name EntitySpawner


@export var entity: PackedScene


func _ready() -> void:
	Global.game.world_director.connect('finished',_world_loading_finished)
	
func _world_loading_finished():
	if entity:
		var e = entity.instantiate()
		Global.game.world_root.add_child(e)
		
