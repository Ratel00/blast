extends Area2D

## Boss del livello 2: predatore organico.
## Entra da destra, insegue il giocatore, si ritrae aprendo la bocca e carica
## verso di lui sparando un ventaglio. Non esce mai dallo scenario.

signal killed(points: int)

const ENTRY_X := 500.0
const ENTRY_SPEED := 130.0
const WINDUP_X := ENTRY_X + 14.0
const LUNGE_X := 330.0
const MIN_Y := 62.0
const MAX_Y := 262.0
const SHOT_SPEED := 210.0
const FIRE_INTERVAL := 1.4
const FAN_ANGLES := [-20.0, 0.0, 20.0]

enum State { ENTER, PROWL, WINDUP, LUNGE, RECOVER }

@export var hp := 110
@export var bonus_points := 4000
@export var bullet_scene: PackedScene = preload("res://scenes/enemy_bullet.tscn")
@export var explosion_scene: PackedScene = preload("res://scenes/explosion.tscn")
@export var prowl_time := 2.6
@export var windup_time := 0.5
@export var lunge_time := 0.3
@export var recover_time := 0.7
@export var track_speed := 90.0

var bullet_parent: Node2D
var effects_parent: Node2D

var _state := State.ENTER
var _state_time := 0.0
var _time := 0.0
var _fire_timer := FIRE_INTERVAL
var _lunge_target_y := 162.0
var _player: Node2D
var _dead := false
var _flash_tween: Tween
var _scale_tween: Tween
var _base_scale := Vector2.ONE

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var hit_sound: AudioStreamPlayer = $HitSound

func _ready() -> void:
	_base_scale = sprite.scale
	_player = get_tree().get_first_node_in_group("player")
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	if _dead:
		return
	_time += delta
	_state_time -= delta

	match _state:
		State.ENTER:
			position.x = move_toward(position.x, ENTRY_X, ENTRY_SPEED * delta)
			if position.x <= ENTRY_X + 0.5:
				position.x = ENTRY_X
				_enter_state(State.PROWL)
		State.PROWL:
			_process_prowl(delta)
		State.WINDUP:
			position.x = move_toward(position.x, WINDUP_X, 90.0 * delta)
			position.y = move_toward(position.y, _lunge_target_y, 40.0 * delta)
			if _state_time <= 0.0:
				_fire_fan()
				_enter_state(State.LUNGE)
		State.LUNGE:
			position.x = move_toward(position.x, LUNGE_X, 620.0 * delta)
			position.y = move_toward(position.y, _lunge_target_y, 260.0 * delta)
			if _state_time <= 0.0:
				_enter_state(State.RECOVER)
		State.RECOVER:
			position.x = move_toward(position.x, ENTRY_X, 280.0 * delta)
			if _state_time <= 0.0:
				_enter_state(State.PROWL)

	position.y = clampf(position.y, MIN_Y, MAX_Y)

## Agguato: segue piano la y del giocatore e spara raffiche triple.
func _process_prowl(delta: float) -> void:
	position.x = ENTRY_X + sin(_time * 0.9) * 8.0
	var target_y := clampf(_player_y() + sin(_time * 1.7) * 18.0, MIN_Y, MAX_Y)
	position.y = move_toward(position.y, target_y, track_speed * delta)

	_fire_timer -= delta
	if _fire_timer <= 0.0:
		_fire_timer = FIRE_INTERVAL
		_fire_triple()

	if _state_time <= 0.0:
		_lunge_target_y = _player_y()
		_enter_state(State.WINDUP)

func _enter_state(state: State) -> void:
	_state = state
	match state:
		State.PROWL:
			_state_time = prowl_time
			_fire_timer = FIRE_INTERVAL * 0.5
			sprite.play("idle")
			_tween_scale(_base_scale, 0.3)
		State.WINDUP:
			_state_time = windup_time
			# Bocca aperta e leggero ingrandimento: telegrafo della carica.
			sprite.play("open")
			_tween_scale(_base_scale * 1.07, 0.35)
		State.LUNGE:
			_state_time = lunge_time
		State.RECOVER:
			_state_time = recover_time
			sprite.play("idle")
			_tween_scale(_base_scale, 0.3)

func _fire_triple() -> void:
	if bullet_parent == null:
		return
	for offset in [-18.0, 0.0, 18.0]:
		_spawn_bullet(Vector2.LEFT, SHOT_SPEED, position + Vector2(-56.0, offset))

func _fire_fan() -> void:
	if bullet_parent == null:
		return
	var base := (_player_point() - global_position).normalized()
	if base == Vector2.ZERO:
		base = Vector2.LEFT
	for angle in FAN_ANGLES:
		_spawn_bullet(base.rotated(deg_to_rad(angle)), SHOT_SPEED, position + Vector2(-56.0, 0.0))

func _spawn_bullet(direction: Vector2, speed: float, at: Vector2) -> void:
	var bullet := bullet_scene.instantiate()
	bullet.direction = direction
	bullet.speed = speed
	bullet.position = at
	bullet_parent.add_child(bullet)

func _player_point() -> Vector2:
	if _player != null and is_instance_valid(_player):
		return _player.global_position
	return global_position + Vector2(-200.0, 0.0)

func _player_y() -> float:
	return _player_point().y

func _tween_scale(target: Vector2, seconds: float) -> void:
	if _scale_tween != null and _scale_tween.is_valid():
		_scale_tween.kill()
	_scale_tween = create_tween()
	_scale_tween.tween_property(sprite, "scale", target, seconds)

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
	explosion.position = position + Vector2(randf_range(-55.0, 55.0), randf_range(-50.0, 50.0))
	explosion.play_sound = with_sound
	effects_parent.add_child(explosion)
