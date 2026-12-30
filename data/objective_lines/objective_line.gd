extends Resource
class_name ObjectiveLine

signal completed

@export var id:StringName = &""
@export var name:String=""
@export var objective_list:Array[Objective]=[]
@export var _objective_script: Script

var objective_script:Node
var _current_objective_idx = 0
var _current:Objective 
func start():
	_current= current_objective()
	if _current.trigger_on_start:
		objective_script.call(_current.trigger_on_start)	

func current_objective()->Objective:
	return objective_list.get(_current_objective_idx)

func next_objective()->Objective:
	if _current.trigger_on_end:
		objective_script.call(_current.trigger_on_end)
	_current_objective_idx += 1
	if _current_objective_idx >= objective_list.size():
		completed.emit()
		return
	_current = current_objective()
	if _current.trigger_on_start:
		objective_script.call(_current.trigger_on_start)
	return _current
