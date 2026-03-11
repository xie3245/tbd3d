@tool
extends Node3D
class_name BuildingInstance

signal clicked(instance: BuildingInstance)

@export var building_def: Resource:
	set(v):
		building_def = v
		_rebuild()

@export var highlight_on_click: bool = true
@export var selection_group: StringName = &"selectable_buildings"

const MODEL_CHILD_NAME := "Model"
const CLICK_AREA_NAME := "ClickArea"
const HIGHLIGHT_NAME := "Highlight"

# Metadata keys on the imported model
const META_BOUNDS_AABB: StringName = &"Bounds AABB"     # xyzwhd
const META_BOUNDS_SIZE: StringName = &"Bounds Size"     # xyz
const META_BOUNDS_CENTER: StringName = &"Bounds Center" # xyz

var _last_bounds_self: AABB = AABB()

func _ready() -> void:
	add_to_group(String(selection_group))
	_rebuild()

func _rebuild() -> void:
	if not is_inside_tree():
		return

	_clear_child(MODEL_CHILD_NAME)
	_clear_child(CLICK_AREA_NAME)
	_clear_child(HIGHLIGHT_NAME)

	var model_scene := _get_model_scene()
	if model_scene == null:
		return

	var model_inst := model_scene.instantiate()
	model_inst.name = MODEL_CHILD_NAME
	add_child(model_inst)

	if Engine.is_editor_hint():
		var scene_root := get_tree().edited_scene_root
		_set_owner_recursive(model_inst, scene_root)

	var aabb_model: AABB = _get_bounds_from_model_meta(model_inst)
	if aabb_model.size.length() <= 0.001:
		aabb_model = _scan_mesh_bounds_in_model_space(model_inst)

	var aabb_self: AABB = _aabb_to_parent_space(aabb_model, model_inst)
	_last_bounds_self = aabb_self

	_build_click_area(aabb_self)

func _get_model_scene() -> PackedScene:
	if building_def == null:
		return null
	if building_def is PackedScene:
		return building_def as PackedScene

	var ps: Variant = building_def.get(&"Model")
	if ps == null:
		ps = building_def.get(&"model")
	return ps as PackedScene

func _build_click_area(bounds: AABB) -> void:
	var size: Vector3 = bounds.size
	if size.length() < 0.001:
		size = Vector3.ONE

	var area := Area3D.new()
	area.name = CLICK_AREA_NAME
	area.input_ray_pickable = true
	add_child(area)

	var cs := CollisionShape3D.new()
	area.add_child(cs)

	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	cs.position = bounds.position + bounds.size * 0.5

	area.input_event.connect(_on_click_area_input_event)

	if Engine.is_editor_hint():
		var scene_root := get_tree().edited_scene_root
		_set_owner_recursive(area, scene_root)

func _on_click_area_input_event(_cam: Camera3D, event: InputEvent, _pos: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		clicked.emit(self)

		if highlight_on_click:
			_select_exclusive()

		on_clicked() # override hook

func _select_exclusive() -> void:
	# Unhighlight all others in the group
	for n in get_tree().get_nodes_in_group(String(selection_group)):
		if n is BuildingInstance and n != self:
			(n as BuildingInstance).set_highlight(false)
	set_highlight(true)

func set_highlight(on: bool) -> void:
	if on:
		if get_node_or_null(HIGHLIGHT_NAME) == null:
			_create_highlight_box(_last_bounds_self)
	else:
		_clear_child(HIGHLIGHT_NAME)

func _create_highlight_box(bounds: AABB) -> void:
	var mi := MeshInstance3D.new()
	mi.name = HIGHLIGHT_NAME

	var box_mesh := BoxMesh.new()
	box_mesh.size = bounds.size
	mi.mesh = box_mesh

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1, 1, 0, 0.18) # yellow, transparent
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = true
	mi.material_override = mat

	mi.position = bounds.position + bounds.size * 0.5
	add_child(mi)

func on_clicked() -> void:
	pass

# ---- Bounds from metadata ----

func _get_bounds_from_model_meta(model_root: Node) -> AABB:
	var src := _find_node_with_bounds_meta(model_root)
	if src == null:
		return AABB()

	if src.has_meta(META_BOUNDS_AABB):
		var aabb := _decode_xyzwhd(src.get_meta(META_BOUNDS_AABB))
		if aabb.size.length() > 0.0:
			return aabb

	if src.has_meta(META_BOUNDS_CENTER) and src.has_meta(META_BOUNDS_SIZE):
		var c: Vector3 = _decode_vec3(src.get_meta(META_BOUNDS_CENTER))
		var s: Vector3 = _decode_vec3(src.get_meta(META_BOUNDS_SIZE))
		if s.length() > 0.0:
			return AABB(c - s * 0.5, s)

	return AABB()

