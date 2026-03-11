@tool
extends BuildingInstance
class_name HouseInstance

var def : House
func _ready() -> void:
	super._ready()
	def = get_def()
	add_to_group("Houses")

func get_def() -> House:
	# Cast the inherited building_def to your apartment resource type at runtime.
	# If you have class_name ApartmentBuildingDef, replace Resource with that type and cast to it.
	return building_def as House

func on_clicked() -> void:
	if Engine.is_editor_hint():
		return
	SignalBus.house_clicked.emit(_inspect_text(), self)

func _inspect_text() -> String:
	if def == null:
		return "House"
	var a = def.get(&"Adults")
	if a == null: a = def.get(&"adults")
	var c = def.get(&"Children")
	if c == null: c = def.get(&"children")
	return "Adults: %d\nChildren: %d" % [int(a), int(c)]
