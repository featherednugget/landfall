extends Resource
class_name Objective

@export var title:String=""
@export_multiline() var description: String = ""
@export var type:ObjectiveTypes
@export var trigger_on_start:StringName = &""
@export var trigger_on_end:StringName=&""

enum ObjectiveTypes {
	STAGE,
	MILESTONE,
	COMPLETE
}
