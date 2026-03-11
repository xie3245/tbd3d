extends VBoxContainer

class_name Notifications


var warnings := {}   # text -> node

func _ready() -> void:
	#visible = false
	SignalBus.set_warning.connect(_on_set_warning)
	SignalBus.clear_warning.connect(_remove_warning)

func _on_set_warning(id: String) -> void:
	if warnings.has(id):
		return
		
	SignalBus.notification_sound.emit()
	
	var label := Label.new()
	label.text = id
	label.add_theme_color_override("font_color", Color("#ffcc66"))
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.mouse_filter = Control.MOUSE_FILTER_STOP

	label.gui_input.connect(func(event): _on_warning_input(event, id))

	add_child(label)
	warnings[id] = label
	
	var final_pos := label.position
	label.position = final_pos + Vector2(30, 0)
	label.modulate.a = 0.0

	var tween := create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 0.08)
	tween.parallel().tween_property(label, "position", final_pos + Vector2(-8, 0), 0.12)
	tween.tween_property(label, "position", final_pos, 0.08)
	
func _on_warning_input(event: InputEvent, id: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		_remove_warning(id)
		
func _remove_warning(text: String) -> void:
	if !warnings.has(text):
		return
		
	SignalBus.notification_sound.emit()
	
	var label: Label = warnings[text]
	warnings.erase(text)
	
	var start_pos := label.position

	var tween := create_tween()
	tween.tween_property(label, "position", start_pos + Vector2(-10, 0), 0.06)
	tween.parallel().tween_property(label, "modulate:a", 0.85, 0.06)
	tween.tween_property(label, "position", start_pos + Vector2(40, 0), 0.12)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.12)
	tween.tween_callback(label.queue_free)
	
