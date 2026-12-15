class_name SodaButton
extends CSGBox3D

signal on_interact
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var error_noise: AudioStreamPlayer = $ErrorNoise
@onready var click_noise: AudioStreamPlayer = $ClickNoise
@export var cost: int = 1
@onready var omni_light_3d: OmniLight3D = $OmniLight3D

@export_multiline() var tooltip := "PLACEHOLDER"

var disabled := false

var tooltipValues: Dictionary[String, String] = {}

func set_tooltip_value(find: String, replace: String) -> void:
	tooltipValues[find] = replace

func get_tooltip() -> String:
	var replacedTooltip := tooltip
	for key in tooltipValues:
		var find := "{%s}" % key
		var replace := tooltipValues[key]
		replacedTooltip = replacedTooltip.replace(find, replace)
	return replacedTooltip

func _ready() -> void:
	MinigameTracker.coins_changed.connect(_coins_changed)
	_coins_changed(0, MinigameTracker.coinsBalance)
	Night.night_changed.connect(_coins_changed.bind(0, MinigameTracker.coinsBalance))
	omni_light_3d.light_color = material.emission
	omni_light_3d.omni_range = 0.5
	omni_light_3d.light_energy = 0.25

func _coins_changed(_amount: int, total: int) -> void:
	if Night.is_daytime():
		set_disabled(true)
		return
	if not disabled:
		set_disabled(total < cost)

## This is so hacky, don't call this if there are external reasons why it might be disabled
## (such as being paused or only being able to buy it once in a night), because this will only
## check if it's affordable!!!
func _check_disabled() -> void:
	_coins_changed(0, MinigameTracker.coinsBalance)

func set_disabled(v: bool) -> void:
	disabled = v
	if disabled:
		material.emission_energy_multiplier = 0.0
	else:
		material.emission_energy_multiplier = 0.5

func interact(_player: DayPlayer = null) -> void:
	if animation_player.is_playing():
		return
	if not EventBus.showUIButtons:
		return
	click_noise.play()
	animation_player.play("pressed")
	if disabled:
		error_noise.play()
		return
	on_interact.emit()
	MinigameTracker.add_coins(-cost)
