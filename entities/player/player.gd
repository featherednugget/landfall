class_name Player
extends CharacterBody3D

@onready var _third_person_pcam:PhantomCamera3D=$ThirdPersonPCam
@onready var _attachment_pcam:=$AttachmentEditPCam
@onready var _camera: Camera3D = %Camera3D

@onready var _model: Node3D = $Model

@export var ghost_mode: bool = false

@export var move_speed := 15.0
@export var acceleration := 15.0
@export var stopping_speed := 40.0
@export var rotation_speed := 5.0

@export_category("Components")
@export var _health_component:HealthComponent
@export var _hitbox_component:HitboxComponent

@onready var _last_input_direction := global_basis.z

var _camera_input_direction:= Vector2.ZERO

var _default_attachment_pcam_transform

var mouse_sensitivity = 0.5

func _ready() -> void:
	add_to_group('savable_player')
	Global.game.player.health_component = _health_component
	Global.game.player.hitbox_component = _hitbox_component

	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	GlobalInput.connect("camera_zoom", _change_camera_zoom)
	Global.update_view_mode(Global.ViewModes.NORMAL)

	GlobalInput.toggle_attachment_edit_mode.connect(_toggle_attachment_mode)

	_health_component.destroyed.connect(_player_killed)
	
	_default_attachment_pcam_transform = _attachment_pcam.transform
	
	Global.game.player_loaded.emit()

func _player_killed(attack:Attack):
	Global.update_view_mode(Global.ViewModes.DISABLED)
	AudioManager.play_sfx(preload("res://assets/audio/muffled_bang_1.mp3"))
	print("[PLAYER] Player killed by a %s attack from %s" % [attack.DAMAGE_TYPES.keys()[attack.damage_type], attack.origin.name])
	$GPUParticles3D.emitting = true
	$CollisionShape3D.set_deferred("disabled", true)
	self.set_physics_process(false)
	$Model.hide()
	$Interact.queue_free()
	$Attachments.queue_free()
	Global.game.stats.deaths += 1
	
	await $GPUParticles3D.finished
	Global.game.respawn_player.emit()
	self.queue_free()


func _change_camera_zoom(zoom_in:bool = true):
	if zoom_in:
		_third_person_pcam.spring_length = clampf(_third_person_pcam.spring_length - 0.5, 5.0, 30.0)
	else:
		_third_person_pcam.spring_length = clampf(_third_person_pcam.spring_length + 0.5, 5.0, 30.0)

func _toggle_attachment_mode(on:bool)->void:
	if on:
		_attachment_pcam.transform = _default_attachment_pcam_transform
		_attachment_pcam.priority = 10
	else:
		_attachment_pcam.priority = 0

func _unhandled_input(event: InputEvent) -> void:
	var player_is_using_mouse := (
		event is InputEventMouseMotion and (Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED)
	)
	if player_is_using_mouse:
		_camera_input_direction.x = -event.relative.x * mouse_sensitivity
		_camera_input_direction.y = -event.relative.y * mouse_sensitivity

func _physics_process(delta: float) -> void:
	if Global.view_mode == Global.ViewModes.DRONE_MODIFICATION:
		_attachment_pcam.rotation_degrees.y += _camera_input_direction.x * delta * 100
		_attachment_pcam.rotation_degrees.x += _camera_input_direction.y * delta * 100
		_attachment_pcam.rotation_degrees.x = clamp(_attachment_pcam.rotation_degrees.x, -90, 40)
		
		
		_camera_input_direction = Vector2.ZERO
		
		var raw_input := GlobalInput.raw_movement_input
		var raw_vert := GlobalInput.raw_vertical_input
		var up : Vector3 = Vector3.UP
		var forward : Vector3 = _attachment_pcam.global_basis.z
		var right : Vector3 = _attachment_pcam.global_basis.x
		var move_direction := forward * raw_input.y + right * raw_input.x + up * raw_vert
		move_direction = move_direction.normalized()
		
		var target_position :Vector3= _attachment_pcam.position + move_direction * move_speed
		target_position.x = clamp(target_position.x, -8,8)
		target_position.y = clamp(target_position.y, 1, 20)
		target_position.z = clamp(target_position.z, -8,8)
	
		_attachment_pcam.position = _attachment_pcam.position.move_toward(target_position, acceleration * delta)
	
	else:
		var pcam_rotation_degrees = _third_person_pcam.get_third_person_rotation_degrees()
		pcam_rotation_degrees.y += _camera_input_direction.x * delta * 100
		pcam_rotation_degrees.x += _camera_input_direction.y * delta * 100
		pcam_rotation_degrees.x = clamp(pcam_rotation_degrees.x, -89, -15)
		_third_person_pcam.set_third_person_rotation_degrees(pcam_rotation_degrees)
		
		_camera_input_direction = Vector2.ZERO
		
		var raw_input := GlobalInput.raw_movement_input
		var forward : Vector3
		var right : Vector3
		if Global.view_mode == Global.ViewModes.MAP:
			forward = Vector3.BACK
			right = Vector3.RIGHT
		else:
			forward = _camera.global_basis.z
			right = _camera.global_basis.x
		var move_direction := forward * raw_input.y + right * raw_input.x
		move_direction.y = 0.0
		move_direction = move_direction.normalized()
		
		if move_direction.length() > 0.2:
			_last_input_direction = move_direction.normalized()
		
		var y_velocity := velocity.y
		velocity.y = 0.0
		velocity = velocity.move_toward(move_direction * move_speed, acceleration * delta)
		if is_equal_approx(move_direction.length_squared(), 0.0) and velocity.length_squared() < stopping_speed:
			velocity = Vector3.ZERO
		
		if not ghost_mode:
			velocity.y += y_velocity + get_gravity().y * delta * 4

		var target_angle = Vector3.BACK.signed_angle_to(_last_input_direction, Vector3.UP)
		_model.global_rotation.y = lerp_angle(_model.rotation.y, target_angle, rotation_speed * delta)
		move_and_slide()
