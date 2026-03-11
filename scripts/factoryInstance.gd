@tool
extends BuildingInstance
class_name FactoryInstance

var def : Factory
func _ready() -> void:
	super._ready()
	def = get_def()
	add_to_group("Factories")

func get_def() -> Factory:
	# Cast the inherited building_def to your apartment resource type at runtime.
	# If you have class_name ApartmentBuildingDef, replace Resource with that type and cast to it.
	return building_def as Factory

func on_clicked() -> void:
	if Engine.is_editor_hint():
		return
	SignalBus.factory_clicked.emit(name, self)
