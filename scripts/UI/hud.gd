extends Control

@onready var cash_label: Label = $Cash/Amount

func _ready() -> void:
	SignalBus.cash_changed.connect(_on_cash_changed)

func _on_cash_changed(new_cash: int) -> void:
	cash_label.text = "%d" % new_cash
