class_name HUD
extends CanvasLayer

@onready var p1_health: ProgressBar = $P1Health
@onready var p2_health: ProgressBar = $P2Health
@onready var timer_label: Label = $TimerLabel
@onready var p1_wins_label: Label = $P1Wins
@onready var p2_wins_label: Label = $P2Wins
@onready var banner: Control = $RoundBanner
@onready var banner_label: Label = $RoundBanner/BannerLabel

var _banner_tween: Tween

func _ready() -> void:
	banner.visible = false
	banner.modulate.a = 0.0

func set_p1_health(hp: int, max_hp: int) -> void:
	p1_health.value = float(hp) / max_hp * 100.0

func set_p2_health(hp: int, max_hp: int) -> void:
	p2_health.value = float(hp) / max_hp * 100.0

func set_time(t: float) -> void:
	timer_label.text = "%02d" % int(ceil(maxf(t, 0.0)))

func set_wins(p1: int, p2: int) -> void:
	p1_wins_label.text = "● ".repeat(p1) + "○ ".repeat(maxi(0, 2 - p1))
	p2_wins_label.text = "○ ".repeat(maxi(0, 2 - p2)) + "● ".repeat(p2)

func show_banner(text: String, duration: float = 1.2) -> void:
	banner_label.text = text
	banner.visible = true
	if _banner_tween and _banner_tween.is_valid():
		_banner_tween.kill()
	banner.modulate.a = 0.0
	_banner_tween = create_tween()
	_banner_tween.tween_property(banner, "modulate:a", 1.0, 0.15)
	_banner_tween.tween_interval(duration)
	_banner_tween.tween_property(banner, "modulate:a", 0.0, 0.2)
	_banner_tween.tween_callback(func(): banner.visible = false)
