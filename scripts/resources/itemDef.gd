extends Resource
class_name ItemDef

enum NeedType {
	ENERGY,
	SHELTER,
	HUNGER,
	HYGIENE,
	MOOD
}

@export var id: StringName = &"item"
@export var display_name: String = "Item"
@export_multiline var description: String = ""

@export var icon: Texture2D
@export var money_cost: int = 0

@export var need_type: NeedType = NeedType.ENERGY
@export var need_amount: int = 0
