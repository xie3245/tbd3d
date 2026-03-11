@tool
extends EditorScript

# Add as many folders as you want here.
const SOURCE_DIRS: Array[String] = [
	"res://models/city_builder/road",
	"res://models/city_kit_roads",
]

const OUTPUT_MESHLIB: String = "res://resources/tiles.tres"
const EXTENSIONS: Array[String] = ["glb", "gltf", "tscn", "scn", "obj"]
const PREVIEW_SIZE: int = 96

func _run() -> void:
	# Recommended: unassign the MeshLibrary from any GridMap using it (or close that scene)
	# before regenerating, then reassign after saving.

	var lib := MeshLibrary.new()
	var total_files: int = 0
	var total_items: int = 0

	for dir_path: String in SOURCE_DIRS:
		var paths: Array[String] = []
		_collect_asset_paths(dir_path, paths)
		total_files += paths.size()

		var ids: Array[int] = []
		var meshes: Array[Mesh] = []
		var prefix: String = _folder_prefix(dir_path)

		for path: String in paths:
			var extracted: Array[Mesh] = _extract_all_meshes(path)
			if extracted.is_empty():
				continue

			var base: String = path.get_file().get_basename()

			for i: int in range(extracted.size()):
				var m: Mesh = extracted[i]
				if m == null:
					continue
				if m.get_surface_count() == 0:
					continue

				var id: int = lib.get_last_unused_item_id()
				lib.create_item(id)

				var name: String = "%s_%s" % [prefix, base]
				if extracted.size() > 1:
					name = "%s_%d" % [name, i]

				lib.set_item_name(id, name)
				lib.set_item_mesh(id, m)

				ids.append(id)
				meshes.append(m)
				total_items += 1

		# Generate previews so the GridMap palette shows thumbnails
		if not meshes.is_empty():
			var previews: Array[Texture2D] = EditorInterface.make_mesh_previews(meshes, PREVIEW_SIZE)
			for j: int in range(min(previews.size(), ids.size())):
				var t: Texture2D = previews[j]
				if t != null:
					lib.set_item_preview(ids[j], t)

	var err: int = ResourceSaver.save(lib, OUTPUT_MESHLIB)
	if err != OK:
		push_error("Failed saving: %s (err %d)" % [OUTPUT_MESHLIB, err])
	else:
		print("Found %d files across %d folders" % [total_files, SOURCE_DIRS.size()])
		print("Saved MeshLibrary with %d items: %s" % [total_items, OUTPUT_MESHLIB])

func _folder_prefix(dir_path: String) -> String:
	var p: String = dir_path.rstrip("/")
	var last: String = p.get_file()
	return last if last != "" else "tiles"

func _collect_asset_paths(dir_path: String, out_paths: Array[String]) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		push_warning("Can't open: %s" % dir_path)
		return

	dir.list_dir_begin()
	while true:
		var name: String = dir.get_next()
		if name == "":
			break
		if name.begins_with("."):
			continue

		var p: String = dir_path.path_join(name)
		if dir.current_is_dir():
			_collect_asset_paths(p, out_paths)
		else:
			var ext: String = name.get_extension().to_lower()
			if EXTENSIONS.has(ext):
				out_paths.append(p)
	dir.list_dir_end()

func _extract_all_meshes(path: String) -> Array[Mesh]:
	var res: Variant = load(path)
	if res == null:
		return []

	# OBJ can import as ImporterMesh
	if res is ImporterMesh:
		return [(res as ImporterMesh).get_mesh()]

	if res is Mesh:
		return [res as Mesh]

	# GLB/GLTF/TSXN commonly import as PackedScene
	if res is PackedScene:
		var inst: Node = (res as PackedScene).instantiate()
		var meshes: Array[Mesh] = _collect_meshes(inst)
		inst.free()
		return meshes

	return []

func _collect_meshes(n: Node) -> Array[Mesh]:
	var result: Array[Mesh] = []

	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var m: Variant = mi.mesh
		if m is ImporterMesh:
			m = (m as ImporterMesh).get_mesh()
		if m is Mesh:
			result.append(m as Mesh)

	for c in n.get_children():
		result.append_array(_collect_meshes(c))

	return result
