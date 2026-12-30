extends Resource
class_name ObjectiveLine

@export var id:StringName = &""
@export var name:String=""
@export var objective_list:Array[Objective]=[]

var _current_objective_idx = 0

func current_objective():
	return objective_list[_current_objective_idx]

func next_objective():
	_current_objective_idx += 1
	return current_objective()
