@tool
extends Node2D
class_name Zone2D

enum ZoneType { RESIDENTIAL, COMMERCIAL, INDUSTRIAL, PARK }

@export var zone_type: ZoneType = ZoneType.RESIDENTIAL
@export_range(0.0, 1.0, 0.05) var density := 0.6
@export_range(1, 8, 1) var lot_step_cells := 2   # bigger = fewer buildings
@export var seed_offset := 0

func get_global_polygon() -> PackedVector2Array:
	var p := ($Poly as Polygon2D).polygon
	var out := PackedVector2Array()
	out.resize(p.size())
	for i in p.size():
		out[i] = to_global(p[i])
	return out
