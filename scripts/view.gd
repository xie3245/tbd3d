extends Node3D

var camera_position: Vector3
var zoom: float = 30.0 # orthogonal size (world units)

@onready var camera: Camera3D = $Camera

# Left-mouse drag pan state
var is_panning := false
var pan_anchor_world: Vector3
var pan_anchor_campos: Vector3
@export var pan_plane_y: float = 0.0 # ground plane height (y)

func _ready() -> void:
	camera_position = position
	camera.position = Vector3(0, 0, 30.0)

func _process(delta: float) -> void:
	# Smooth pan
	position = position.lerp(camera_position, delta * 8.0)

	# Smooth zoom (orthographic)
	camera.size = lerp(camera.size, zoom, delta * 8.0)

	handle_input(delta)

func handle_input(_delta: float) -> void:
	# Keyboard pan (keep existing)
	var input := Vector3.ZERO
	input.x = Input.get_axis("camera_left", "camera_right")
	input.z = Input.get_axis("camera_forward", "camera_back")
	input = input.rotated(Vector3.UP, rotation.y).normalized()
	camera_position += input / 4.0

	# Zoom in/out (wheel actions are "pressed")
	if Input.is_action_just_pressed("zoom_in"):
		zoom = max(15.0, zoom - 5.0)
	if Input.is_action_just_pressed("zoom_out"):
		zoom = min(80.0, zoom + 5.0)

	# Back to center
	if Input.is_action_pressed("camera_center"):
		camera_position = Vector3.ZERO

func _input(event: InputEvent) -> void:
	# Left mouse drag = pan
	if event is InputEventMouseButton and event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
		if event.pressed:
			is_panning = true
			pan_anchor_campos = camera_position
			pan_anchor_world = _mouse_to_plane(event.position, pan_plane_y)
		else:
			is_panning = false

	if event is InputEventMouseMotion and is_panning:
		var now_world := _mouse_to_plane(event.position, pan_plane_y)
		var delta_world := pan_anchor_world - now_world
		camera_position = pan_anchor_campos + Vector3(delta_world.x, 0.0, delta_world.z)

func _mouse_to_plane(screen_pos: Vector2, y: float) -> Vector3:
	var origin := camera.project_ray_origin(screen_pos)
	var dir := camera.project_ray_normal(screen_pos)
	if abs(dir.y) < 0.00001:
		return origin
	var t := (y - origin.y) / dir.y
	return origin + dir * t
