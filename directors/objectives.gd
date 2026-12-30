extends Director
## Assigns and keeps track of Objectives. [br]
class_name ObjectivesDirector

@warning_ignore("unused_signal")
signal objective_completed
@warning_ignore("unused_signal")
signal objective_stage_completed
signal objective_updated(title:String, description:String)

var current_objective

enum ObjectiveTypes {
	REACH,
	SURVIVE,
	BUILD,
	DESTROY
}

func _ready() -> void:
	priority = 0
	Global.game.objectives_director = self
	Global.game.player_loaded.connect(_on_player_load)
	
func run():
	#_generate_objective(ObjectiveTypes.REACH)
	pass
func _on_player_load():
	#objective_updated.emit(current_objective['title'],current_objective['description'])
	load_objective_line('tutorial')
	Global.game.player_loaded.disconnect(_on_player_load)
	print('[OBJECTIVES] Loaded')


func _generate_objective(type:ObjectiveTypes):
	match type:
		ObjectiveTypes.REACH:
			var target_location = Vector3(randi_range(300,500)*[1,-1].pick_random(),0, randi_range(300,500)*[-1,1].pick_random())
			var ta := Area3D.new()
			var ta_c := CollisionShape3D.new()
			var ta_c_s := BoxShape3D.new()
			ta_c_s.size = Vector3(10,10,10)
			ta_c.shape = ta_c_s
			ta.add_child(ta_c)
			ta.collision_mask = 2
			Global.game.world_root.add_child(ta)
			objective_updated.emit('Investigate ' + str(target_location), 'There might be more information about the crash.')
			ta.global_position = target_location
			ta.connect('body_entered', _body_entered_objective_area)


func _body_entered_objective_area(body):
	print('enter')
	if body == Global.game.player.node: 
		objective_updated.emit('Nothing', 'You find nothing... (you\'ve finished the game)')

func next_objective():
	objective_updated.emit('???','[i]survive[/i]')

func load_objective_line(id):
	current_objective = load("res://data/objective_lines/%s.gd" % id)
