extends Node

func register_game_commands():
	LimboConsole.register_command( _give_player, "give", "Give the player a resource/attachment")
	var give_list = []
	var resource_list := ResourceRegistry.list_resources()
	give_list.append_array(resource_list.map(func(resource):return "resource:%s"%resource.id))
	var attachment_list := AttachmentRegistry.list_attachments()
	give_list.append_array(attachment_list.map(func(attachment):return "attachment:%s"%attachment.id))
	LimboConsole.add_argument_autocomplete_source("give", 0,
		func(): return give_list
	)
	
	LimboConsole.register_command(_skip_tutorial, "skip_tutorial", "Skip the tutorial")
	
	LimboConsole.register_command(_change_insta_build, "cheats instant_build", "Bypass the build time")
	LimboConsole.add_argument_autocomplete_source("cheats instant_build", 0,
		func(): return ['toggle','on','off']
	)

	LimboConsole.register_command(_change_build_reqs, "cheats no_build_requirements", "Bypass the build material requirements")
	LimboConsole.add_argument_autocomplete_source("cheats no_build_requirements", 0,
		func(): return ['toggle','on','off']
	)
	
	LimboConsole.register_command(_fog_of_war, "cheats fog_of_war", "Toggle the fog of war")
	LimboConsole.add_argument_autocomplete_source("cheats fog_of_war", 0,
		func(): return ['toggle','on','off']
	)
	
	LimboConsole.register_command(_chunk_boundaries, "debug toggle_chunk_boundaries")

	LimboConsole.register_command(_spawn_entity, "spawn")
	var entity_list := EnemyRegistry.list_enemies()
	LimboConsole.add_argument_autocomplete_source("spawn", 0,
		func(): return entity_list.map(func(entity):return entity.id)
	)
	
	LimboConsole.register_command(_damage_entity, "damage")
	LimboConsole.add_argument_autocomplete_source("damage", 0,
		func(): return ['player']
	)
	var damage_types = Attack.DAMAGE_TYPES.keys().map(func(t:String): return t.to_upper())
	LimboConsole.add_argument_autocomplete_source("damage", 2,
		func(): return damage_types
	)

	LimboConsole.register_command(_trigger_base_destroy, "trigger base_destroy")


func _skip_tutorial():
	if !Global.game.objectives_director.current_objective_line:
		LimboConsole.unregister_command("skip_tutorial")
		return
	if Global.game.objectives_director.current_objective_line.id != 'tutorial':
		LimboConsole.unregister_command("skip_tutorial")
		return
	Global.game.player.attachment_manager.receive_stock_guns()
	Global.game.player.attachment_manager.receive_stock_radar()
	Global.game.objectives_director.current_objective_line.objective_script.call("build_nexus")
	Global.game.objectives_director.objective_updated.emit("UNKNOWN_OBJECTIVE", "[i] Data File Corrupted [/i]")
	LimboConsole.print_line("[skip_tutorial] Skipped tutorial")
	LimboConsole.unregister_command("skip_tutorial")

func _trigger_base_destroy():
	Global.game.player_base_destroyed.emit()

func _damage_entity(entity, damage, type):
	match entity:
		'player':
			var a = Attack.new()
			a.damage_type = a.DAMAGE_TYPES.get(type)
			a.attack_damage = damage
			Global.game.player.health_component.damage(a)
			LimboConsole.print_line("[console] applied %s %s damage to player" % [damage, type])
		_:
			LimboConsole.error("[damage] %s is not a valid entity. are you sure it's still alive?" % entity)

func _give_player(id:String, amount:int=1):
	if Global.game.player.node:
		var split_id = id.split(':')
		if split_id[0] == 'resource':
			var resource_id = split_id[1]
			var r = ResourceRegistry.get_resource(resource_id)
			if r:
				var left = Global.game.player.inventory.add_resource(r, int(amount))
				if left>0:
					LimboConsole.print_line("[give] Player [%s %s]. Failed to give %s" % [r.name, amount, left])
				else:
					LimboConsole.print_line("[give] Player [%s %s]." % [r.name, amount])
				
			else:
				LimboConsole.error('[give] %s does not exist'%resource_id)
		elif split_id[0] == 'attachment':
			var attachment_id = split_id[1]
			var a = AttachmentRegistry.get_attachment(attachment_id)
			if a:
				Global.game.player.attachments.append(a)
				LimboConsole.print_line("[give] Player [%s]." % a.name)
				Global.game.update_attachments.emit()
			else:
				LimboConsole.error('[give] %s does not exist'%attachment_id)
	else:
		LimboConsole.error('[give] not in game, cannot give')

func _spawn_entity(enemy_id:String, x:int, y:int, z:int):
	var enemy_data :EnemyData= EnemyRegistry.get_enemy(enemy_id)
	if !enemy_data:
		LimboConsole.error("[spawn] %s is not a valid enemy id" % enemy_id)
	var e:Enemy=enemy_data.scene.instantiate()
	Global.game.world_root.add_child(e)
	e.global_position = Vector3(x,y,z)
	LimboConsole.print_line("[spawn] spawned %s at (%s,%s,%s)" % [enemy_id,x,y,z])

func _change_insta_build(option:String):
	match option:
		'toggle':
			Settings.instant_build = !Settings.instant_build
		'on':
			Settings.instant_build = true
		'off':
			Settings.instant_build = false
		_:
			LimboConsole.error("[cheats instant_build] %s is not a valid option" % option)
			return
	LimboConsole.print_line("[cheats instant_build] set to %s" % Settings.instant_build)

func _change_build_reqs(option:String):
	match option:
		'toggle':
			Settings.no_build_reqs = !Settings.no_build_reqs
		'on':
			Settings.no_build_reqs = true
		'off':
			Settings.no_build_reqs = false
		_:
			LimboConsole.error("[cheats no_build_requirements] %s is not a valid option" % option)
			return
	LimboConsole.print_line("[cheats no_build_requirements] set to %s" % Settings.no_build_reqs)

func _fog_of_war(option:String):
	if !Global.game.environment_director:
		LimboConsole.print_line("[cheats fog_of_war] not in game")
		
	match option:
		'toggle':
			Global.game.environment_director.wenvironment.environment.volumetric_fog_enabled =  !Global.game.environment_director.wenvironment.environment.volumetric_fog_enabled
		'on':
			Global.game.environment_director.wenvironment.environment.volumetric_fog_enabled =  true
		'off':
			Global.game.environment_director.wenvironment.environment.volumetric_fog_enabled =  false
		_:
			LimboConsole.error("[cheats fog_of_war] %s is not a valid option" % option)
			return
	Global.game.fog_of_war.emit(Global.game.environment_director.wenvironment.environment.volumetric_fog_enabled)
	LimboConsole.print_line("[cheats fog_of_war] set to %s" % Global.game.environment_director.wenvironment.environment.volumetric_fog_enabled)

func _chunk_boundaries():
	# chunk_director
	Global.game.world_director._toggle_chunk_boundaries()
	LimboConsole.print_line("[debug toggle_chunk_boundaries] toggled")

func unregister_game_commands():
	LimboConsole.unregister_command("give")
	LimboConsole.unregister_command("cheats instant_build")
	LimboConsole.unregister_command("cheats no_build_requirements")
	LimboConsole.unregister_command("cheats fog_of_war")
	LimboConsole.unregister_command("debug toggle_chunk_boundaries")
	LimboConsole.unregister_command("spawn")
	LimboConsole.unregister_command("damage")
	LimboConsole.unregister_command("trigger base_destroy")
	LimboConsole.unregister_command("skip_tutorial")
