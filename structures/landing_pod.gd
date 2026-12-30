extends StaticBody3D

@export var interaction_area:Area3D

var _player_in_range := false
var _salvage_time = 2.0
var _current_salvage_time = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interaction_area.body_entered.connect(_on_body_enter)
	interaction_area.body_exited.connect(_on_body_exit)

func _on_body_enter(body):
	if body is Player:
		GlobalInput.add_interaction_prompt.emit(self, "Hold F to salvage")

func _on_body_exit(body):
	if body is Player:
		GlobalInput.remove_interaction_prompt.emit(self)

func _process(delta: float) -> void:
	if GlobalInput.interacting and interaction_area.overlaps_body(Global.game.player.node):
		_current_salvage_time += delta
		if _current_salvage_time >= _salvage_time:
			var b:Nexus = preload('res://structures/nexus/nexus_starter.tscn').instantiate()
			Global.game.world_root.add_child(b)
			b.global_position = global_position
			Global.game.objectives_director.next_objective()
			self.queue_free()