func _find_node_with_bounds_meta(root: Node) -> Node:
	var q: Array[Node] = [root]
	while not q.is_empty():
		var n: Node = q.pop_front()
		if n.has_meta(META_BOUNDS_AABB) or n.has_meta(META_BOUNDS_SIZE) or n.has_meta(META_BOUNDS_CENTER):
			return n
		for c: Node in n.get_children():
			q.append(c)
	return null

func _decode_xyzwhd(v: Variant) -> AABB:
	if typeof(v) == TYPE_AABB:
		return v as AABB
	if typeof(v) == TYPE_ARRAY:
		var a: Array = v
		if a.size() >= 6:
			return AABB(Vector3(float(a[0]), float(a[1]), float(a[2])),
				Vector3(float(a[3]), float(a[4]), float(a[5])))
	if typeof(v) == TYPE_PACKED_FLOAT32_ARRAY:
		var p: PackedFloat32Array = v
		if p.size() >= 6:
			return AABB(Vector3(p[0], p[1], p[2]), Vector3(p[3], p[4], p[5]))
	if typeof(v) == TYPE_DICTIONARY:
		var d: Dictionary = v
		if d.has("x") and d.has("y") and d.has("z") and d.has("w") and d.has("h") and d.has("d"):
			return AABB(Vector3(float(d["x"]), float(d["y"]), float(d["z"])),
				Vector3(float(d["w"]), float(d["h"]), float(d["d"])))
	return AABB()

func _decode_vec3(v: Variant) -> Vector3:
	if typeof(v) == TYPE_VECTOR3:
		return v as Vector3
	if typeof(v) == TYPE_ARRAY:
		var a: Array = v
		if a.size() >= 3:
			return Vector3(float(a[0]), float(a[1]), float(a[2]))
	if typeof(v) == TYPE_PACKED_FLOAT32_ARRAY:
		var p: PackedFloat32Array = v
		if p.size() >= 3:
			return Vector3(p[0], p[1], p[2])
	if typeof(v) == TYPE_DICTIONARY:
		var d: Dictionary = v
		if d.has("x") and d.has("y") and d.has("z"):
			return Vector3(float(d["x"]), float(d["y"]), float(d["z"]))
	return Vector3.ZERO

# ---- Fallback mesh scan (optional) ----

func _scan_mesh_bounds_in_model_space(model_root: Node) -> AABB:
	if not (model_root is Node3D):
		return AABB()

	var root3d := model_root as Node3D
	var inv_root_global: Transform3D = root3d.global_transform.affine_inverse()

	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(model_root, meshes)

	var have := false
	var merged := AABB()

	for mi: MeshInstance3D in meshes:
		var aabb_local: AABB = mi.get_aabb()
		var to_root: Transform3D = inv_root_global * mi.global_transform
		var aabb_in_root: AABB = to_root * aabb_local
		if not have:
			merged = aabb_in_root
			have = true
		else:
			merged = merged.merge(aabb_in_root)

	return merged if have else AABB()

func _collect_meshes(n: Node, out: Array[MeshInstance3D]) -> void:
	if n is MeshInstance3D:
		out.append(n as MeshInstance3D)
	for c: Node in n.get_children():
		_collect_meshes(c, out)

# ---- Space conversion ----

func _aabb_to_parent_space(aabb_in_child: AABB, child: Node) -> AABB:
	if not (child is Node3D):
		return aabb_in_child
	var t: Transform3D = (child as Node3D).transform
	return _aabb_xform(t, aabb_in_child)

func _aabb_xform(t: Transform3D, a: AABB) -> AABB:
	var p: Vector3 = a.position
	var s: Vector3 = a.size
	var corners: Array[Vector3] = [
		p,
		p + Vector3(s.x, 0, 0),
		p + Vector3(0, s.y, 0),
		p + Vector3(0, 0, s.z),
		p + Vector3(s.x, s.y, 0),
		p + Vector3(s.x, 0, s.z),
		p + Vector3(0, s.y, s.z),
		p + s
	]
	var min_v: Vector3 = t * corners[0]
	var max_v: Vector3 = min_v
	for i in range(1, corners.size()):
		var v: Vector3 = t * corners[i]
		min_v = min_v.min(v)
		max_v = max_v.max(v)
	return AABB(min_v, max_v - min_v)

# ---- Utilities ----

func _clear_child(child_name: String) -> void:
	var n := get_node_or_null(child_name)
	if n:
		if Engine.is_editor_hint():
			n.free()
		else:
			n.queue_free()

func _set_owner_recursive(n: Node, scene_root: Node) -> void:
	n.owner = scene_root
	for c: Node in n.get_children():
		_set_owner_recursive(c, scene_root)
