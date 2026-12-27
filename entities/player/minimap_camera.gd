extends Camera3D


func _physics_process(_delta: float) -> void:
	if Global.game.player.node:
		self.global_position.x = Global.game.player.node.global_position.x
		self.global_position.z = Global.game.player.node.global_position.z
		
