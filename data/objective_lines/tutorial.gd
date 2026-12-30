extends Node


func _salvaged_vessel():
	var a = AttachmentRegistry.get_attachment('salvaged_radar')
	if a:
		Global.game.player.attachments.append(a)
		Global.game.update_attachments.emit()
	Global.game.enemy_wave_director._start_waves()
