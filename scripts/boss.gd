extends Area2D

## Boss del livello: entra da destra, oscilla verticalmente e spara raffiche triple.
## Non esce mai dallo scenario; muore solo quando finisce gli HP.

signal killed(points: int)

const ENTRY_X := 470.0
const ENTRY_SPEED := 120.0
const FIRE_INTERVAL := 1.2
const SHOT_SPEED := 205.0
const BOB_AMPLITUDE := 70.0
const BOB_SPEED := 0.9
const MIN_Y := 76.0
const MAX_Y := 248.0

@export var hp := 80
@export var bonus_points := 3000
@export var bullet_scene: PackedScene = preload("res://scenes/enemy_bullet.tscn")
@export var explosion_scene: PackedScene = preload("res://scenes/explosion.tscn")

var bullet_parent: Node2D
var effects_parent: Node2D

var _entering := true
var _time := 0.0
var _base_y := 162.0
var _fire_timer := 1.6
var _dead := false
var _flash_tween: Tween

@onready var sprite: Sprite2D = $Sprite
@onready var hit_sound: AudioStreamPlayer = $HitSound

func _ready() -> void:
	_base_y = position.y
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	if _dead:
		return

	if _entering:
		position.x = move_toward(position.x, ENTRY_X, ENTRY_SPEED * delta)
		if position.x <= ENTRY_X + 0.5:
			position.x = ENTRY_X
			_entering = false
		return

	_time += delta
	position.y = clampf(_base_y + sin(_time * BOB_SPEED) * BOB_AMPLITUDE, MIN_Y, MAX_Y)

	_fire_timer -= delta
	if _fire_timer <= 0.0:
		_fire_timer = FIRE_INTERVAL
		_fire()

func _fire() -> void:
	if bullet_parent == null:
		return
	for offset in [-18.0, 0.0, 18.0]:
		var bullet := bullet_scene.instantiate()
		bullet.direction = Vector2.LEFT
		bullet.speed = SHOT_SPEED
		bullet.position = position + Vector2(-62.0, offset)
		bullet_parent.add_child(bullet)

func _on_area_entered(area: Area2D) -> void:
	if _dead:
		return
	if area.has_method("consume"):
		area.consume()
	hp -= 1
	hit_sound.play()
	_flash()
	if hp <= 0:
		_die()

func _flash() -> void:
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	sprite.self_modulate = Color(1.0, 0.45, 0.45)
	_flash_tween = create_tween()
	_flash_tween.tween_property(sprite, "self_modulate", Color.WHITE, 0.2)

func _die() -> void:
	_dead = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	for i in 6:
		_spawn_explosion(i == 0)
		await get_tree().create_timer(0.16).timeout
	killed.emit(bonus_points)
	queue_free()

func _spawn_explosion(with_sound: bool) -> void:
	if explosion_scene == null or effects_parent == null:
		return
	var explosion := explosion_scene.instantiate()
	explosion.position = position + Vector2(randf_range(-55.0, 55.0), randf_range(-60.0, 60.0))
	explosion.play_sound = with_sound
	effects_parent.add_child(explosion)
