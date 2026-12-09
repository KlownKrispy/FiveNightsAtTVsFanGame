extends Node

enum CameraState {
	LEFT,
	RIGHT,
	FORWARD,
	CAMERAS,
	HIDE
}

@warning_ignore_start("unused_signal")
signal on_change_state(oldState: CameraState, newState: CameraState)

signal camera_finished_moving

signal flashlight_triggered

signal internet_low
signal internet_empty
signal internet_error_silence
signal begin_wind_up
signal end_wind_up
signal wind_attack

signal printer_errored(error: Printer.PrinterError)
signal printer_error_resolved

signal radio_moved(oldCamIDs: Array[String], newCamIDs: Array[String])
signal tv_moved(oldCamIDs: Array[String], newCamIDs: Array[String])

signal on_tv_cheese_state_changed(cheesed: bool)
signal on_radio_cheese_state_changed(cheesed: bool)
signal on_internet_cheese_state_changed(cheesed: bool)

signal on_add_mail(contents: EmailContents)

signal force_reset_enemies
@warning_ignore_restore("unused_signal")

var showUIButtons := true
var forceCameraForward := false
var currentCameraState: CameraState = CameraState.FORWARD

var IS_DEBUG_MODE := true

func _ready():
	on_change_state.connect(_on_change_state)

func _on_change_state(_oldState: CameraState, newState: CameraState):
	currentCameraState = newState
