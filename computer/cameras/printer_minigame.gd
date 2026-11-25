class_name PrinterMinigame
extends Control

func _ready() -> void:
	EventBus.printer_errored.connect(_printer_errored)

@onready var status_label: Label = $StatusLabel
@onready var ink_button: Button = $InkButton
@onready var paper_button: Button = $PaperButton
@onready var food_button: Button = $FoodButton

var printerVisited := false

var printerError: Printer.PrinterError = Printer.PrinterError.NONE
var _lastCamID := "BossCamera"
func handle_visibility(camID: String) -> void:
	_lastCamID = camID
	if camID == "PrinterCamera":
		printerVisited = true
	status_label.visible = (camID == "PrinterCamera") and not Night.is_daytime()
	ink_button.visible = (camID == "CubicleCamera") and printerError == Printer.PrinterError.LOW_INK and printerVisited and not Night.is_daytime()
	paper_button.visible = (camID == "StorageCamera") and printerError == Printer.PrinterError.LOW_PAPER and printerVisited and not Night.is_daytime()
	food_button.visible = (camID == "BreakRoomCamera") and printerError == Printer.PrinterError.LOW_HUNGER and printerVisited and not Night.is_daytime()

func _printer_errored(error: Printer.PrinterError) -> void:
	printerError = error
	match error:
		Printer.PrinterError.LOW_PAPER:
			status_label.text = "Low on paper!"
		Printer.PrinterError.LOW_INK:
			status_label.text = "Low on ink!"
		Printer.PrinterError.LOW_HUNGER:
			status_label.text = "Low on food!"
		Printer.PrinterError.NONE:
			status_label.text = "All is well!"
		_:
			status_label.text = "Unknown error!"
	handle_visibility(_lastCamID)

func _resolve_error() -> void:
	EventBus.printer_error_resolved.emit()
	printerError = Printer.PrinterError.NONE
	status_label.text = "All is well!"
	handle_visibility(_lastCamID)
	printerVisited = false

func _on_ink_button_pressed() -> void:
	_resolve_error()
func _on_paper_button_pressed() -> void:
	_resolve_error()
func _on_food_button_pressed() -> void:
	_resolve_error()
