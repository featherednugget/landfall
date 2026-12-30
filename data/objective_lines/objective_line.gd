extends Resource
class_name ObjectiveLine

@export var id:StringName = &""
@export var name:String=""
@export var objective_list:Array[Objective]=[]
@export var _objective_script: Script

var objective_script:Node
var _current_objective_idx = 0
var _current:Objective


func current_objective()->Objective:
	return objective_list.get(_current_objective_idx)

func next_objective()->Objective:
	_current = current_objective()
	if _current.trigger_on_end:
		objective_script.call(_current.trigger_on_end)
	_current_objective_idx += 1
	_current = current_objective()
	if _current.trigger_on_start:
		objective_script.call(_current.trigger_on_start)
	return _current
