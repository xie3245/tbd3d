extends Node

@export var cost_per_unit_food: int = 10

func factored_price(units: float) -> int:
	return int(round(float(cost_per_unit_food) * units))
