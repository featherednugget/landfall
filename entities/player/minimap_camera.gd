extends Camera3D

func _ready() -> void:
	Global.game.fog_of_war.connect(_fog)

func _fog(enabled):
	self.environment.volumetric_fog_enabled = enabled

func _physics_process(_delta: float) -> void:
	if Global.game:
		self.global_position.x = Global.game.player.node.global_position.x
		self.global_position.z = Global.game.player.node.global_position.z
		
