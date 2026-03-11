# res://tools/reimport_glbs_with_import_script.gd
@tool
extends EditorScript

@export var folder: String = "res://models/city_builder/road/"
@export var import_script_path: String = "res://scripts/compute_bounds_post_import.gd"
@export var recursive: bool = true

func _run() -> void:
	var glbs: Array[String] = []
	_collect_glbs(folder, recursive, glbs)

	if glbs.is_empty():
		push_warning("No .glb files found under: %s" % folder)
		return

	var edited := 0
	for glb_path in glbs:
		var sidecar := glb_path + ".import" # e.g. building.glb.import
		if not FileAccess.file_exists(sidecar):
			push_warning("Missing sidecar .import file (import it once first): %s" % sidecar)
			continue

		var cfg := ConfigFile.new()
		var err := cfg.load(sidecar)
		if err != OK:
			push_warning("Failed to load: %s (err=%d)" % [sidecar, err])
			continue

		# Scene importer option:
		cfg.set_value("params", "import_script/path", import_script_path)

		err = cfg.save(sidecar)
		if err != OK:
			push_warning("Failed to save: %s (err=%d)" % [sidecar, err])
			continue

		edited += 1

	if edited == 0:
		push_warning("No .import files edited; nothing to reimport.")
		return

	var fs: EditorFileSystem = EditorInterface.get_resource_filesystem()
	fs.reimport_files(PackedStringArray(glbs))

	print("Edited %d .import files and triggered reimport for %d .glb files." % [edited, glbs.size()])


func _collect_glbs(path: String, do_recursive: bool, out: Array[String]) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		push_error("Cannot open folder: %s" % path)
		return

	dir.list_dir_begin()
	while true:
		var name := dir.get_next()
		if name == "":
			break
		if name.begins_with("."):
			continue

		var full := path.path_join(name)
		if dir.current_is_dir():
			if do_recursive:
				_collect_glbs(full, do_recursive, out)
		else:
			if name.get_extension().to_lower() == "glb":
				out.append(full)
	dir.list_dir_end()
