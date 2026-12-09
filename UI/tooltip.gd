extends PanelContainer

@export var positionOffset := Vector2(32,0)

func _process(_delta: float) -> void:
	global_position = get_global_mouse_position() + positionOffset
