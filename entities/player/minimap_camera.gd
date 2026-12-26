extends Camera3D


func _physics_process(_delta: float) -> void:
	if Global.player.node:
		self.global_position.x = Global.player.node.global_position.x
		self.global_position.z = Global.player.node.global_position.z
		
