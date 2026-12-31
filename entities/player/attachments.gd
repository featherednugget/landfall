extends Node3D
class_name PlayerAttachments

@export var base_visibility_radius:float = 10.0
var visibility_radius = 0.0

@onready var fog_clear := %ClearFog

var property_update_map = {
	'visibility_radius':_update_visibility_radius
}


func _ready() -> void:
	visibility_radius = base_visibility_radius
	for update in property_update_map.values():
		update.call()
	Global.game.update_attachments.connect(update_attachments)
	update_attachments()
	Global.game.player.attachment_manager = self

func receive_stock_guns():
	if $Weapons/AttachmentMarker.get_child_count() != 0 or $Weapons/AttachmentMarker2.get_child_count() != 0:
		return
	var g = preload("res://scenes/attachments/basic_player_gun.tscn").instantiate()
	$Weapons/AttachmentMarker.add_child(g)
	var h = preload("res://scenes/attachments/basic_player_gun.tscn").instantiate()
	$Weapons/AttachmentMarker2.add_child(h)

func receive_stock_radar():
	var a = AttachmentRegistry.get_attachment('salvaged_radar')
	if a:
		if a in Global.game.player.attachments:
			return
		Global.game.player.attachments.append(a)
		Global.game.update_attachments.emit()

func update_attachments():
	var _seen_properties = []
	for attachment in Global.game.player.attachments:
		#var _applied_effects:Attachment
		for effect in attachment.effects:
			if effect.property not in self:
				print("-ATTACHMENT- '%s' not in player" % effect.property)
				continue
			var property;
			if effect.property not in _seen_properties:
				property = self["base_"+effect.property]
				_seen_properties.append(effect.property)
			else:
				property = self[effect.property]
			self[effect.property] = _apply_effect(effect.operator, property, effect.value)
			property_update_map.get(effect.property, _no_update).call()
			print("-ATTACHMENT- %s : Modified '%s' from %s to %s" % [attachment.name, effect.property, property, self[effect.property]])

func _update_visibility_radius():
	fog_clear.size = Vector3(visibility_radius*2, 30.0, visibility_radius*2)
	print('-ATTACHMENT- visibility_range updated')

func _no_update():
	pass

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
