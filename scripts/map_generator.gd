# res://scripts/map_generator.gd
@tool
extends Node3D

# -----------------------------
# Scene references (can be left empty; script will auto-find by name)
# -----------------------------
@export_node_path("GridMap") var manual_gridmap_path: NodePath
@export_node_path("GridMap") var auto_gridmap_path: NodePath
@export_node_path("GridMap") var zones_gridmap_path: NodePath
@export_node_path("Node3D") var buildings_parent_path: NodePath
@export var auto_find_nodes_if_paths_missing: bool = true

# -----------------------------
# Wrapper scenes (place THESE)
# Each wrapper scene must be a Node3D with an exported Resource variable.
# -----------------------------
@export var residential_wrapper_scene: PackedScene
@export var suburban_wrapper_scene: PackedScene
@export var commercial_wrapper_scene: PackedScene
@export var industrial_wrapper_scene: PackedScene

# Name of the exported variable on the wrapper scene that accepts the Resource
@export var wrapper_resource_property: StringName = &"building_def"

# -----------------------------
# Zone tile IDs (Zones MeshLibrary)
# -----------------------------
@export var ZONE_RES: int = 0
@export var ZONE_COM: int = 1
@export var ZONE_IND: int = 2
@export var ZONE_PARK: int = 3
@export var ZONE_SUB: int = 4

# -----------------------------
# Ground tile IDs (Auto ground MeshLibrary)
# -----------------------------
@export var ITEM_GRASS: int = 0
@export var ITEM_SIDEWALK: int = 1

# -----------------------------
# Per-zone densities
# -----------------------------
@export_range(0.0, 1.0, 0.01) var density_res: float = 0.60
@export_range(0.0, 1.0, 0.01) var density_sub: float = 0.35
@export_range(0.0, 1.0, 0.01) var density_com: float = 0.65
@export_range(0.0, 1.0, 0.01) var density_ind: float = 0.50
@export_range(0.0, 1.0, 0.01) var density_park: float = 0.00

# -----------------------------
# Generation controls
# -----------------------------
@export_range(1, 16, 1) var lot_step_cells: int = 2
@export_range(0, 8, 1) var border_margin_cells: int = 1

# Padding is SPACING ONLY (overlap buffer). It does NOT tighten zone bounds checks.
@export_range(0, 32, 1) var footprint_padding_cells: int = 0

@export_range(1, 64, 1) var max_scene_trials: int = 16
@export var seed_offset: int = 0

# Sidewalk painting (clipped to same zone id; never outside zones)
@export_range(0, 6, 1) var sidewalk_ring_radius: int = 1
@export_range(0, 12, 1) var sidewalk_lead_len: int = 2

# If false: buildings won't be placed where manual GridMap already has a tile
@export var allow_buildings_on_manual_tiles: bool = false

# -----------------------------
# Resources for each zone type
# Each Resource must expose:
# - model: PackedScene OR String path
# or
# - models/buildings: Array of PackedScene or String paths
# -----------------------------
@export var residential_resources: Array[Resource] = []
@export var suburban_resources: Array[Resource] = []
@export var commercial_resources: Array[Resource] = []
@export var industrial_resources: Array[Resource] = []

# Bake spawned nodes so they persist when you press Play (editor only)
@export var bake_spawned_nodes_into_scene: bool = true

# Inspector “buttons”
@export var generate_now: bool = false: set = _set_generate_now
@export var clear_now: bool = false: set = _set_clear_now
@export var debug_now: bool = false: set = _set_debug_now

# -----------------------------
# Internal state
# -----------------------------
var _occupied: Dictionary = {}                # String("x,z") -> bool
var _zone_parent_nodes: Dictionary = {}       # int(zone_id) -> Node3D

# Caches derived from Resources
var _res_fp_cache: Dictionary = {}            # String(resource_key) -> Vector2i
var _res_aabb_cache: Dictionary = {}          # String(resource_key) -> AABB

# Naming counters (for apartment+count, house+count, business+count, factory+count)
var _name_counters: Dictionary = {
	"apartment": 0,
	"house": 0,
	"business": 0,
	"factory": 0,
}

# AABB accumulation temp
var _bb_min: Vector3 = Vector3.ZERO
var _bb_max: Vector3 = Vector3.ZERO
var _bb_has: bool = false

