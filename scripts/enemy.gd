extends Area2D

## Nemico base: entra da destra, ondeggia e ogni tanto spara verso sinistra.

signal killed(points: int, at: Vector2)

@export var speed := 70.0
@export var hp := 2
@export var points := 100
@export var bob_amplitude := 16.0
@export var bob_speed := 2.0
@export var fire_interval := 2.0
@export var sprite_texture: Texture2D
@export var bullet_scene: PackedScene = preload("res://scenes/enemy_bullet.tscn")

var bullet_parent: Node2D

var _time := 0.0
var _base_y := 0.0
var _fire_timer := 1.0
var _dead := false
var _flash_tween: Tween

@onready var sprite: Sprite2D = $Sprite
@onready var hit_sound: AudioStreamPlayer = $HitSound

func _ready() -> void:
	_base_y = position.y
	_time = randf() * TAU
	_fire_timer = randf_range(0.8, fire_interval)
	if sprite_texture != null:
		sprite.texture = sprite_texture
	sprite.flip_h = true
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	if _dead:
		return

	_time += delta
	position.x -= speed * delta
	position.y = _base_y + sin(_time * bob_speed) * bob_amplitude

	if position.x < -50.0:
		queue_free()
		return

	_fire_timer -= delta
	if _fire_timer <= 0.0:
		_fire_timer = fire_interval + randf_range(-0.4, 0.6)
		_fire()

func _fire() -> void:
	if position.x > 520.0 or bullet_parent == null:
		return
	var bullet := bullet_scene.instantiate()
	bullet.direction = Vector2.LEFT
	bullet.speed = 215.0
	bullet.position = global_position
	bullet_parent.add_child(bullet)

func _on_area_entered(area: Area2D) -> void:
	if _dead:
		return
	if area.has_method("consume"):
		area.consume()
	hp -= 1
	if hp <= 0:
		_dead = true
		killed.emit(points, global_position)
		queue_free()
	else:
		_flash()

## Lampeggio rosso quando il nemico incassa un colpo senza essere distrutto.
func _flash() -> void:
	hit_sound.play()
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	sprite.self_modulate = Color(1.0, 0.45, 0.45)
	_flash_tween = create_tween()
	_flash_tween.tween_property(sprite, "self_modulate", Color.WHITE, 0.15)
