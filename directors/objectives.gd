extends Director
## Assigns and keeps track of Objectives. [br]
class_name ObjectivesDirector

@warning_ignore("unused_signal")
signal objective_completed
@warning_ignore("unused_signal")
signal objective_stage_completed
signal objective_updated(title:String, description:String)

var current_objective_line:ObjectiveLine

enum ObjectiveTypes {
	REACH,
	SURVIVE,
	BUILD,
	DESTROY
}

var _objective_script:Node

func _ready() -> void:
	priority = 0
	Global.game.objectives_director = self
	Global.game.player_loaded.connect(_on_player_load)
	
func run():
	load_objective_line('tutorial')
	var n:Node = Node.new()
	n.set_script(current_objective_line._objective_script)
	add_child(n)
	_objective_script = n
	current_objective_line.objective_script = n
	#_generate_objective(ObjectiveTypes.REACH)
	

func _on_player_load():
	start_objective_line()
	#objective_updated.emit(current_objective['title'],current_objective['description'])
	Global.game.player_loaded.disconnect(_on_player_load)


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
	if !current_objective_line:
		return
	var next:Objective = current_objective_line.next_objective()
	objective_updated.emit(next.title, next.description)

func load_objective_line(id):
	current_objective_line = load("res://data/objective_lines/%s.res" % id)
	current_objective_line.completed.connect(completed_objective_line)
	print("[OBJECTIVES] Loaded '%s' objective line" % id)

func start_objective_line():
	current_objective_line.start()
	var current:Objective = current_objective_line.current_objective()
	objective_updated.emit(current.title, current.description)
	print("[OBJECTIVES] Starting '%s'" % current_objective_line.name)

func completed_objective_line():
	print("[OBJECTIVES] Completed '%s'" % current_objective_line.name)
	current_objective_line.completed.disconnect(completed_objective_line)
	current_objective_line = null
	#_objective_script.set_script(null)
	_objective_script.free()