# Debug stats
var _dbg_zone_counts: Dictionary = {}
var _dbg_safe_count: int = 0
var _dbg_placed: int = 0
var _dbg_last_error: String = ""

# -----------------------------
# Buttons
# -----------------------------
func _set_generate_now(v: bool) -> void:
	if not v:
		return
	generate_now = false
	_generate()

func _set_clear_now(v: bool) -> void:
	if not v:
		return
	clear_now = false
	_clear_generated()

func _set_debug_now(v: bool) -> void:
	if not v:
		return
	debug_now = false
	_print_debug()

# -----------------------------
# Scene root (editor/runtime)
# -----------------------------
func _scene_root() -> Node:
	if Engine.is_editor_hint():
		var r := get_tree().edited_scene_root
		if r != null:
			return r
	var cs := get_tree().current_scene
	if cs != null:
		return cs
	return self

# -----------------------------
# Auto-find nodes by name
# -----------------------------
func _find_first_gridmap_by_names(root: Node, names: PackedStringArray) -> GridMap:
	for nm in names:
		var direct := root.get_node_or_null(nm)
		var direct_gm := direct as GridMap
		if direct_gm != null:
			return direct_gm

	var stack: Array = [root]
	while not stack.is_empty():
		var n := stack.pop_back() as Node
		if n == null:
			continue
		var gm := n as GridMap
		if gm != null and names.has(gm.name):
			return gm
		for ch in n.get_children():
			var c := ch as Node
			if c != null:
				stack.append(c)

	return null

func _find_first_node3d_by_names(root: Node, names: PackedStringArray) -> Node3D:
	for nm in names:
		var direct := root.get_node_or_null(nm)
		var d3 := direct as Node3D
		if d3 != null:
			return d3

	var stack: Array = [root]
	while not stack.is_empty():
		var n := stack.pop_back() as Node
		if n == null:
			continue
		var d := n as Node3D
		if d != null and names.has(d.name):
			return d
		for ch in n.get_children():
			var c := ch as Node
			if c != null:
				stack.append(c)

	return null

func _resolve_manual_gridmap() -> GridMap:
	var gm: GridMap = get_node_or_null(manual_gridmap_path) as GridMap
	if gm != null:
		return gm
	if not auto_find_nodes_if_paths_missing:
		return null
	return _find_first_gridmap_by_names(_scene_root(), PackedStringArray(["Manual", "GroundManual", "ManualGridMap", "GridManual", "Ground"]))

func _resolve_auto_gridmap() -> GridMap:
	var gm: GridMap = get_node_or_null(auto_gridmap_path) as GridMap
	if gm != null:
		return gm
	if not auto_find_nodes_if_paths_missing:
		return null
	return _find_first_gridmap_by_names(_scene_root(), PackedStringArray(["Auto", "GroundAuto", "AutoGridMap", "GridAuto"]))

func _resolve_zones_gridmap() -> GridMap:
	var gm: GridMap = get_node_or_null(zones_gridmap_path) as GridMap
	if gm != null:
		return gm
	if not auto_find_nodes_if_paths_missing:
		return null
	return _find_first_gridmap_by_names(_scene_root(), PackedStringArray(["Zones", "Zone", "ZoneGridMap", "GridZones"]))

func _resolve_buildings_parent() -> Node3D:
	var p: Node3D = get_node_or_null(buildings_parent_path) as Node3D
	if p != null:
		return p
	if not auto_find_nodes_if_paths_missing:
		return null
	return _find_first_node3d_by_names(_scene_root(), PackedStringArray(["GeneratedBuildings", "Buildings", "Generated", "Spawns"]))

# -----------------------------
# Clear generated content
# -----------------------------
func _clear_generated() -> void:
	var auto_g: GridMap = _resolve_auto_gridmap()
	var parent: Node3D = _resolve_buildings_parent()

	if auto_g != null:
		auto_g.clear()

	if parent != null:
		for c in parent.get_children():
			if Engine.is_editor_hint():
				c.free()
			else:
				c.queue_free()

	_occupied.clear()
	_zone_parent_nodes.clear()
	_res_fp_cache.clear()
	_res_aabb_cache.clear()

	_name_counters["apartment"] = 0
	_name_counters["house"] = 0
	_name_counters["business"] = 0
	_name_counters["factory"] = 0

	_dbg_zone_counts.clear()
	_dbg_safe_count = 0
	_dbg_placed = 0
	_dbg_last_error = ""

