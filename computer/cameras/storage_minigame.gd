extends Control


var _winding = false
var maxWind: float:
	get: return Night.get_current_night().internetMaxWindSeconds
var windGracePeriod: float:
	get: return Night.get_current_night().internetWindGracePeriod
var windPerSecond: float:
	get: return Night.get_current_night().internetWindPerSecond

@onready var windAmount: float = maxWind
@onready var wind_grace_timer: Timer = $WindGraceTimer
@onready var wind_progress: TextureProgressBar = $WindButton/WindProgress
@onready var wind_button: Button = $WindButton

func _ready() -> void:
	Night.night_changed.connect(_night_changed)
	_night_changed()
	EventBus.on_internet_cheese_state_changed.connect(_on_cheese_state_changed)

var _isCheesed := false

func _on_cheese_state_changed(cheesed: bool):
	_isCheesed = cheesed

func _process(delta: float) -> void:
	if Night.is_paused():
		wind_progress.value = windAmount
		return
	if Night.is_daytime():
		process_mode = Node.PROCESS_MODE_DISABLED
		return
	var oldWind := windAmount
	if _winding:
		if windAmount <= 0:
			wind_grace_timer.stop()
		windAmount = clampf(windAmount + windPerSecond * delta, 0, maxWind)
	else:
		if not _isCheesed:
			windAmount = clampf(windAmount - delta, 0, maxWind)
		# Wind grace timer doesn't need to exist anymore now that it's a time dilation thing
		#if windAmount == 0 and wind_grace_timer.is_stopped() and not EventBus.forceCameraForward:
		#	wind_grace_timer.start(windGracePeriod)
	wind_progress.value = windAmount
	if oldWind >= 0.66 * maxWind and windAmount < 0.66 * maxWind:
		EventBus.internet_low.emit()
	if oldWind >= 0.33 * maxWind and windAmount < 0.33 * maxWind:
		EventBus.internet_empty.emit()
	if oldWind < 0.66 * maxWind and windAmount >= 0.66 * maxWind:
		EventBus.internet_error_silence.emit()

func _night_changed():
	if Night.get_current_night().internetActive:
		windAmount = Night.get_current_night().internetInitialWindAmount
		wind_progress.max_value = maxWind
		process_mode = Node.PROCESS_MODE_INHERIT
	else:
		wind_button.visible = false
		process_mode = Node.PROCESS_MODE_DISABLED

func _on_wind_button_button_up() -> void:
	_winding = false
func _on_wind_button_button_down() -> void:
	_winding = true

func _on_wind_grace_timer_timeout() -> void:
	pass #EventBus.wind_attack.emit()
