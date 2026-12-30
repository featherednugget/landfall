extends StaticBody3D

@export var interaction_area:Area3D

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