# -----------------------------
# Main generate
# -----------------------------
func _generate() -> void:
	_clear_generated()

	var manual_g: GridMap = _resolve_manual_gridmap()
	var auto_g: GridMap = _resolve_auto_gridmap()
	var zones_g: GridMap = _resolve_zones_gridmap()
	var parent: Node3D = _resolve_buildings_parent()

	if manual_g == null:
		_dbg_last_error = "Manual GridMap not found."
		return
	if auto_g == null:
		_dbg_last_error = "Auto GridMap not found."
		return
	if zones_g == null:
		_dbg_last_error = "Zones GridMap not found."
		return
	if parent == null:
		_dbg_last_error = "GeneratedBuildings parent not found."
		return

	_prepare_zone_folders(parent)

	var used_zone_cells: Array[Vector3i] = zones_g.get_used_cells()
	if used_zone_cells.is_empty():
		_dbg_last_error = "Zones GridMap has 0 used cells."
		return

	var step: int = maxi(lot_step_cells, 1)
	var trials: int = maxi(max_scene_trials, 1)
	var pad: int = maxi(footprint_padding_cells, 0)
	var ring: int = maxi(sidewalk_ring_radius, 0)
	var lead: int = maxi(sidewalk_lead_len, 0)
	var margin: int = maxi(border_margin_cells, 0)

	var cell_x: float = manual_g.cell_size.x
	var cell_z: float = manual_g.cell_size.z
	if is_zero_approx(cell_x): cell_x = 1.0
	if is_zero_approx(cell_z): cell_z = 1.0

	# Build ground-plane zone map: "x,z" -> zone_id
	var zone_map: Dictionary = {}
	var zone_keys: Array[String] = []
	for zc: Vector3i in used_zone_cells:
		var zid: int = zones_g.get_cell_item(zc)
		if zid < 0:
			continue
		_dbg_zone_counts[zid] = int(_dbg_zone_counts.get(zid, 0)) + 1

		var k0: String = _k(zc.x, zc.z)
		if not zone_map.has(k0):
			zone_keys.append(k0)
		zone_map[k0] = zid

	# Safe interior (exclude border ring)
	var safe_map: Dictionary = _erode_zones(zone_map, margin)
	var safe_keys: Array[String] = []
	if margin == 0:
		safe_keys = zone_keys.duplicate()
	else:
		for kf: String in zone_keys:
			if safe_map.has(kf):
				safe_keys.append(kf)
	_dbg_safe_count = safe_keys.size()

	# Pass 1: paint grass on every zoned cell
	for k1: String in zone_keys:
		_set_auto_tile_inside_zone(manual_g, auto_g, zone_map, k1, ITEM_GRASS)

	# Pass 2: place wrappers
	var rng := RandomNumberGenerator.new()
	var candidate_mod: int = step * step

	for center_k: String in safe_keys:
		var zone_id: int = int(zone_map[center_k])

		if zone_id == ZONE_PARK:
			continue

		var den: float = _density_for_zone(zone_id)
		if den <= 0.0:
			continue

		var h: int = _hash_key(center_k, seed_offset) & 0x7fffffff
		if (h % candidate_mod) != 0:
			continue

		rng.seed = h ^ 0x9E3779B9
		if rng.randf() > den:
			continue

		var wrapper_scene: PackedScene = _wrapper_scene_for_zone(zone_id)
		if wrapper_scene == null:
			continue

		var res_list: Array[Resource] = _resources_for_zone(zone_id)
		if res_list.is_empty():
			continue

		var cx: int = _kx(center_k)
		var cz: int = _kz(center_k)

		var try_count: int = mini(trials, res_list.size())
		for _i in range(try_count):
			var res_def: Resource = _pick_resource(res_list, rng)
			if res_def == null:
				continue

			var fp_base: Vector2i = _get_resource_footprint_cells(res_def, cell_x, cell_z)
			if fp_base.x <= 0 or fp_base.y <= 0:
				continue

			var rot_q: int = rng.randi_range(0, 3)
			var fp_rot: Vector2i = fp_base
			if (rot_q % 2) == 1:
				fp_rot = Vector2i(fp_base.y, fp_base.x)

			var offsets_base: Array[Vector2i] = _footprint_offsets_2d(fp_rot)

			var offsets_pad: Array[Vector2i] = offsets_base
			if pad > 0:
				var fp_pad: Vector2i = Vector2i(fp_rot.x + pad * 2, fp_rot.y + pad * 2)
				offsets_pad = _footprint_offsets_2d(fp_pad)

			if not _footprint_fits(zone_map, safe_map, zone_id, manual_g, cx, cz, offsets_base, offsets_pad):
				continue

			# Instantiate wrapper (configure BEFORE add_child)
			var w_inst: Node = wrapper_scene.instantiate()
			var wrapper: Node3D = w_inst as Node3D
			if wrapper == null:
				if Engine.is_editor_hint(): w_inst.free()
				else: w_inst.queue_free()
				continue

			var zone_parent: Node3D = _zone_parent_for(zone_id, parent)

			# Name pattern: apartment+count, house+count, business+count, factory+count
			wrapper.name = _next_wrapper_name(zone_id, zone_parent)

			# Assign resource to wrapper
			if not _assign_resource_to_wrapper(wrapper, res_def):
				if Engine.is_editor_hint(): wrapper.free()
				else: wrapper.queue_free()
				continue

			wrapper.rotation = Vector3(0.0, deg_to_rad(90.0 * float(rot_q)), 0.0)

			# Use AABB derived from the resource models for placement (stable)
			var aabb_local: AABB = _get_resource_aabb_local(res_def)
			var center_local_xz: Vector3 = Vector3(
				aabb_local.position.x + aabb_local.size.x * 0.5,
				0.0,
				aabb_local.position.z + aabb_local.size.z * 0.5
			)

			# Target center of BASE footprint (world)
			var min_dx: int = 0
			var max_dx: int = 0
			var min_dz: int = 0
			var max_dz: int = 0
			var first := true
			for off: Vector2i in offsets_base:
				if first:
					min_dx = off.x; max_dx = off.x
					min_dz = off.y; max_dz = off.y
					first = false
				else:
					min_dx = mini(min_dx, off.x)
					max_dx = maxi(max_dx, off.x)
					min_dz = mini(min_dz, off.y)
					max_dz = maxi(max_dz, off.y)

			var center_grid_x: float = float(cx) + (float(min_dx) + float(max_dx)) * 0.5
			var center_grid_z: float = float(cz) + (float(min_dz) + float(max_dz)) * 0.5

			var target_local_center: Vector3 = Vector3(center_grid_x * cell_x, 0.0, center_grid_z * cell_z)
			var target_world_center: Vector3 = manual_g.to_global(target_local_center)

			var local_basis: Basis = wrapper.transform.basis
			var desired_world_pos: Vector3 = target_world_center - (local_basis * center_local_xz)

			wrapper.position = zone_parent.to_local(desired_world_pos)

			# Add to tree
			zone_parent.add_child(wrapper)
			if Engine.is_editor_hint() and bake_spawned_nodes_into_scene:
				wrapper.owner = get_tree().edited_scene_root

			# Mark occupied using PAD offsets (inside same zone only)
			for off2: Vector2i in offsets_pad:
				var ox: int = cx + off2.x
				var oz: int = cz + off2.y
				var kk: String = _k(ox, oz)
				if zone_map.has(kk) and int(zone_map[kk]) == zone_id:
					_occupied[kk] = true

			_paint_sidewalks(manual_g, auto_g, zone_map, zone_id, cx, cz, rot_q, ring, lead)

			_dbg_placed += 1
			break

