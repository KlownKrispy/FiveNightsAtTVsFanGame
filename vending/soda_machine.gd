extends Node3D

func _ready() -> void:
	Night.minute_passed.connect(_on_minute_passed)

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

@onready var cheez_button: SodaButton = $CheezButton
@export var cheeseMaxPerNight: int = 1

var cheesesThisNight: int = 0

func _on_cheez_ui_canceled() -> void:
	MinigameTracker.add_coins(cheez_button.cost)

func _on_cheez_ui_cheese_selected() -> void:
	cheesesThisNight += 1
	if cheesesThisNight >= cheeseMaxPerNight:
		cheez_button.set_disabled(true)

@onready var investment_button: SodaButton = $InvestmentButton

var investing := false

func _on_investment_button_on_interact() -> void:
	investment_button.set_disabled(true)
	investing = true

var investmentMinutes: int = 0
@export var investmentMinutesPerToken: int = 120
func _on_minute_passed() -> void:
	if not investing:
		return
	investmentMinutes += 1
	if investmentMinutes < investmentMinutesPerToken:
		return
	@warning_ignore("integer_division")
	MinigameTracker.add_coins(int(investmentMinutes / investmentMinutesPerToken))
	investmentMinutes %= investmentMinutesPerToken
