extends CanvasLayer

## HUD di gioco: punti, vite, suggerimenti comandi e lampeggi di feedback.

@onready var score_label: Label = $Root/Score
@onready var record_label: Label = $Root/Record
@onready var lives_label: Label = $Root/Lives
@onready var version_label: Label = $Root/Version
@onready var damage_flash: ColorRect = $Root/DamageFlash

var _lives_tween: Tween
var _flash_tween: Tween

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
