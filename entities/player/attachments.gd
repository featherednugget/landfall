extends Node3D
class_name PlayerAttachments

@export var base_visibility_radius:float = 20.0


@onready var fog_clear := $FogVolume

func _ready() -> void:
	pass

func update_attachments():
	var _visibility_radius = base_visibility_radius
	fog_clear.size = Vector3(_visibility_radius*2, 30.0, _visibility_radius*2)
	for attachment in Global.game.player.attachments:
		#var _applied_effects:Attachment
		for effect in attachment.effects:
			if !effect.property in self:
				continue
			var property = self[effect.property]
			property = _apply_effect(effect.operator, property, effect.value)


func _apply_effect(operator:AttachmentEffect.Operator, property:Variant, value:Variant)->Variant:
	match operator:
		AttachmentEffect.Operator.ADD:
			return property + value
		AttachmentEffect.Operator.SUBTRACT:
			return property - value
		AttachmentEffect.Operator.MULTIPLY:
			return property * value
		AttachmentEffect.Operator.DIVIDE:
			return property / value
		AttachmentEffect.Operator.POWER:
			return property ** value
		AttachmentEffect.Operator.NULLIFY:
			return null
		_:
			return null