# -----------------------------
# Naming pattern: apartment+count, house+count, business+count, factory+count
# -----------------------------
func _name_prefix_for_zone(zone_id: int) -> String:
	if zone_id == ZONE_RES: return "apartment"
	if zone_id == ZONE_SUB: return "house"
	if zone_id == ZONE_COM: return "business"
	if zone_id == ZONE_IND: return "factory"
	return "building"

func _next_wrapper_name(zone_id: int, parent: Node) -> String:
	var prefix: String = _name_prefix_for_zone(zone_id)
	if not _name_counters.has(prefix):
		_name_counters[prefix] = 0

	_name_counters[prefix] = int(_name_counters[prefix]) + 1
	var base: String = "%s%d" % [prefix, int(_name_counters[prefix])]

	# Safety: if something with that name already exists, suffix it
	if parent.get_node_or_null(base) == null:
		return base

	var i: int = 2
	while true:
		var cand: String = "%s_%d" % [base, i]
		if parent.get_node_or_null(cand) == null:
			return cand
		i += 1
	return base

# -----------------------------
# Wrapper assignment
# -----------------------------
func _assign_resource_to_wrapper(wrapper: Node3D, res_def: Resource) -> bool:
	if wrapper == null or res_def == null:
		return false

	var prop_names: PackedStringArray = PackedStringArray([
		String(wrapper_resource_property),
		"building_def",
		"def",
		"data",
		"resource",
		"config"
	])

	var plist: Array = wrapper.get_property_list()
	var chosen: String = ""
	for p in prop_names:
		for item in plist:
			if item is Dictionary and String(item.get("name", "")) == p:
				chosen = p
				break
		if chosen != "":
			break

	if chosen == "":
		return false

	wrapper.set(chosen, res_def)
	wrapper.set_meta("building_def", res_def)

	# Best-effort: call a rebuild/apply method if present
	var methods: PackedStringArray = PackedStringArray(["rebuild", "refresh", "apply", "setup", "build_now", "recreate"])
	for m in methods:
		if wrapper.has_method(m):
			wrapper.call(m)
			break

	return true

