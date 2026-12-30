extends Node

func _auto_advance():
	await get_tree().create_timer(2).timeout
	Global.game.objectives_director.next_objective()

func salvage_radar():
	var a = AttachmentRegistry.get_attachment('salvaged_radar')
	if a:
		Global.game.player.attachments.append(a)
		Global.game.update_attachments.emit()

func salvage_guns():
	Global.game.player.attachment_manager.recieve_stock_guns()

func build_nexus():
	var lp = Global.game.player.primary_base
	lp.hide()
	var b:Nexus = preload('res://structures/nexus/nexus_starter.tscn').instantiate()
	Global.game.world_root.add_child(b)
	b.global_position = lp.global_position
	lp.queue_free()

	Global.game.enemy_wave_director._start_waves()
