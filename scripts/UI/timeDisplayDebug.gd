extends Label

func _ready() -> void:
	visible = OS.is_debug_build()
	if not visible:
		return

	text = TimeManager.format_datetime()
	SignalBus.minute_advanced.connect(_on_minute_advanced)
	SignalBus.speed_changed.connect(_on_speed_changed)


func _on_minute_advanced(_total_minutes: int) -> void:
	_refresh()

func _on_speed_changed(_speed: float) -> void:
	_refresh()


func _refresh() -> void:
	text = "%s | x%.1f | %s" % [
		TimeManager.format_datetime(),
		TimeManager.time_scale,
		"PAUSED" if TimeManager.paused() else "RUNNING"
	]