# -----------------------------
# Zone -> wrapper scene / resources / density
# -----------------------------
func _wrapper_scene_for_zone(zone_id: int) -> PackedScene:
	if zone_id == ZONE_RES: return residential_wrapper_scene
	if zone_id == ZONE_SUB: return suburban_wrapper_scene
	if zone_id == ZONE_COM: return commercial_wrapper_scene
	if zone_id == ZONE_IND: return industrial_wrapper_scene
	return null

func _resources_for_zone(zone_id: int) -> Array[Resource]:
	if zone_id == ZONE_RES: return residential_resources
	if zone_id == ZONE_SUB: return suburban_resources
	if zone_id == ZONE_COM: return commercial_resources
	if zone_id == ZONE_IND: return industrial_resources
	return []

func _density_for_zone(zone_id: int) -> float:
	if zone_id == ZONE_RES: return clampf(density_res, 0.0, 1.0)
	if zone_id == ZONE_SUB: return clampf(density_sub, 0.0, 1.0)
	if zone_id == ZONE_COM: return clampf(density_com, 0.0, 1.0)
	if zone_id == ZONE_IND: return clampf(density_ind, 0.0, 1.0)
	if zone_id == ZONE_PARK: return clampf(density_park, 0.0, 1.0)
	return 0.5

# -----------------------------
# Resources -> models -> footprint/AABB
# -----------------------------
func _resource_key(r: Resource) -> String:
	if r == null:
		return "null"
	if r.resource_path != "":
		return r.resource_path
	return str(r.get_instance_id())

func _pick_resource(list: Array[Resource], rng: RandomNumberGenerator) -> Resource:
	var n: int = list.size()
	if n <= 0:
		return null
	for _i in range(n):
		var r: Resource = list[rng.randi_range(0, n - 1)]
		if r == null:
			continue
		if not _get_resource_models(r).is_empty():
			return r
	return null

func _get_resource_models(r: Resource) -> Array[PackedScene]:
	var out: Array[PackedScene] = []
	if r == null:
		return out

	var mv: Variant = r.get("model")
	_append_models_from_variant(out, mv)

	var mv2: Variant = r.get("models")
	_append_models_from_variant(out, mv2)

	var mv3: Variant = r.get("buildings")
	_append_models_from_variant(out, mv3)

	return out

