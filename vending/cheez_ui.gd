extends Control

signal cheese_selected
signal canceled
signal exited

@onready var cheese_radio: TextureButton = $PanelContainer/VBoxContainer/GridContainer/MarginContainer/PanelContainer/CheeseRadio
@onready var cheese_tv: TextureButton = $PanelContainer/VBoxContainer/GridContainer/MarginContainer2/PanelContainer/CheeseTV
@onready var cheese_internet: TextureButton = $PanelContainer/VBoxContainer/GridContainer/MarginContainer3/PanelContainer/CheeseInternet

func _ready() -> void:
	EventBus.on_radio_cheese_state_changed.connect(on_enemy_cheese_state_changed.bind("radio"))
	EventBus.on_tv_cheese_state_changed.connect(on_enemy_cheese_state_changed.bind("tv"))
	EventBus.on_internet_cheese_state_changed.connect(on_enemy_cheese_state_changed.bind("internet"))

func set_enable_for_shader(shaderMat: ShaderMaterial, enable: bool) -> void:
	shaderMat.set_shader_parameter("enable", enable)

func set_enable_radio(enable: bool) -> void:
	var shaderMat: ShaderMaterial = cheese_radio.material
	set_enable_for_shader(shaderMat, enable)
func set_enable_tv(enable: bool) -> void:
	var shaderMat: ShaderMaterial = cheese_tv.material
	set_enable_for_shader(shaderMat, enable)
func set_enable_internet(enable: bool) -> void:
	var shaderMat: ShaderMaterial = cheese_internet.material
	set_enable_for_shader(shaderMat, enable)

var _enableMap: Dictionary[String, Callable] = {
	"radio": set_enable_radio,
	"tv": set_enable_tv,
	"internet": set_enable_internet,
}
@onready var _buttonMap: Dictionary[String, TextureButton] = {
	"radio": $PanelContainer/VBoxContainer/GridContainer/MarginContainer/PanelContainer/CheeseRadio,
	"tv": $PanelContainer/VBoxContainer/GridContainer/MarginContainer2/PanelContainer/CheeseTV,
	"internet": $PanelContainer/VBoxContainer/GridContainer/MarginContainer3/PanelContainer/CheeseInternet,
}
func on_enemy_cheese_state_changed(cheesed: bool, enemyName: String) -> void:
	if enemyName not in _enableMap:
		return
	_enableMap[enemyName].call(cheesed)
	_buttonMap[enemyName].disabled = cheesed

func _close_ui():
	visible = false
	exited.emit()

@onready var radio_cheese_timer: Timer = $RadioCheeseTimer
@onready var tv_cheese_timer: Timer = $TVCheeseTimer
@onready var internet_cheese_timer: Timer = $InternetCheeseTimer

func _on_cheese_radio_pressed() -> void:
	cheese_selected.emit()
	radio_cheese_timer.start(Night.get_current_night().radioCheeseTime)
	EventBus.on_radio_cheese_state_changed.emit(true)
	_close_ui()

func _on_cheese_internet_pressed() -> void:
	cheese_selected.emit()
	internet_cheese_timer.start(Night.get_current_night().internetCheeseTime)
	EventBus.on_internet_cheese_state_changed.emit(true)
	_close_ui()

func _on_cheese_tv_pressed() -> void:
	cheese_selected.emit()
	tv_cheese_timer.start(Night.get_current_night().tvCheeseTime)
	EventBus.on_tv_cheese_state_changed.emit(true)
	_close_ui()

func _on_close_cheez_ui_button_pressed() -> void:
	canceled.emit()
	_close_ui()

func _on_radio_cheese_timer_timeout() -> void:
	EventBus.on_radio_cheese_state_changed.emit(false)

func _on_tv_cheese_timer_timeout() -> void:
	EventBus.on_tv_cheese_state_changed.emit(false)

func _on_internet_cheese_timer_timeout() -> void:
	EventBus.on_internet_cheese_state_changed.emit(false)
