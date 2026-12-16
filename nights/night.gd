extends Node

@warning_ignore("unused_private_class_variable")
var _debugNight: NightConfig = preload("uid://jh2ryc63wusi")

var _night1: NightConfig = preload("uid://c3qheqxto73ab")
var _currentNight: NightConfig = _night1

var _minuteTimer: Timer = null

var _currentTime: int = 0

var _secondsPerMinute := 1

var _isDayTime := false
func set_daytime(isDay: bool) -> void:
	_isDayTime = isDay
	if isDay:
		night_changed.emit()
func is_daytime() -> bool:
	return _isDayTime
func is_nighttime() -> bool:
	return not is_daytime()

func get_current_time() -> int:
	return _currentTime

## Returns the clock hour (in 24 hour format!)
func get_clock_hour() -> int:
	@warning_ignore("integer_division")
	var hour: int = _currentTime / 60
	if _currentTime < 0:
		# Floor without float math by subtracting 59 before division
		@warning_ignore("integer_division")
		hour = (_currentTime - 59) / 60
	while hour < 0:
		hour += 24
	return hour

## Returns the clock minute (0-59)
func get_clock_minute() -> int:
	return posmod(_currentTime, 60)

func get_overtime_amount() -> int:
	var overtime: int = get_current_time() - get_current_night().nightTimeStart - get_current_night().nightLength
	overtime = maxi(overtime, 0) # clamp to 0 minimum, no negative overtime!
	return overtime

func is_in_overtime() -> bool:
	return (get_overtime_amount() > 0)

var excessOvertimeCount: int = 0
var maxExcessOvertime: int = 1

func end_night() -> void:
	var overtime: int = get_current_time() - get_current_night().nightTimeStart - get_current_night().nightLength
	if overtime >= get_current_night().maxOvertime:
		excessOvertimeCount += 1
		if excessOvertimeCount > maxExcessOvertime:
			print("Too much overtime! Game over! TODO")
			get_tree().quit()
	if overtime <= 0:
		print("TODO zero overtime")
	var scn := _next_night()
	if scn == null:
		get_tree().exit(0)
	if get_tree().change_scene_to_packed(scn) != Error.OK:
		print("Uhhh failed to change scene? ", scn)
		get_tree().exit(1)

func _next_night() -> PackedScene:
	if get_current_night().nextNight == null:
		return null
	var next: PackedScene = get_current_night().dayTransitionScene
	if next != null:
		return next
	next = get_current_night().dayScene
	if next != null:
		return next
	next = get_current_night().nightTransitionScene
	if next != null:
		return next
	next = get_current_night().nextNight.nightScene
	return next

func _ready() -> void:
	_minuteTimer = Timer.new()
	_minuteTimer.one_shot = true
	add_child(_minuteTimer)
	_minuteTimer.timeout.connect(_on_minute_timer_timeout)
	EventBus.internet_empty.connect(_on_internet_empty)
	EventBus.internet_low.connect(_on_internet_low)
	EventBus.internet_error_silence.connect(_on_internet_fullish)

var _activeTimeDilation := 1.0
func _on_internet_empty() -> void:
	_activeTimeDilation = get_current_night().internetEmptyTimeDilation
func _on_internet_low() -> void:
	_activeTimeDilation = get_current_night().internetNormalTimeDilation
func _on_internet_fullish() -> void:
	_activeTimeDilation = get_current_night().internetBonusTimeDilation

func get_time_dilation() -> float:
	if not get_current_night().internetActive:
		return 1.0
	return _activeTimeDilation

func get_current_seconds_per_minute() -> float:
	return _secondsPerMinute * get_time_dilation()

func start_night() -> void:
	_currentTime = get_current_night().nightTimeStart
	_activeTimeDilation = get_current_night().internetBonusTimeDilation
	_minuteTimer.start(get_current_seconds_per_minute())
	night_changed.emit()
	time_changed.emit()

func get_current_night() -> NightConfig:
	return _currentNight

func _on_minute_timer_timeout() -> void:
	_minuteTimer.start(get_current_seconds_per_minute())
	if is_paused() or is_daytime():
		return
	_currentTime += 1
	minute_passed.emit()
	time_changed.emit()
	if (_currentTime % 60) == 0:
		hour_passed.emit()

func reverse_time(minutes: int) -> void:
	if minutes <= 0:
		return
	var minTime := get_current_night().nightTimeStart
	_currentTime = maxi(_currentTime - minutes, minTime)
	time_changed.emit()
func skip_time(minutes: int) -> void:
	if minutes <= 0:
		return
	var maxTime := get_current_night().nightTimeStart + get_current_night().nightLength
	var oldTime := _currentTime
	_currentTime = mini(_currentTime + minutes, maxTime)
	time_changed.emit()
	time_skipped.emit(_currentTime - oldTime)

func is_paused() -> bool:
	return _callRunning

var _callRunning := false

var callRunning: bool:
	get:
		return _callRunning
	set(v):
		var wasPaused := is_paused()
		if v and not wasPaused:
			paused.emit()
		_callRunning = v
		if wasPaused and not is_paused():
			unpaused.emit()

signal night_changed

signal time_changed
signal minute_passed
signal hour_passed

signal time_skipped(minutes: int)

signal paused
signal unpaused
