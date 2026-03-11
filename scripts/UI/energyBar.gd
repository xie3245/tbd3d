extends ProgressBar

@onready var label: Label = $"../Label"
func _ready() -> void:
	var player: Player= get_tree().current_scene.get_node("Player")
	max_value = player.max_energy
	SignalBus.energy_changed.connect(_on_energy_changed)

func _on_energy_changed(new_value: int, _max: int) -> void:
	value = new_value
