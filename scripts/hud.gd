extends CanvasLayer

## HUD di gioco: punti, vite, suggerimenti comandi e lampeggi di feedback.

@onready var score_label: Label = $Root/Score
@onready var record_label: Label = $Root/Record
@onready var lives_label: Label = $Root/Lives
@onready var version_label: Label = $Root/Version
@onready var level_label: Label = $Root/Level
@onready var timer_label: Label = $Root/Timer
@onready var banner: Label = $Root/Banner
@onready var damage_flash: ColorRect = $Root/DamageFlash

var _lives_tween: Tween
var _flash_tween: Tween
var _banner_tween: Tween

func _ready() -> void:
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	version_label.text = "v" + version if version != "" else ""
	SaveData.scores_changed.connect(_refresh_record)
	_refresh_record()

func _refresh_record() -> void:
	record_label.text = "RECORD %d" % SaveData.best_score()

func set_score(value: int) -> void:
	score_label.text = "PUNTI %d" % value

func set_lives(value: int) -> void:
	lives_label.text = "VITE %d" % value

func set_level(number: int) -> void:
	level_label.text = "LIVELLO %d" % number

func set_time(seconds: float) -> void:
	var total := int(maxf(seconds, 0.0))
	timer_label.text = "TEMPO %d:%02d" % [total / 60, total % 60]

func set_timer_visible(value: bool) -> void:
	timer_label.visible = value

## Messaggio centrale temporaneo (LIVELLO, BOSS, LIVELLO COMPLETATO…).
func show_banner(text: String, seconds: float) -> void:
	banner.text = text
	banner.visible = true
	banner.modulate.a = 1.0
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(maxf(seconds * 0.7, 0.05))
	_banner_tween.tween_property(banner, "modulate:a", 0.0, maxf(seconds * 0.3, 0.05))
	_banner_tween.tween_callback(func() -> void: banner.visible = false)

func hide_banner() -> void:
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	banner.visible = false
	banner.modulate.a = 1.0

## Lampeggio rosso del contatore vite quando il giocatore viene colpito.
func flash_lives() -> void:
	if _lives_tween != null and _lives_tween.is_valid():
		_lives_tween.kill()
	lives_label.modulate = Color(1.0, 0.55, 0.55)
	_lives_tween = create_tween()
	_lives_tween.tween_property(lives_label, "modulate", Color.WHITE, 0.4)

## Velo rosso leggero a tutto schermo quando il giocatore viene colpito.
func flash_damage() -> void:
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	damage_flash.color.a = 0.16
	_flash_tween = create_tween()
	_flash_tween.tween_property(damage_flash, "color:a", 0.0, 0.35)
