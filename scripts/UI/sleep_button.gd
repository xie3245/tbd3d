extends CheckButton

func _ready() -> void:
	visible = false
	button_pressed = false

	toggled.connect(_on_toggled)
	SignalBus.residence_changed.connect(_on_residence_changed)
	SignalBus.sleep_state_changed.connect(_on_sleep_state_changed)
			
func _on_residence_changed(has_residence: bool) -> void:
	visible = has_residence
	
func _on_toggled(btn_pressed: bool) -> void:
	if btn_pressed:
		SignalBus.change_sleep_state.emit(true)
	else:
		SignalBus.change_sleep_state.emit(false)
		visible = false


func _on_sleep_state_changed(sleeping: bool) -> void:
	if sleeping:
		set_pressed_no_signal(true)
		text = "Sleeping..."
		TimeManager.set_time_scale(TimeManager.SPEED_60X)
		return

	text = "Go to sleep"
	set_pressed_no_signal(false)
	TimeManager.set_time_scale(TimeManager.SPEED_1X)	


	
	
