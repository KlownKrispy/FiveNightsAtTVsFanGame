class_name DayPlayer
extends CharacterBody3D
@onready var camera_3d: Camera3D = $Camera3D

@export var speed := 4.0
@export var friction := 16.0
@export var sensitivity := Vector2(0.25, 0.25)
@export var cameraUpdateSpeed := 100.0

var lastMouseMotion := Vector2.ZERO
var targetCameraAngle := Vector2.ZERO

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	EventBus.on_change_state.connect(_on_camera_change_state)

func _on_camera_change_state(_oldState: EventBus.CameraState, newState: EventBus.CameraState) -> void:
	if newState == EventBus.CameraState.FORWARD:
		onComputer = false
		camera_3d.make_current()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		crosshair.visible = true

var onComputer := false
@onready var computer_interact_ray: RayCast3D = $ComputerCamera/ComputerInteractRay

func _input_computer(event: InputEvent) -> void:
	if not onComputer:
		return
	if not computer_interact_ray.is_colliding():
		return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	var object := computer_interact_ray.get_collider()
	if object.name != "ComputerScreenCollider":
		return
	var area: Area3D = object
	if event is InputEventMouse:
		var cs: ComputerScreen = area.computer
		var cursor: Node2D = cs.get_node("Cursor")
		event.position = cursor.position
	area.computer.get_viewport().push_input(event)

func _input(event: InputEvent) -> void:
	if onComputer:
		_input_computer(event)
		return
	if event is not InputEventMouse:
		return
	if event is InputEventMouseMotion:
		var mevent: InputEventMouseMotion = event
		var rel := mevent.relative
		lastMouseMotion += rel
		return
@onready var interact_ray: RayCast3D = $Camera3D/InteractRay
@onready var animation_player: AnimationPlayer = $Camera3D/AnimationPlayer
@onready var computer_camera: Camera3D = $ComputerCamera
@onready var crosshair: TextureRect = $CenterContainer/Crosshair

func _show_computer(collider: Area3D) -> void:
	if "computer" not in collider:
		return
	onComputer = true
	collider.computer.show_computer()
	crosshair.visible = false
	var _positionIndexShow: int = 0
	var _rotationIndexShow: int = 0
	var _positionIndexReturn: int = 0
	var _rotationIndexReturn: int = 0
	for ti in animation_player.get_animation("show_computer").get_track_count():
		var path := animation_player.get_animation("show_computer").track_get_path(ti)
		if path == NodePath(".:position"):
			_positionIndexShow = ti
			continue
		if path == NodePath(".:rotation"):
			_rotationIndexShow = ti
			continue
	for ti in animation_player.get_animation("return_from_computer").get_track_count():
		var path := animation_player.get_animation("return_from_computer").track_get_path(ti)
		if path == NodePath(".:position"):
			_positionIndexReturn = ti
			continue
		if path == NodePath(".:rotation"):
			_rotationIndexReturn = ti
			continue
	var _target := Vector3(0, 1.977, -1.463) - camera_3d.global_position
	# this isn't working and i have no idea why
	#animation_player.get_animation("show_computer").track_insert_key(positionIndexShow, 0, camera_3d.position)
	#animation_player.get_animation("show_computer").track_insert_key(positionIndexShow, 0.5, target)
	
	#animation_player.get_animation("return_from_computer").track_insert_key(positionIndexReturn, 0, target)
	#animation_player.get_animation("return_from_computer").track_insert_key(positionIndexReturn, 0.5, camera_3d.position)
	
	#animation_player.get_animation("show_computer").track_insert_key(rotationIndexShow, 0, camera_3d.rotation)
	#animation_player.get_animation("show_computer").track_insert_key(rotationIndexShow, 0.5, -camera_3d.global_rotation)
	
	#animation_player.get_animation("return_from_computer").track_insert_key(rotationIndexReturn, 0, -camera_3d.global_rotation)
	#animation_player.get_animation("return_from_computer").track_insert_key(rotationIndexReturn, 0.5, camera_3d.rotation)
	
	visible = false
	#animation_player.play("show_computer")
	computer_camera.make_current()

func _interact() -> bool:
	if onComputer:
		return false
	if not interact_ray.is_colliding():
		return false
	if interact_ray.get_collider() is not Node3D:
		return false
	var collider: Node = interact_ray.get_collider()
	while collider != get_tree().root:
		if "interact" in collider:
			if collider.interact is Callable:
				break
		collider = collider.get_parent()
	if "interact" not in collider:
		return false
	if collider.interact is not Callable:
		return false
	if collider.name == "ComputerScreenCollider":
		_show_computer(collider)
		return true
	collider.interact(self)
	return true

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		if not _interact():
			Dialogue.hide()

func _physics_process(delta: float) -> void:
	if onComputer:
		return
	var direction := Input.get_vector("fps_left", "fps_right", "fps_forward", "fps_backward")
	if direction == Vector2.ZERO:
		velocity.x = lerpf(velocity.x, 0, delta * friction)
		velocity.z = lerpf(velocity.z, 0, delta * friction)
	else:
		var direction3D = Vector3(direction.x, 0, direction.y)
		direction3D *= speed
		var vec: Vector3 = basis * direction3D
		velocity.x = vec.x
		velocity.z = vec.z
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	if lastMouseMotion != Vector2.ZERO:
		targetCameraAngle += -lastMouseMotion * sensitivity * delta
		targetCameraAngle.y = clampf(targetCameraAngle.y, -PI/2, PI/2)
		lastMouseMotion = Vector2.ZERO
	_update_camera_angle(delta)

func _update_camera_angle(_delta: float) -> void:
	rotation.y = targetCameraAngle.x
	camera_3d.rotation.x = targetCameraAngle.y
	return
func _update_camera_angle_hmm(delta: float) -> void:
	var weight := 1.0 - exp(-delta * cameraUpdateSpeed)
	rotation.y = lerp_angle(rotation.y, targetCameraAngle.x, weight)
	camera_3d.rotation.x = lerp_angle(camera_3d.rotation.x, targetCameraAngle.y, weight)
