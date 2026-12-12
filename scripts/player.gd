extends Area2D

## Nave del giocatore: movimento WASD/frecce e sparo con la barra spaziatrice.

signal damaged

const PLAY_BOUNDS := Rect2(26.0, 22.0, 524.0, 280.0)

@export var speed := 185.0
@export var shot_cooldown := 0.16
@export var bullet_speed := 520.0
@export var bullet_scene: PackedScene = preload("res://scenes/bullet.tscn")

var bullet_parent: Node2D
var _cooldown := 0.0
var _invulnerable := 0.0
var _alive := true
var _flash_tween: Tween

@onready var sprite: Sprite2D = $Sprite
@onready var muzzle: Marker2D = $Muzzle
@onready var shot_sound: AudioStreamPlayer = $ShotSound

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	if not _alive:
		return

	_cooldown = maxf(0.0, _cooldown - delta)

	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	position += direction * speed * delta
	position.x = clampf(position.x, PLAY_BOUNDS.position.x, PLAY_BOUNDS.end.x)
	position.y = clampf(position.y, PLAY_BOUNDS.position.y, PLAY_BOUNDS.end.y)

	if Input.is_action_pressed("shoot") and _cooldown <= 0.0:
		_shoot()

	if _invulnerable > 0.0:
		_invulnerable = maxf(0.0, _invulnerable - delta)
		sprite.modulate.a = 0.35 if int(_invulnerable * 12.0) % 2 == 0 else 1.0
		if _invulnerable == 0.0:
			sprite.modulate.a = 1.0

func _shoot() -> void:
	if bullet_scene == null:
		return
	_cooldown = shot_cooldown
	var bullet := bullet_scene.instantiate()
	bullet.position = muzzle.global_position
	(bullet_parent if bullet_parent != null else get_parent()).add_child(bullet)
	shot_sound.play()

func _on_area_entered(area: Area2D) -> void:
	if not _alive or _invulnerable > 0.0:
		return
	if area.has_method("consume"):
		area.consume()
	_invulnerable = 1.5
	_flash_red()
	damaged.emit()

## Lampeggio rosso della nave quando viene colpita (indipendente dal blink di invulnerabilità).
func _flash_red() -> void:
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	sprite.self_modulate = Color(1.0, 0.45, 0.45)
	_flash_tween = create_tween()
	_flash_tween.tween_property(sprite, "self_modulate", Color.WHITE, 0.3)

## Nasconde e disattiva la nave quando non restano più vite.
func die() -> void:
	_alive = false
	sprite.visible = false
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)

## Rimette la nave in gioco dopo una morte parziale.
func revive(at: Vector2) -> void:
	_alive = true
	position = at
	sprite.visible = true
	sprite.modulate.a = 1.0
	set_deferred("monitoring", true)
	set_deferred("monitorable", true)
	_invulnerable = 2.0

func is_alive() -> bool:
	return _alive
