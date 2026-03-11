extends PanelContainer

@onready var pause_button: Button = $MarginContainer/Buttons/Pause
@onready var speed_1_button: Button = $MarginContainer/Buttons/Normal
@onready var speed_10_button: Button = $MarginContainer/Buttons/Speed10Button
@onready var speed_60_button: Button = $MarginContainer/Buttons/Speed60Button
@onready var speed_600_button: Button = $MarginContainer/Buttons/Speed600Button

var _speed_buttons: Dictionary = {
	0: pause_button,
	TimeManager.SPEED_1X: speed_1_button,
	TimeManager.SPEED_10X: speed_10_button,
	TimeManager.SPEED_60X: speed_60_button,
	TimeManager.SPEED_600X: speed_600_button,
}


func _ready() -> void:
	_speed_buttons = {
		0: pause_button,
		TimeManager.SPEED_1X: speed_1_button,
		TimeManager.SPEED_10X: speed_10_button,
		TimeManager.SPEED_60X: speed_60_button,
		TimeManager.SPEED_600X: speed_600_button,
	}
	for speed in _speed_buttons.keys():
		var button: Button = _speed_buttons[speed]
		button.pressed.connect(func() -> void:
			_on_speed_button_pressed(speed)
		)

	SignalBus.speed_changed.connect(_on_speed_changed)
	_on_speed_changed(TimeManager.time_scale)

func _on_speed_button_pressed(value: int) -> void:
	TimeManager.set_time_scale(value)


func _on_speed_changed(value: int) -> void:
	for speed in _speed_buttons.keys():
		var button: Button = _speed_buttons[speed]
		button.set_pressed_no_signal(speed == value)
