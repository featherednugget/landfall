extends Node3D
class_name PlayerAttachments

@export var base_visibility_radius:float = 10.0
var visibility_radius = 0.0

@onready var fog_clear := $FogVolume

func _ready() -> void:
	
	
	Global.game.update_attachments.connect(update_attachments)
	update_attachments()

func update_attachments():
	for attachment in Global.game.player.attachments:
		#var _applied_effects:Attachment
		for effect in attachment.effects:
			if effect.property not in self:
				print("attachment - '%s' not in player" % effect.property)
				continue
			var property = self[effect.property]
			self[effect.property] = _apply_effect(effect.operator, property, effect.value)
			print("attachment - updated '%s' from %s to %s" % [effect.property, property, self[effect.property]])
			
	fog_clear.size = Vector3(visibility_radius*2, 30.0, visibility_radius*2)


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