func _append_models_from_variant(out: Array[PackedScene], v: Variant) -> void:
	if v is PackedScene:
		out.append(v)
		return
	if v is String:
		var path: String = v
		if path != "":
			var loaded: Resource = load(path)
			var ps: PackedScene = loaded as PackedScene
			if ps != null:
				out.append(ps)
		return
	if v is Array:
		var a: Array = v
		for e in a:
			if e is PackedScene:
				out.append(e)
			elif e is String:
				var path2: String = e
				if path2 != "":
					var loaded2: Resource = load(path2)
					var ps2: PackedScene = loaded2 as PackedScene
					if ps2 != null:
						out.append(ps2)

func _get_resource_footprint_cells(r: Resource, cell_size_x: float, cell_size_z: float) -> Vector2i:
	var key: String = _resource_key(r)
	if _res_fp_cache.has(key):
		return _res_fp_cache[key] as Vector2i

	var aabb: AABB = _get_resource_aabb_local(r)
	var sx: float = maxf(aabb.size.x, 0.01)
	var sz: float = maxf(aabb.size.z, 0.01)
	var w: int = maxi(1, int(ceil(sx / cell_size_x)))
	var d: int = maxi(1, int(ceil(sz / cell_size_z)))

	var fp: Vector2i = Vector2i(w, d)
	_res_fp_cache[key] = fp
	return fp

func _get_resource_aabb_local(r: Resource) -> AABB:
	var key: String = _resource_key(r)
	if _res_aabb_cache.has(key):
		return _res_aabb_cache[key] as AABB

	var models: Array[PackedScene] = _get_resource_models(r)
	if models.is_empty():
		var fallback := AABB(Vector3.ZERO, Vector3.ONE)
		_res_aabb_cache[key] = fallback
		return fallback

	var union_min := Vector3(INF, INF, INF)
	var union_max := Vector3(-INF, -INF, -INF)
	var any := false

	for ps in models:
		if ps == null:
			continue

		var inst: Node = ps.instantiate()
		var root: Node3D = inst as Node3D
		if root == null:
			if Engine.is_editor_hint(): inst.free()
			else: inst.queue_free()
			continue

		var aabb: AABB = _combined_mesh_aabb_in_root_space(root)

		if Engine.is_editor_hint(): root.free()
		else: root.queue_free()

		if not _bb_has:
			continue

		any = true
		union_min = union_min.min(aabb.position)
		union_max = union_max.max(aabb.position + aabb.size)

	if not any:
		var fallback2 := AABB(Vector3.ZERO, Vector3.ONE)
		_res_aabb_cache[key] = fallback2
		return fallback2

	var out_aabb := AABB(union_min, union_max - union_min)
	_res_aabb_cache[key] = out_aabb
	return out_aabb

# -----------------------------
# Zone folders under GeneratedBuildings
# -----------------------------
func _prepare_zone_folders(parent: Node3D) -> void:
	_zone_parent_nodes.clear()
	_zone_parent_nodes[ZONE_RES] = _ensure_folder(parent, "residential")
	_zone_parent_nodes[ZONE_SUB] = _ensure_folder(parent, "suburban")
	_zone_parent_nodes[ZONE_COM] = _ensure_folder(parent, "commercial")
	_zone_parent_nodes[ZONE_IND] = _ensure_folder(parent, "industrial")
	_zone_parent_nodes[ZONE_PARK] = _ensure_folder(parent, "park")

func _zone_parent_for(zone_id: int, parent: Node3D) -> Node3D:
	if _zone_parent_nodes.has(zone_id):
		var n: Node3D = _zone_parent_nodes[zone_id] as Node3D
		if n != null:
			return n
	var fallback: Node3D = _ensure_folder(parent, "unknown")
	_zone_parent_nodes[zone_id] = fallback
	return fallback

func _ensure_folder(parent: Node3D, folder_name: String) -> Node3D:
	var safe: String = folder_name.strip_edges()
	if safe == "":
		safe = "unnamed"

	var existing_node: Node = parent.get_node_or_null(safe)
	var existing3d: Node3D = existing_node as Node3D
	if existing3d != null:
		if Engine.is_editor_hint() and bake_spawned_nodes_into_scene and existing3d.owner == null:
			existing3d.owner = get_tree().edited_scene_root
		return existing3d

	var n := Node3D.new()
	n.name = safe
	parent.add_child(n)
	if Engine.is_editor_hint() and bake_spawned_nodes_into_scene:
		n.owner = get_tree().edited_scene_root
	return n

