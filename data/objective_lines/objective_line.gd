extends Resource
class_name ObjectiveLine

@export var id:StringName = &""
@export var name:String=""
@export var objective_list:Array[Objective]=[]
@export var objective_script: Script


var _current_objective_idx = 0
var _current:Objective

func _init() -> void:
	#_objective_script = objective_script.
	_current = current_objective()

func current_objective():
	return objective_list.get(_current_objective_idx)

func next_objective():
	objective_script.call(_current.trigger_on_end)
	_current_objective_idx += 1
	_current = current_objective()
	objective_script.call(_current.trigger_on_start)
