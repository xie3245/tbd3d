# res://scripts/compute_bounds_post_import.gd
@tool
extends EditorScenePostImport

func _post_import(scene: Node) -> Object:
	var root := scene as Node3D
	if root == null:
		return scene

	var has_any: bool = false
	var total: AABB = AABB()

	var stack: Array[Node] = [root]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		for child in n.get_children():
			stack.append(child)

		if n is GeometryInstance3D:
			var gi := n as GeometryInstance3D
			var aabb: AABB = gi.get_aabb()
			if aabb.size == Vector3.ZERO:
				continue

			var gi3d := gi as Node3D
			if gi3d == null:
				continue

			var to_root: Transform3D = _transform_to_root(gi3d, root)

			var p: Vector3 = aabb.position
			var e: Vector3 = aabb.end
			var corners: Array[Vector3] = [
				Vector3(p.x, p.y, p.z),
				Vector3(e.x, p.y, p.z),
				Vector3(p.x, e.y, p.z),
				Vector3(p.x, p.y, e.z),
				Vector3(e.x, e.y, p.z),
				Vector3(e.x, p.y, e.z),
				Vector3(p.x, e.y, e.z),
				Vector3(e.x, e.y, e.z),
			]

			for corner: Vector3 in corners:
				var pt: Vector3 = to_root * corner
				if not has_any:
					total = AABB(pt, Vector3.ZERO)
					has_any = true
				else:
					total = total.expand(pt)

	if has_any:
		var size: Vector3 = total.size
		var volume: float = size.x * size.y * size.z

		root.set_meta("bounds_aabb", total)
		root.set_meta("bounds_size", size)
		root.set_meta("bounds_center", total.get_center())
		root.set_meta("footprint_xz", Vector2(size.x, size.z))
		root.set_meta("height_y", size.y)
		root.set_meta("volume", volume)
	else:
		root.set_meta("bounds_aabb", AABB())
		root.set_meta("bounds_size", Vector3.ZERO)
		root.set_meta("bounds_center", Vector3.ZERO)
		root.set_meta("footprint_xz", Vector2.ZERO)
		root.set_meta("height_y", 0.0)
		root.set_meta("volume", 0.0)

	return scene

func _transform_to_root(from: Node3D, root: Node3D) -> Transform3D:
	var xf: Transform3D = Transform3D.IDENTITY
	var cur: Node3D = from
	while cur != null and cur != root:
		xf = cur.transform * xf
		cur = cur.get_parent() as Node3D
	return xf
