# res://scripts/JobDef.gd
extends Resource
class_name JobDef

@export var id: StringName = &"job"

@export var titles: PackedStringArray = PackedStringArray()
@export var snippet_pool: PackedStringArray = PackedStringArray()

@export var pay_min: float = 1.0
@export var pay_max: float = 1.5

@export_range(0, 480, 1) var energy_cost: int = 10

# “Which skills improve” (no XP math yet)
@export var skills: PackedStringArray = PackedStringArray()  # e.g. ["customer_service","focus"]

func pick_title() -> String:
	if titles.is_empty():
		return String(id)
	return titles[randi() % titles.size()]

func pick_snippet() -> String:
	if snippet_pool.is_empty():
		return ""
	return snippet_pool[randi() % snippet_pool.size()]

func roll_pay() -> int:
	var min_pay := GameState.factored_price(pay_min)
	var max_pay := GameState.factored_price(pay_max)
	if max_pay < min_pay:
		var t := min_pay
		min_pay = max_pay
		max_pay = t
	return randi_range(min_pay, max_pay)
