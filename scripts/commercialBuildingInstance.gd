@tool
extends BuildingInstance
class_name commercialBuildingInstance

var def : CommercialBuilding
@export var commerces: Array[Commerce] # tenants of this building

func _ready() -> void:
	super._ready()
	def = get_def()
	add_to_group("commercialBuildings")

func get_def() -> CommercialBuilding:
	# Cast the inherited building_def to your apartment resource type at runtime.
	# If you have class_name ApartmentBuildingDef, replace Resource with that type and cast to it.
	return building_def as CommercialBuilding

func on_clicked() -> void:
	if Engine.is_editor_hint():
		return
	SignalBus.commercial_clicked.emit(name, self)

func get_commerces() -> Array[Commerce]:
	return commerces
