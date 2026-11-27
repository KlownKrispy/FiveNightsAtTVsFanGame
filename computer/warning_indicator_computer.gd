extends TextureRect
@onready var error_sound: AudioStreamPlayer = $ErrorSound

func _ready() -> void:
	EventBus.internet_error_silence.connect(_internet_error_silence)
	EventBus.internet_low.connect(_internet_low)
	EventBus.internet_empty.connect(_internet_empty)
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _internet_error_silence() -> void:
	visible = false
	animation_player.stop()

func _internet_low() -> void:
	visible = true
	animation_player.play("warning")
	error_sound.play()

func _internet_empty() -> void:
	visible = true
	animation_player.play("urgent")
	error_sound.play()
