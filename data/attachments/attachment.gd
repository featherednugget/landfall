extends Resource
class_name AttachmentData

@export var id: StringName = &""
@export var name: String = ""
@export_multiline() var description: String = ""
@export var icon: Texture2D
@export var type:AttachmentType
@export var tier:AttachmentTier
@export var stackable : bool = true
@export var effects:Array[AttachmentEffect] = []
@export var scene: PackedScene

enum AttachmentType {
	UTILITY,
	DEFENCE,
	OFFENCE
}

enum AttachmentTier {
	SCRAP,
	STOCK
}