# -----------------------------
# Border erode: remove N outer rings per zone id (safe interior)
# -----------------------------
func _erode_zones(zone_map: Dictionary, margin: int) -> Dictionary:
	if margin <= 0:
		return zone_map.duplicate()

	var current: Dictionary = zone_map.duplicate()
	for _it in range(margin):
		var next: Dictionary = {}
		for k: String in current.keys():
			var zid: int = int(current[k])

			var x: int = _kx(k)
			var z: int = _kz(k)

			var kL: String = _k(x - 1, z)
			var kR: String = _k(x + 1, z)
			var kU: String = _k(x, z - 1)
			var kD: String = _k(x, z + 1)

			if not current.has(kL): continue
			if not current.has(kR): continue
			if not current.has(kU): continue
			if not current.has(kD): continue

			if int(current[kL]) != zid: continue
			if int(current[kR]) != zid: continue
			if int(current[kU]) != zid: continue
			if int(current[kD]) != zid: continue

			next[k] = zid
		current = next
	return current

# -----------------------------
# Painting (only inside zones; never overwrite manual)
# -----------------------------
func _set_auto_tile_inside_zone(manual_g: GridMap, auto_g: GridMap, zone_map: Dictionary, k: String, item_id: int) -> void:
	if not zone_map.has(k):
		return

	var x: int = _kx(k)
	var z: int = _kz(k)
	var cell: Vector3i = Vector3i(x, 0, z)

	if manual_g.get_cell_item(cell) != -1:
		return

	var cur: int = auto_g.get_cell_item(cell)
	if item_id == ITEM_GRASS and cur == ITEM_SIDEWALK:
		return

	auto_g.set_cell_item(cell, item_id)

# -----------------------------
# Sidewalks (clipped to same zone id)
# -----------------------------
func _paint_sidewalks(
	manual_g: GridMap,
	auto_g: GridMap,
	zone_map: Dictionary,
	required_zone_id: int,
	cx: int,
	cz: int,
	rot_q: int,
	ring: int,
	lead: int
) -> void:
	for dx in range(-ring, ring + 1):
		for dz in range(-ring, ring + 1):
			if dx == 0 and dz == 0:
				continue
			var kk: String = _k(cx + dx, cz + dz)
			if not zone_map.has(kk):
				continue
			if int(zone_map[kk]) != required_zone_id:
				continue
			_set_auto_tile_inside_zone(manual_g, auto_g, zone_map, kk, ITEM_SIDEWALK)

	var dirx: int = 0
	var dirz: int = 1
	match rot_q:
		1: dirx = 1; dirz = 0
		2: dirx = 0; dirz = -1
		3: dirx = -1; dirz = 0

	for i in range(1, lead + 1):
		var kk2: String = _k(cx + dirx * i, cz + dirz * i)
		if not zone_map.has(kk2):
			continue
		if int(zone_map[kk2]) != required_zone_id:
			continue
		_set_auto_tile_inside_zone(manual_g, auto_g, zone_map, kk2, ITEM_SIDEWALK)

# -----------------------------
# Overlap + inside-zone + inside-safe checks
# -----------------------------
func _footprint_offsets_2d(size: Vector2i) -> Array[Vector2i]:
	var w: int = maxi(size.x, 1)
	var d: int = maxi(size.y, 1)

	var x0: int = -int(floor(float(w) / 2.0))
	var x1: int = x0 + w - 1
	var z0: int = -int(floor(float(d) / 2.0))
	var z1: int = z0 + d - 1

	var out: Array[Vector2i] = []
	for dx in range(x0, x1 + 1):
		for dz in range(z0, z1 + 1):
			out.append(Vector2i(dx, dz))
	return out

