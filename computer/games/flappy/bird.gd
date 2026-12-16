extends CharacterBody2D

@export var gravity := Vector2(0, 500)
@export var jumpVelocity := Vector2(0, -250)
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var dead := false

signal died
signal scored

var timeSinceFlap := 0.0
@onready var _initialPosition: Vector2 = position

func _ready() -> void:
	reset()
func reset() -> void:
	timeSinceFlap = 0.0
	dead = false
	position = _initialPosition
	animated_sprite_2d.play("default")
	velocity = Vector2.ZERO
	rotation = 0

func _jump() -> void:
	if dead:
		return
	if velocity.y > 0:
			velocity = jumpVelocity
	else:
		velocity += jumpVelocity
	if velocity.y < -500:
		velocity.y = -500
	animated_sprite_2d.play("flap")
	timeSinceFlap = 0

func _unhandled_input(event: InputEvent) -> void:
	if event is not InputEventMouseButton:
		return
	var mevent: InputEventMouseButton = event
	if not mevent.pressed:
		return
	if mevent.button_index != MOUSE_BUTTON_LEFT:
		return
	_jump()

func _physics_process(delta: float) -> void:
	timeSinceFlap += delta
	velocity += gravity * delta
	if Input.is_action_just_pressed("flappy_flap"):
		_jump()
	move_and_slide()
	rotation = PI/4.0 * minf(timeSinceFlap, 1) / 1
	if not dead and (is_on_ceiling() or is_on_wall() or is_on_floor()):
		dead = true
		animated_sprite_2d.play("die")
		velocity = Vector2.ZERO
		died.emit()


func _on_score_checker_area_entered(_area: Area2D) -> void:
	if not dead:
		scored.emit()
