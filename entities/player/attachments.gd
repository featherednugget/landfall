extends Node3D
class_name PlayerAttachments

@export var base_visibility_radius:float = 20.0


@onready var fog_clear := $FogVolume

func _ready() -> void:
	pass

func update_attachments():
	var _visibility_radius = base_visibility_radius
	fog_clear.size = Vector3(_visibility_radius*2, 30.0, _visibility_radius*2)
