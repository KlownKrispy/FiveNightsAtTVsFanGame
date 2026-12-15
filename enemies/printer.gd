class_name Printer
extends Node3D
@onready var error_timer: Timer = $ErrorTimer

var _errored := false
var _workload: int = 0

enum PrinterError {
	NONE,
	LOW_PAPER,
	LOW_INK,
	LOW_HUNGER,
}

func _ready() -> void:
	Night.paused.connect(_night_paused)
	Night.unpaused.connect(_night_unpaused)
	Night.night_changed.connect(_night_changed)
	_night_changed()
	_begin_error_clock()
	EventBus.printer_error_resolved.connect(_on_error_resolved)
	Night.minute_passed.connect(_minute_passed)
	Night.time_skipped.connect(_time_skipped)

func _night_paused() -> void:
	error_timer.paused = true
func _night_unpaused() -> void:
	error_timer.paused = false

func _night_changed() -> void:
	if Night.get_current_night().printerActive and not Night.is_daytime():
		_workload = Night.get_current_night().printerWorkload
	else:
		_workload = 0

func _time_skipped(minutes: int) -> void:
	if _errored:
		return
	_workload = maxi(0, _workload - minutes)
	_check_night()

func _check_night() -> void:
	var elapsed := Night.get_current_time() - Night.get_current_night().nightTimeStart
	if _workload <= 0 and elapsed >= Night.get_current_night().nightLength:
		Night.end_night()

func _minute_passed() -> void:
	if _errored:
		return
	_workload -= 1
	_workload = maxi(0, _workload)
	_check_night()

func _begin_error_clock():
	_errored = false
	if Night.is_daytime():
		return
	var errorTime := randf_range(
		Night.get_current_night().printerMinimumErrorTime,
		Night.get_current_night().printerMaximumErrorTime
	)
	error_timer.start(errorTime)

func _on_error_resolved():
	if Night.is_daytime():
		return
	_begin_error_clock()

func _on_error_timer_timeout() -> void:
	var error: PrinterError = (
		PrinterError.values()
			.filter(_only_real_errors)
			.pick_random()
	)
	EventBus.printer_errored.emit(error)
	_errored = true

func _only_real_errors(e: Printer.PrinterError) -> bool:
	return e != PrinterError.NONE
