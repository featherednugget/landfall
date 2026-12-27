extends Structure
class_name Nexus

func _structure_ready():
	Global.game.player.primary_base = self
	health_component.destroyed.connect(_on_destroy)

func _on_destroy(attack:Attack):
	Global.update_view_mode(Global.ViewModes.EXTERNAL_UI)
	Global.game.player_base_destroyed.emit()
	AudioManager.play_sfx(preload("res://assets/audio/impact_1.ogg"))
	print("Player killed by a %s attack from %s" % [attack.DAMAGE_TYPES.keys()[attack.damage_type], attack.origin])
	$GPUParticles3D.emitting = true
	$CollisionShape3D.set_deferred("disabled", true)
	self.set_physics_process(false)
	$Model.hide()
	
	await $GPUParticles3D.finished
	self.queue_free()