func _footprint_fits(
	zone_map: Dictionary,
	safe_map: Dictionary,
	required_zone_id: int,
	manual_g: GridMap,
	cx: int,
	cz: int,
	offsets_base: Array[Vector2i],
	offsets_pad: Array[Vector2i]
) -> bool:
	for off: Vector2i in offsets_base:
		var x: int = cx + off.x
		var z: int = cz + off.y
		var k: String = _k(x, z)

		if not zone_map.has(k): return false
		if int(zone_map[k]) != required_zone_id: return false
		if not safe_map.has(k): return false
		if int(safe_map[k]) != required_zone_id: return false

		if not allow_buildings_on_manual_tiles:
			var cell: Vector3i = Vector3i(x, 0, z)
			if manual_g.get_cell_item(cell) != -1:
				return false

	for offp: Vector2i in offsets_pad:
		var x2: int = cx + offp.x
		var z2: int = cz + offp.y
		var k2: String = _k(x2, z2)

		if zone_map.has(k2) and int(zone_map[k2]) == required_zone_id:
			if _occupied.has(k2):
				return false

	return true

# -----------------------------
# Candidate hashing (deterministic)
# -----------------------------
func _hash_key(k: String, seed_value: int) -> int:
	var x: int = _kx(k)
	var z: int = _kz(k)
	var h: int = (x * 73856093) ^ (z * 19349663) ^ seed_value
	h ^= (h >> 13)
	h = int(h * 1274126177)
	h ^= (h >> 16)
	return h

# -----------------------------
# AABB accumulation (combined meshes in root space)
# -----------------------------
func _combined_mesh_aabb_in_root_space(root: Node3D) -> AABB:
	_bb_min = Vector3(INF, INF, INF)
	_bb_max = Vector3(-INF, -INF, -INF)
	_bb_has = false

	_accum_bounds(root, Transform3D.IDENTITY)

	if not _bb_has:
		return AABB(Vector3.ZERO, Vector3.ONE)

	return AABB(_bb_min, _bb_max - _bb_min)

func _accum_bounds(n: Node3D, accum: Transform3D) -> void:
	var next: Transform3D = accum * n.transform

	if n is MeshInstance3D:
		var mi: MeshInstance3D = n as MeshInstance3D
		var local_aabb: AABB = mi.get_aabb()
		var world_aabb: AABB = _transform_aabb(local_aabb, next)
		_merge_aabb(world_aabb)

	for child in n.get_children():
		var c3: Node3D = child as Node3D
		if c3 != null:
			_accum_bounds(c3, next)

func _transform_aabb(aabb: AABB, xform: Transform3D) -> AABB:
	var p: Vector3 = aabb.position
	var s: Vector3 = aabb.size

	var corners: Array[Vector3] = [
		Vector3(p.x,     p.y,     p.z),
		Vector3(p.x+s.x, p.y,     p.z),
		Vector3(p.x,     p.y+s.y, p.z),
		Vector3(p.x,     p.y,     p.z+s.z),
		Vector3(p.x+s.x, p.y+s.y, p.z),
		Vector3(p.x+s.x, p.y,     p.z+s.z),
		Vector3(p.x,     p.y+s.y, p.z+s.z),
		Vector3(p.x+s.x, p.y+s.y, p.z+s.z),
	]

	var minv := Vector3(INF, INF, INF)
	var maxv := Vector3(-INF, -INF, -INF)

	for c in corners:
		var q: Vector3 = xform * c
		minv = minv.min(q)
		maxv = maxv.max(q)

	return AABB(minv, maxv - minv)

func _merge_aabb(aabb: AABB) -> void:
	if not _bb_has:
		_bb_min = aabb.position
		_bb_max = aabb.position + aabb.size
		_bb_has = true
		return

	_bb_min = _bb_min.min(aabb.position)
	_bb_max = _bb_max.max(aabb.position + aabb.size)

# -----------------------------
# Key helpers: "x,z"
# -----------------------------
func _k(x: int, z: int) -> String:
	return str(x) + "," + str(z)

func _kx(k: String) -> int:
	var comma: int = k.find(",")
	return int(k.substr(0, comma))

func _kz(k: String) -> int:
	var comma: int = k.find(",")
	return int(k.substr(comma + 1, k.length() - comma - 1))

# -----------------------------
# Debug
# -----------------------------
func _print_debug() -> void:
	push_warning("Zones by item id: " + str(_dbg_zone_counts))
	push_warning("Safe cells count: " + str(_dbg_safe_count))
	push_warning("Placed wrappers: " + str(_dbg_placed))
	if _dbg_last_error != "":
		push_warning("Last error: " + _dbg_last_error)
