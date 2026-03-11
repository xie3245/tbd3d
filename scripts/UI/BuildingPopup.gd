extends Control
class_name BuildingPopup

@onready var panel: PanelContainer = $Panel
@onready var commercialPanel: PanelContainer = $Panel/Margin/VBox/CommercialPanel
@onready var label: Label = $Panel/Margin/VBox/Label
@onready var closeBtn: Button = $Panel/Margin/VBox/CloseButton

func _ready() -> void:
	panel.visible = false
	# Make these match your SignalBus.gd signal names exactly
	SignalBus.apartment_clicked.connect(Callable(self, "_on_bus_text"))
	SignalBus.factory_clicked.connect(Callable(self, "_on_bus_text"))
	SignalBus.commercial_clicked.connect(Callable(self, "_on_bus_text"))
	SignalBus.house_clicked.connect(Callable(self, "_on_bus_text"))
	closeBtn.pressed.connect(Callable(self, "_close"))

func _on_bus_text(text: String, instance: Node) -> void:
	show_text(text)
	if not instance.is_in_group("commercialBuildings"):
		commercialPanel.visible = false

func _close() -> void:
	panel.visible = false
	commercialPanel.visible = false
	
func show_text(text: String) -> void:
	label.text = text
	panel.visible = true
		
