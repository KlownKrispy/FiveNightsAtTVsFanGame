extends Panel

func _ready() -> void:
	MinigameTracker.coins_changed.connect(_coins_changed)
	_coins_changed(0, MinigameTracker.coinsBalance)

@onready var label: Label = $Label

func _coins_changed(_amount: int, total: int):
	label.text = str(total)
