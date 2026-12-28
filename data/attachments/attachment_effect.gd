extends Resource
class_name AttachmentEffect

@export var property:StringName=&""
@export var operator: Operator
@export var value:float=0.0
@export var stackable:bool=true


enum Operator {
	ADD,
	SUBTRACT,
	MULTIPLY,
	DIVIDE,
	POWER,
	NULLIFY
}
