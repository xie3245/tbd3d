extends Node

#@onready var music_player: AudioStreamPlayer = $MusicPlayer
#@onready var ambience_player: AudioStreamPlayer = $AmbiencePlayer
@onready var money_gain_player: AudioStreamPlayer = $moneyGain
@onready var money_loss_player: AudioStreamPlayer = $moneyLoss
@onready var notification_player: AudioStreamPlayer = $notification

func _ready() -> void:
	SignalBus.change_cash.connect(_on_change_cash)
	SignalBus.notification_sound.connect(_on_notification)

func _on_change_cash(delta: int) -> void:
	if delta > 0:
		_play_money_gain(delta)
	elif delta < 0:
		_play_money_loss(-delta)

func _on_notification():
	notification_player.play()
	
func _play_money_gain(amount: int) -> void:
	money_gain_player.pitch_scale = _gain_pitch_for_amount(amount)

	if money_gain_player.playing:
		money_gain_player.stop()

	money_gain_player.play()

func _play_money_loss(amount: int) -> void:
	money_loss_player.pitch_scale = _loss_pitch_for_amount(amount)

	if money_loss_player.playing:
		money_loss_player.stop()

	money_loss_player.play()

func _gain_pitch_for_amount(amount: int) -> float:
	if amount < 100:
		return 1.00
	elif amount < 1_000:
		return 1.05
	elif amount < 10_000:
		return 1.10
	elif amount < 100_000:
		return 1.16
	elif amount < 1_000_000:
		return 1.22
	elif amount < 10_000_000:
		return 1.28
	elif amount < 100_000_000:
		return 1.34
	else:
		return 1.40

func _loss_pitch_for_amount(amount: int) -> float:
	if amount < 10:
		return 1.00
	elif amount < 100:
		return 0.95
	elif amount < 1_000:
		return 0.87
	elif amount < 10_000:
		return 0.83
	elif amount < 100_000:
		return 0.79
	elif amount < 1_000_000:
		return 0.75
	elif amount < 10_000_000:
		return 0.71
	elif amount < 100_000_000:
		return 0.67
	else:
		return 0.63
