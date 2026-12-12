extends Node2D

## Livello di prova: gestisce spawn dei nemici, punteggio, vite e stato di gioco.

const ENEMY_SPAWN_X := 620.0
const PLAYER_START := Vector2(90.0, 162.0)
const REPO_URL := "https://github.com/Ratel00/blast"
const PLAYER_EXPLOSION_SOUND := preload("res://assets/audio/player_explosion.wav")

@export var enemy_scene: PackedScene = preload("res://scenes/enemy.tscn")
@export var explosion_scene: PackedScene = preload("res://scenes/explosion.tscn")

@onready var player: Area2D = $Player
@onready var enemies: Node2D = $Enemies
@onready var bullets: Node2D = $Bullets
@onready var effects: Node2D = $Effects
@onready var hud: CanvasLayer = $HUD
@onready var pause_menu: CanvasLayer = $PauseMenu
@onready var music: Node = $Music

var score := 0
var lives := 3
var _game_over := false
var _spawn_timer := 1.0
var _spawn_interval := 1.5
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	player.bullet_parent = bullets
	player.damaged.connect(_on_player_damaged)
	pause_menu.restart_requested.connect(_restart)
	pause_menu.quit_requested.connect(_quit)
	hud.set_score(score)
	hud.set_lives(lives)

func _process(delta: float) -> void:
	if _game_over:
		return
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_interval = maxf(0.65, _spawn_interval - 0.012)
		_spawn_timer = _spawn_interval
		_spawn_enemy()

func _spawn_enemy() -> void:
	var enemy := enemy_scene.instantiate()
	enemy.bullet_parent = bullets
	enemy.position = Vector2(ENEMY_SPAWN_X, _rng.randf_range(50.0, 274.0))
	enemy.speed = _rng.randf_range(55.0, 95.0)
	enemy.hp = 1 if _rng.randf() < 0.3 else 2
	if _rng.randf() < 0.35:
		enemy.sprite_texture = preload("res://assets/sprites/enemy_ufo.png")
	enemy.killed.connect(_on_enemy_killed)
	enemies.add_child(enemy)

func _on_enemy_killed(points: int, at: Vector2) -> void:
	score += points
	hud.set_score(score)
	_spawn_explosion(at)

func _on_player_damaged() -> void:
	if _game_over:
		return
	lives -= 1
	hud.set_lives(maxi(lives, 0))
	hud.flash_lives()
	#hud.flash_damage()
	if lives <= 0:
		_game_over = true
		player.die()
		_spawn_explosion(player.global_position, PLAYER_EXPLOSION_SOUND)
		music.stop()
		await get_tree().create_timer(0.9).timeout
		var rank := SaveData.submit_score(score)
		pause_menu.open_game_over(score, SaveData.best_score(), rank)

func _spawn_explosion(at: Vector2, sound: AudioStream = null) -> void:
	var explosion := explosion_scene.instantiate()
	explosion.position = at
	if sound != null:
		explosion.sound_override = sound
	effects.add_child(explosion)

func _restart() -> void:
	music.stop()
	get_tree().paused = false
	get_tree().reload_current_scene()

func _quit() -> void:
	SaveData.save_data()
	music.stop()
	# Sul web get_tree().quit() lascia il canvas congelato: si torna alla pagina del progetto.
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.location.href = '%s';" % REPO_URL)
		return
	await get_tree().process_frame
	get_tree().quit()
