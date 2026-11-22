extends Node3D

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

func _on_cheez_ui_canceled() -> void:
	MinigameTracker.add_coins(cheez_button.cost)
