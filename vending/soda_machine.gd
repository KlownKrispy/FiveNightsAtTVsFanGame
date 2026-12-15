extends Node3D

@onready var cheese_button: SodaButton = $CheeseButton
@onready var time_forward_button: SodaButton = $TimeForwardButton
@onready var time_backward_button: SodaButton = $TimeBackwardButton
@onready var investment_button: SodaButton = $InvestmentButton

@export var cheeseMaxPerNight: int = 1
var cheesesThisNight: int = 0
@export var cheeseDuration: int = 120

@export var investmentMinutesPerToken: int = 120
var investmentMinutes: int = 0
@export var investmentMaxPerNight: int = 1
var investmentsThisNight: int = 0

@export var timeForwardDuration: int = 120
@export var timeForwardMaxPerNight: int = 1
var timeForwardThisNight: int = 0

@export var timeBackwardDuration: int = 120
@export var timeBackwardMaxPerNight: int = 1
var timeBackwardThisNight: int = 0


func _ready() -> void:
	Night.minute_passed.connect(_on_minute_passed)
	EventBus.printer_errored.connect(_on_printer_errored)
	EventBus.printer_error_resolved.connect(_on_printer_error_resolved)
	Night.paused.connect(_night_paused)
	Night.unpaused.connect(_night_unpaused)
	_update_tooltips()

func _night_paused() -> void:
	cheese_button.set_disabled(true)
	time_forward_button.set_disabled(true)
	time_backward_button.set_disabled(true)
	investment_button.set_disabled(true)
func _night_unpaused() -> void:
	cheese_button._check_disabled()
	time_forward_button._check_disabled()
	time_backward_button._check_disabled()
	investment_button._check_disabled()

func _pluralize(singular: String, amount: int) -> String:
	if amount == 1:
		return singular
	return singular + "s"

func _stringify_duration_positive(i: int) -> String:
	@warning_ignore("integer_division")
	var hours: int = int(i / 60)
	var minutes: int = i % 60
	if hours <= 0:
		return "%d %s" % [minutes, _pluralize("minute", minutes)]
	if minutes == 0:
		return "%d %s" % [hours, _pluralize("hour", hours)]
	return "%d %s and %d %s" % [
		hours, _pluralize("hour", hours),
		minutes, _pluralize("minute", minutes),
	]

func _stringify_duration(i: int) -> String:
	var posStr := _stringify_duration_positive(absi(i))
	if i >= 0:
		return posStr
	return posStr + " ago"

func _update_tooltips() -> void:
	cheese_button.set_tooltip_value("duration", _stringify_duration(cheeseDuration))
	cheese_button.set_tooltip_value("uses", str(cheeseMaxPerNight - cheesesThisNight))

	investment_button.set_tooltip_value("duration", _stringify_duration(cheeseDuration))
	investment_button.set_tooltip_value("uses", str(investmentMaxPerNight - investmentsThisNight))
	
	time_forward_button.set_tooltip_value("duration", _stringify_duration(timeForwardDuration))
	time_forward_button.set_tooltip_value("uses", str(timeForwardMaxPerNight - timeForwardThisNight))
	
	time_backward_button.set_tooltip_value("duration", _stringify_duration(timeBackwardDuration))
	time_backward_button.set_tooltip_value("uses", str(timeBackwardMaxPerNight - timeBackwardThisNight))

@onready var cheez_ui: Control = $CheezUI

func _hide_cheez_ui() -> void:
	cheez_ui.visible = false
	EventBus.showUIButtons = true
func _show_cheez_ui() -> void:
	cheez_ui.visible = true
	EventBus.showUIButtons = false

func _on_cheez_button_on_interact() -> void:
	_show_cheez_ui()

func _on_cheez_ui_exited() -> void:
	_hide_cheez_ui()

func _on_cheez_ui_canceled() -> void:
	MinigameTracker.add_coins(cheese_button.cost)

func _on_cheez_ui_cheese_selected() -> void:
	cheesesThisNight += 1
	if cheesesThisNight >= cheeseMaxPerNight:
		cheese_button.set_disabled(true)

var investing := false

func _on_investment_button_on_interact() -> void:
	investmentsThisNight += 1
	if investmentsThisNight >= investmentMaxPerNight:
		investment_button.set_disabled(true)
	investing = true

func _on_minute_passed() -> void:
	if Night.is_in_overtime():
		time_backward_button.set_disabled(true)
		time_forward_button.set_disabled(true)
	if not investing:
		return
	investmentMinutes += 1
	if investmentMinutes < investmentMinutesPerToken:
		return
	@warning_ignore("integer_division")
	MinigameTracker.add_coins(int(investmentMinutes / investmentMinutesPerToken))
	investmentMinutes %= investmentMinutesPerToken

func _on_time_forward_button_on_interact() -> void:
	timeForwardThisNight += 1
	if timeForwardThisNight >= timeForwardMaxPerNight:
		time_forward_button.set_disabled(true)
	Night.skip_time(timeForwardDuration)

func _on_time_backward_button_on_interact() -> void:
	timeBackwardThisNight += 1
	if timeBackwardThisNight >= timeBackwardMaxPerNight:
		time_backward_button.set_disabled(true)
	Night.reverse_time(timeBackwardDuration)
	EventBus.force_reset_enemies.emit()

func _on_printer_errored(_error: Printer.PrinterError) -> void:
	time_forward_button.set_disabled(true)

func _on_printer_error_resolved() -> void:
	var disabled := false
	if timeForwardThisNight >= timeForwardMaxPerNight:
		disabled = true
	elif MinigameTracker.coinsBalance < time_forward_button.cost:
		disabled = true
	elif Night.is_in_overtime():
		disabled = true
	time_forward_button.set_disabled(disabled)
