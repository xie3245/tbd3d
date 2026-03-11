extends Node
class_name Player

var _has_sleep_place: bool = false

const max_energy = 480
const max_hunger = 720
var _hunger: int = max_hunger
var _energy: int = max_energy
var _cash: int = 0
var _is_sleeping = false

func get_energy() -> int:
	return _energy
	
func _ready() -> void:
	SignalBus.minute_advanced.connect(_on_minute)
	SignalBus.hour_advanced.connect(_on_hour)
	SignalBus.change_cash.connect(_on_change_cash)
	SignalBus.cash_changed.emit(0)
	SignalBus.change_energy.connect(_on_change_energy)
	SignalBus.energy_changed.emit(max_energy, max_energy)
	SignalBus.hunger_changed.emit(_hunger, max_hunger)
	SignalBus.change_need.connect(_on_change_need)
	SignalBus.change_sleep_state.connect(_on_sleep_state)
	SignalBus.sleep_state_changed.emit(false)

func _on_sleep_state(sleeping: bool) -> void:
	if sleeping:
		if _has_sleep_place and _energy < max_energy:
			_is_sleeping = true
			_has_sleep_place = false
			SignalBus.sleep_state_changed.emit(true)
		else:
			_is_sleeping = false
			SignalBus.sleep_state_changed.emit(false)
		return

	_is_sleeping = false
	SignalBus.sleep_state_changed.emit(false)
		
	
func _on_change_cash(delta: int) -> void:
	_cash += delta
	SignalBus.cash_changed.emit(_cash)
	
func _on_hour(hour: int) -> void:
	if hour == 16 and !_has_sleep_place:
		SignalBus.set_warning.emit(NotificationIDs.NOWHERE_TO_SLEEP)
	
	if hour == 4:
		SignalBus.clear_warning.emit(NotificationIDs.NOWHERE_TO_SLEEP)

func _on_minute(_minutes: int) -> void:
	if _is_sleeping:
		_energy = min(_energy + 1, max_energy)
		SignalBus.energy_changed.emit(_energy, max_energy)
		_hunger = max(_hunger-1, 0)
		SignalBus.hunger_changed.emit(_hunger, max_hunger)
		
		if _energy == max_energy:
			_is_sleeping = false
			SignalBus.residence_changed.emit(false)
			SignalBus.sleep_state_changed.emit(false)
		return
	
	if _hunger > 0:
		_hunger = max(_hunger - 2, 0)
		SignalBus.hunger_changed.emit(_hunger, max_hunger)
	
	
		
func _on_change_energy(delta: int) -> void:
	print(_energy, delta)
	_energy = max(_energy + delta, 0)
	print(_energy)
	SignalBus.energy_changed.emit(_energy, max_energy)

func _on_change_need(type: ItemDef.NeedType, amount: int) -> void:
	if type == ItemDef.NeedType.SHELTER:
		_has_sleep_place = true
		SignalBus.clear_warning.emit(NotificationIDs.NOWHERE_TO_SLEEP)
		SignalBus.residence_changed.emit(true)
	
	if type == ItemDef.NeedType.HUNGER:
		_hunger = max(_hunger + amount, 0)
		SignalBus.hunger_changed.emit(_hunger, max_hunger)
