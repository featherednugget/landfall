extends MeshInstance3D
class_name StructureMesh

@export var skip_mesh :bool = false

func set_material_override_shader_parameter(parameter, value):
	if material_override:
		material_override.set_shader_parameter(parameter, value)
