extends Node

const MINUTES_PER_HOUR := 60
const HOURS_PER_DAY := 24
const DAYS_PER_MONTH := 30
const MONTHS_PER_YEAR := 12
const DAYS_PER_YEAR := DAYS_PER_MONTH * MONTHS_PER_YEAR

const MINUTES_PER_DAY := MINUTES_PER_HOUR * HOURS_PER_DAY
const MINUTES_PER_MONTH := MINUTES_PER_DAY * DAYS_PER_MONTH
const MINUTES_PER_YEAR := MINUTES_PER_DAY * DAYS_PER_YEAR

const WEEKDAY_NAMES := [
	"Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"
]

const MONTH_NAMES := [
	"Jan.", "Feb.", "Mar.", "Apr.", "May.", "Jun.", "Jul.", "Aug.", "Sep.", "Oct.", "Nov.", "Dec."
]

const SPEED_1X := 60
const SPEED_10X := 600
const SPEED_60X := 3600
const SPEED_600X := 36000

# Simulation time source of truth
var total_minutes: int = 0

# 1.0 = real-time
# 60.0 = 1 real second = 1 game minute
# 600.0 = 1 real second = 10 game minutes
var time_scale: int = SPEED_1X

# Accumulates simulated seconds until a full minute passes
var _accumulated_game_seconds: float = 0.0


func _process(deltaSec: float) -> void:
	if time_scale == 0:
		return

	_accumulated_game_seconds += deltaSec * time_scale

	while _accumulated_game_seconds >= 60.0:
		_accumulated_game_seconds -= 60.0
		_advance_one_minute()


func _advance_one_minute() -> void:
	total_minutes += 1
	SignalBus.minute_advanced.emit(total_minutes)

	if total_minutes % MINUTES_PER_HOUR == 0:
		SignalBus.hour_advanced.emit(get_hour())

	if total_minutes % MINUTES_PER_DAY == 0:
		SignalBus.day_advanced.emit(get_day())


func pause() -> void:
	set_time_scale(0)

func paused() -> bool:
	return time_scale == 0
		
func set_time_scale(value: int) -> void:
	time_scale = max(value, 0)
	SignalBus.speed_changed.emit(time_scale)

func advance_minutes(minutes: int) -> void:
	if minutes <= 0:
		return

	for i in minutes:
		_advance_one_minute()

func advance_hours(hours: int) -> void:
	for h in hours:
		advance_minutes(60)
		
func set_datetime(year: int, month: int, day: int, hour: int, minute: int) -> void:
	total_minutes = datetime_to_total_minutes(year, month, day, hour, minute)
	_accumulated_game_seconds = 0.0


func datetime_to_total_minutes(year: int, month: int, day: int, hour: int, minute: int) -> int:
	assert(year >= 1)
	assert(month >= 1 and month <= MONTHS_PER_YEAR)
	assert(day >= 1 and day <= DAYS_PER_MONTH)
	assert(hour >= 0 and hour < HOURS_PER_DAY)
	assert(minute >= 0 and minute < MINUTES_PER_HOUR)

	var year_index := year - 1
	var month_index := month - 1
	var day_index := day - 1

	return (
		year_index * MINUTES_PER_YEAR
		+ month_index * MINUTES_PER_MONTH
		+ day_index * MINUTES_PER_DAY
		+ hour * MINUTES_PER_HOUR
		+ minute
	)


func get_year() -> int:
	@warning_ignore("integer_division")
	return total_minutes / MINUTES_PER_YEAR + 1


func get_month() -> int:
	var minute_of_year := total_minutes % MINUTES_PER_YEAR
	@warning_ignore("integer_division")
	return minute_of_year / MINUTES_PER_MONTH + 1


func get_day() -> int:
	var minute_of_month := total_minutes % MINUTES_PER_MONTH
	@warning_ignore("integer_division")
	return minute_of_month / MINUTES_PER_DAY + 1

func get_hour() -> int:
	@warning_ignore("integer_division")
	return (total_minutes % MINUTES_PER_DAY) / MINUTES_PER_HOUR


func get_minute() -> int:
	return total_minutes % MINUTES_PER_HOUR


func get_total_days() -> int:
	@warning_ignore("integer_division")
	return total_minutes / MINUTES_PER_DAY


func get_weekday_index() -> int:
	return get_total_days() % 7


func get_weekday_name() -> String:
	return WEEKDAY_NAMES[get_weekday_index()]

func get_month_name() -> String:
	return MONTH_NAMES[get_month()]
	
func get_time_dict() -> Dictionary:
	return {
		"year": get_year(),
		"month": get_month_name(),
		"day": get_day(),
		"hour": get_hour(),
		"minute": get_minute(),
		"weekday_index": get_weekday_index(),
		"weekday_name": get_weekday_name(),
		"total_minutes": total_minutes
	}


func format_time() -> String:
	return "%02d:%02d" % [get_hour(), get_minute()]


func format_date() -> String:
	return "%02d %s Year %d" % [get_day(), get_month_name(), get_year()]


func format_datetime() -> String:
	return "%s, %s %s" % [format_time(), get_weekday_name(), format_date()]
