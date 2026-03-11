# res://scripts/apartmentInstance.gd
@tool
extends BuildingInstance
class_name ApartmentInstance

var def : Apartment

func _ready() -> void:
	super._ready()
	def = get_def()
	add_to_group("apartments")

func get_def() -> Apartment:
	# Cast the inherited building_def to your apartment resource type at runtime.
	# If you have class_name ApartmentBuildingDef, replace Resource with that type and cast to it.
	return building_def as Apartment

func on_clicked() -> void:
	if Engine.is_editor_hint():
		return
	SignalBus.apartment_clicked.emit(_inspect_text(), self)

func _inspect_text() -> String:
	if def == null:
		return "Apartment"
	var a = def.get(&"Adults")
	if a == null: a = def.get(&"adults")
	var c = def.get(&"Children")
	if c == null: c = def.get(&"children")
	return "Adults: %d\nChildren: %d" % [int(a), int(c)]
