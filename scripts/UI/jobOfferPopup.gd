extends PanelContainer

class_name jobOfferPopup

@onready var title: Label = $MarginContainer/VBoxContainer/Title
@onready var pay: Label = $MarginContainer/VBoxContainer/Pay
@onready var energy_cost: Label = $MarginContainer/VBoxContainer/EnergyCost
@onready var snippet: RichTextLabel = $MarginContainer/VBoxContainer/Snippet
@onready var take_btn: Button = $MarginContainer/VBoxContainer/TakeJobButton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false
	SignalBus.commercial_clicked.connect(Callable(self, "query_job"))
	SignalBus.energy_changed.connect(_on_energy_change)

func show_job(cm:Commerce) -> void:
	visible = false
	var dict = cm.roll_job_offer()
	if not dict.is_empty():
		visible = true;
		snippet.hide()
		pay.show()
		energy_cost.show()
		take_btn.show()
		title.text = dict.get("title")
		pay.text = "Pay: $%d" % dict.get("pay")
		energy_cost.text = "energy cost: %d" % dict.get("energy_cost")
		var player: Player= get_tree().current_scene.get_node("Player")
		take_btn.disabled = (player.get_energy() < dict.get("energy_cost")) 
		take_btn.pressed.connect(func():_job_taken(dict.get("pay"), dict.get("energy_cost"), dict.get("snippet")), CONNECT_ONE_SHOT)

func _job_taken(payment: int, energy_needed: int, snipp: String) -> void:
	print(energy_needed)
	SignalBus.change_cash.emit(payment)
	SignalBus.change_energy.emit(-energy_needed)
	pay.hide()
	energy_cost.hide()
	take_btn.hide()
	snippet.show()
	snippet.text = "[i]%s[/i]" % snipp

func _on_energy_change(energy_value: int, _max: int) -> void:
	if not take_btn.disabled and (energy_value < energy_cost.text.to_int()):
		take_btn.disabled = true
		return
	if take_btn.disabled and (energy_value >= energy_cost.text.to_int()):
		take_btn.disabled = false
