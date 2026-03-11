extends ProgressBar

@onready var label: Label = $"../Label"

func _ready() -> void:
	var player: Player= get_tree().current_scene.get_node("Player")
	max_value = player.max_hunger
	SignalBus.hunger_changed.connect(_on_hunger_changed)

func _on_hunger_changed(new_value: int, _max: int) -> void:
	value = new_value
