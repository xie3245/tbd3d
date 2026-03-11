# res://tools/import_glbs_into_project_and_run_import_script.gd
@tool
extends EditorScript

@export var source_os_folder: String = "C:/temp/glbs" # or "/home/you/glbs"
@export var target_res_folder: String = "res://assets/buildings/residential"
@export var import_script_path: String = "res://scripts/compute_bounds_post_import.gd"

@export var recursive: bool = true
@export var preserve_subfolders: bool = true
@export var overwrite_existing: bool = true

func _run() -> void:
	var src_dir := DirAccess.open(source_os_folder)
	if src_dir == null:
		push_error("Cannot open source_os_folder: %s" % source_os_folder)
		return

	# Ensure target folder exists (create recursively).
	var target_abs_root := ProjectSettings.globalize_path(target_res_folder)
	var mk_err := DirAccess.make_dir_recursive_absolute(target_abs_root)
	if mk_err != OK:
		push_error("Failed to create target_res_folder: %s (err=%d)" % [target_res_folder, mk_err])
		return

	# Collect .glb files as (abs_path, rel_path)
	var items: Array[Dictionary] = []
	_collect_glbs_abs(source_os_folder, "", recursive, items)

	if items.is_empty():
		push_warning("No .glb files found in: %s" % source_os_folder)
		return

	# Copy into project (res://...)
	var imported_res_paths: Array[String] = []
	for it in items:
		var src_abs: String = it["abs"]
		var rel: String = it["rel"] # like "house/a.glb" or "a.glb"

		var rel_target := rel if preserve_subfolders else rel.get_file()
		var dst_res: String = target_res_folder.path_join(rel_target)
		var dst_abs: String = ProjectSettings.globalize_path(dst_res)

		# Ensure destination subfolder exists
		var dst_abs_dir := dst_abs.get_base_dir()
		DirAccess.make_dir_recursive_absolute(dst_abs_dir)

		if (not overwrite_existing) and FileAccess.file_exists(dst_abs):
			push_warning("Skip (exists): %s" % dst_res)
			continue

		var cp_err := DirAccess.copy_absolute(src_abs, dst_abs)
		if cp_err != OK:
			push_warning("Copy failed: %s -> %s (err=%d)" % [src_abs, dst_abs, cp_err])
			continue

		imported_res_paths.append(dst_res)

	if imported_res_paths.is_empty():
		push_warning("Nothing copied.")
		return

	# Tell the editor to detect new files, then import them.
	var fs: EditorFileSystem = EditorInterface.get_resource_filesystem()
	fs.scan()
	await _wait_fs_scan(fs)

	# First import pass (creates/updates .import sidecars)
	fs.reimport_files(PackedStringArray(imported_res_paths))
	await _yield_frames(5)

	# Write import_script/path into each .import sidecar
	var edited := 0
	for res_path in imported_res_paths:
		var sidecar := res_path + ".import"
		if not FileAccess.file_exists(sidecar):
			# If scan/reimport hasn’t generated it yet, try next pass anyway.
			push_warning("Sidecar not found yet: %s" % sidecar)
			continue

		var cfg := ConfigFile.new()
		var err := cfg.load(sidecar)
		if err != OK:
			push_warning("Failed to load: %s (err=%d)" % [sidecar, err])
			continue

		cfg.set_value("params", "import_script/path", import_script_path)

		err = cfg.save(sidecar)
		if err != OK:
			push_warning("Failed to save: %s (err=%d)" % [sidecar, err])
			continue

		edited += 1

	# Second import pass (runs your EditorScenePostImport script)
	if edited > 0:
		fs.reimport_files(PackedStringArray(imported_res_paths))

	print("Copied %d .glb files into %s, updated %d .import files, and triggered reimport."
		% [imported_res_paths.size(), target_res_folder, edited])


func _collect_glbs_abs(abs_root: String, rel_root: String, do_recursive: bool, out: Array[Dictionary]) -> void:
	var dir := DirAccess.open(abs_root)
	if dir == null:
		return

	dir.list_dir_begin()
	while true:
		var name := dir.get_next()
		if name == "":
			break
		if name.begins_with("."):
			continue

		var child_abs := abs_root.path_join(name)
		var child_rel := (rel_root.path_join(name) if rel_root != "" else name)

		if dir.current_is_dir():
			if do_recursive:
				_collect_glbs_abs(child_abs, child_rel, do_recursive, out)
		else:
			if name.get_extension().to_lower() == "glb":
				out.append({"abs": child_abs, "rel": child_rel})
	dir.list_dir_end()


func _yield_frames(n: int) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	for i in range(n):
		await tree.process_frame


func _wait_fs_scan(fs: EditorFileSystem, max_frames: int = 600) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var i := 0
	while fs.is_scanning() and i < max_frames:
		await tree.process_frame
		i += 1
