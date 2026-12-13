extends Node2D

## Controller di livello: ondate a tempo, comparsa del boss, vittoria.
## La campagna è una sequenza di livelli in LEVELS: finito un boss si passa
## al livello successivo mantenendo punti e vite; dopo l'ultimo c'è la vittoria.

const ENEMY_SPAWN_X := 620.0
const PLAYER_START := Vector2(90.0, 162.0)
const REPO_URL := "https://github.com/Ratel00/blast"
const PLAYER_EXPLOSION_SOUND := preload("res://assets/audio/player_explosion.wav")
## Massimo di potenziamenti in scena contemporaneamente.
const MAX_POWERUPS := 2
const POWERUP_LABELS := {"cluster": "SPARO A GRAPPOLO"}

const LEVELS: Array[Dictionary] = [
	{
		"duration": 90.0,
		"boss_scene": "res://scenes/boss.tscn",
		"boss_hp": 80,
		"boss_bonus": 3000,
		"music": "level",
		"boss_music": "boss",
		"powerup_interval": 18.0,
		"waves": {
			"interval_start": 1.5,
			"interval_end": 0.8,
			"count_mid": 2,
			"count_late": 3,
			"big_every": 12.0,
			"big_count": 5,
		},
		"background": {
			"textures": {
				"scale": 2.0,
				"back": "res://assets/backgrounds/ansimuz_old/back.png",
				"back_speed": 8.0,
				"mid": "res://assets/backgrounds/ansimuz_old/far-planets.png",
				"mid_speed": 14.0,
				"stars": "res://assets/backgrounds/ansimuz_old/stars.png",
				"stars_speed": 24.0,
				"props": [
					{"path": "res://assets/backgrounds/ansimuz_old/planet-big.png", "x": 440.0, "y": 110.0, "speed": 2.0},
					{"path": "res://assets/backgrounds/ansimuz_old/planet-ring.png", "x": 22.0, "y": 160.0, "speed": 2.0},
				],
			},
		},
	},
	{
		# Nebulosa blu: ondate più fitte e boss più resistente.
		"duration": 75.0,
		"boss_scene": "res://scenes/boss_2.tscn",
		"boss_hp": 110,
		"boss_bonus": 4000,
		"music": "space_heroes.ogg",
		"boss_music": "boss",
		"powerup_interval": 14.0,
		"enemy_speed_bonus": 15.0,
		"enemy_hp_bonus": 0.15,
		"enemy_fire_interval": 1.7,
		"waves": {
			"interval_start": 1.4,
			"interval_end": 0.7,
			"count_mid": 2,
			"count_late": 4,
			"big_every": 10.0,
			"big_count": 6,
		},
		"background": {
			"modulate": Color(0.78, 0.78, 0.9),
			"textures": {
				"scale": 2.0,
				"back": "res://assets/backgrounds/ansimuz_blue/blue-back.png",
				"back_speed": 10.0,
				"stars": "res://assets/backgrounds/ansimuz_blue/blue-stars.png",
				"stars_speed": 28.0,
				"props": [
					{"path": "res://assets/backgrounds/ansimuz_blue/prop-planet-big.png", "x": 210.0, "y": 78.0, "speed": 1.5},
					{"path": "res://assets/backgrounds/ansimuz_blue/prop-planet-small.png", "x": 70.0, "y": 250.0, "speed": 2.0},
					{"path": "res://assets/backgrounds/ansimuz_blue/asteroid-1.png", "x": 400.0, "y": 60.0, "speed": 6.0},
					{"path": "res://assets/backgrounds/ansimuz_blue/asteroid-2.png", "x": 520.0, "y": 210.0, "speed": 8.0},
				],
			},
		},
	},
]

enum Phase { INTRO, WAVES, BOSS_WAIT, BOSS, CLEARED, VICTORY, GAME_OVER }

@export var enemy_scene: PackedScene = preload("res://scenes/enemy.tscn")
@export var explosion_scene: PackedScene = preload("res://scenes/explosion.tscn")
@export var powerup_scene: PackedScene = preload("res://scenes/powerup.tscn")

@onready var player: Area2D = $Player
@onready var enemies: Node2D = $Enemies
@onready var bullets: Node2D = $Bullets
@onready var pickups: Node2D = $Pickups
@onready var effects: Node2D = $Effects
@onready var background: Node2D = $Background
@onready var hud: CanvasLayer = $HUD
@onready var pause_menu: CanvasLayer = $PauseMenu
@onready var music: Node = $Music

var score := 0
var lives := 3

var _level_index := 0
var _phase := Phase.INTRO
var _time_left := 0.0
var _phase_timer := 0.0
var _spawn_timer := 0.0
var _big_wave_timer := 12.0
var _powerup_timer := 0.0
var _boss_wait := 0.0
var _debug_timer := false
var _boss: Node2D
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	player.bullet_parent = bullets
	player.damaged.connect(_on_player_damaged)
	player.powerup_collected.connect(_on_powerup_collected)
	pause_menu.restart_requested.connect(_restart)
	pause_menu.quit_requested.connect(_quit)
	pause_menu.menu_requested.connect(_back_to_menu)
	hud.set_score(score)
	hud.set_lives(lives)
	hud.set_timer_visible(false)
	_start_level(0)

func _start_level(index: int) -> void:
	_level_index = index
	var config: Dictionary = LEVELS[index]
	_time_left = float(config["duration"])
	_phase = Phase.INTRO
	_phase_timer = 1.5
	_spawn_timer = 0.8
	_big_wave_timer = float(config.get("waves", {}).get("big_every", 12.0))
	_powerup_timer = maxf(float(config.get("powerup_interval", 18.0)) * 0.5, 5.0)
	_boss_wait = 0.0
	background.configure(config.get("background", {}))
	hud.set_level(index + 1)
	hud.show_banner("LIVELLO %d" % (index + 1), 1.5)
	music.play_named(config["music"])

func _process(delta: float) -> void:
	match _phase:
		Phase.INTRO:
			_phase_timer -= delta
			if _phase_timer <= 0.0:
				_phase = Phase.WAVES
		Phase.WAVES:
			_process_waves(delta)
		Phase.BOSS_WAIT:
			_process_boss_wait(delta)
		Phase.CLEARED:
			_phase_timer -= delta
			if _phase_timer <= 0.0:
				_finish_level()

	if _debug_timer:
		hud.set_time(_time_left)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_timer"):
		_debug_timer = not _debug_timer
		hud.set_timer_visible(_debug_timer)
		get_viewport().set_input_as_handled()

func _process_waves(delta: float) -> void:
	var config: Dictionary = LEVELS[_level_index]
	var waves: Dictionary = config.get("waves", {})
	var duration := float(config["duration"])
	_time_left = maxf(0.0, _time_left - delta)
	var progress := 1.0 - (_time_left / duration if duration > 0.0 else 1.0)

	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = lerpf(float(waves.get("interval_start", 1.5)), float(waves.get("interval_end", 0.8)), progress)
		var count := 1
		if progress >= 0.7:
			count = int(waves.get("count_late", 3))
		elif progress >= 0.35:
			count = int(waves.get("count_mid", 2))
		_spawn_wave(count, progress)

	if progress > 0.66:
		_big_wave_timer -= delta
		if _big_wave_timer <= 0.0:
			_big_wave_timer = float(waves.get("big_every", 12.0))
			_spawn_wave(int(waves.get("big_count", 5)), progress)

	_process_powerups(delta)

	if _time_left <= 0.0:
		_phase = Phase.BOSS_WAIT
		_boss_wait = 0.0
		hud.show_banner("ATTENZIONE", 1.5)

## Potenziamenti: uno ogni tanto durante le ondate, se non ce ne sono già troppi.
func _process_powerups(delta: float) -> void:
	_powerup_timer -= delta
	if _powerup_timer > 0.0:
		return
	_powerup_timer = float(LEVELS[_level_index].get("powerup_interval", 18.0))
	if pickups.get_child_count() >= MAX_POWERUPS:
		return
	_spawn_powerup()

func _spawn_powerup() -> void:
	var powerup := powerup_scene.instantiate()
	powerup.position = Vector2(ENEMY_SPAWN_X + 20.0, _rng.randf_range(56.0, 268.0))
	pickups.add_child(powerup)

func _process_boss_wait(delta: float) -> void:
	if enemies.get_child_count() == 0:
		_spawn_boss()
		return
	_boss_wait += delta
	# Rete di sicurezza: se qualcosa resta bloccato, lo si rimuove.
	if _boss_wait > 20.0:
		for enemy in enemies.get_children():
			enemy.queue_free()
		_spawn_boss()

func _spawn_wave(count: int, progress: float) -> void:
	var base_y := _rng.randf_range(80.0, 244.0)
	for i in count:
		var y := clampf(base_y + (float(i) - (count - 1) / 2.0) * 34.0, 45.0, 280.0)
		_spawn_enemy(y, -float(i) * 46.0, progress)

func _spawn_enemy(y: float, x_offset: float, progress: float) -> void:
	var config: Dictionary = LEVELS[_level_index]
	var enemy := enemy_scene.instantiate()
	enemy.bullet_parent = bullets
	enemy.position = Vector2(ENEMY_SPAWN_X + x_offset, y)
	# Difficoltà del livello: velocità extra e più probabilità di nemici coriacei.
	var speed_bonus := float(config.get("enemy_speed_bonus", 0.0))
	var hp_bonus := float(config.get("enemy_hp_bonus", 0.0))
	enemy.speed = _rng.randf_range(55.0, 75.0) + 25.0 * progress + speed_bonus
	var fire_interval := float(config.get("enemy_fire_interval", 0.0))
	if fire_interval > 0.0:
		enemy.fire_interval = fire_interval
	if progress > 0.8 and _rng.randf() < 0.25 + hp_bonus:
		enemy.hp = 3
	elif progress < 0.35 and _rng.randf() < maxf(0.5 - hp_bonus * 2.0, 0.0):
		enemy.hp = 1
	else:
		enemy.hp = 2
	if _rng.randf() < 0.35:
		enemy.sprite_texture = preload("res://assets/sprites/enemy_ufo.png")
	enemy.killed.connect(_on_enemy_killed)
	enemies.add_child(enemy)

func _spawn_boss() -> void:
	var config: Dictionary = LEVELS[_level_index]
	var boss: Node2D = load(config["boss_scene"]).instantiate()
	boss.bullet_parent = bullets
	boss.effects_parent = effects
	boss.position = Vector2(660.0, 162.0)
	boss.hp = int(config.get("boss_hp", boss.hp))
	boss.bonus_points = int(config["boss_bonus"])
	boss.killed.connect(_on_boss_killed)
	enemies.add_child(boss)
	_boss = boss
	_phase = Phase.BOSS
	hud.show_banner("BOSS", 1.2)
	music.play_named(config["boss_music"])

func _on_enemy_killed(points: int, at: Vector2) -> void:
	score += points
	hud.set_score(score)
	_spawn_explosion(at)

## Messaggio breve quando il giocatore raccoglie un potenziamento.
func _on_powerup_collected(kind: String) -> void:
	hud.show_banner(str(POWERUP_LABELS.get(kind, "POTENZIAMENTO")), 1.2)

func _on_boss_killed(points: int) -> void:
	_boss = null
	score += points
	hud.set_score(score)
	lives += 1
	hud.set_lives(lives)
	for bullet in bullets.get_children():
		bullet.queue_free()
	_phase = Phase.CLEARED
	_phase_timer = 2.0
	hud.show_banner("LIVELLO %d COMPLETATO" % (_level_index + 1), 2.0)

## Fine livello: se ci sono altri livelli si prosegue, altrimenti si vince.
func _finish_level() -> void:
	if _level_index + 1 < LEVELS.size():
		_start_next_level()
	else:
		_open_victory()

func _start_next_level() -> void:
	_clear_field()
	player.position = PLAYER_START
	_start_level(_level_index + 1)

## Svuota nemici, proiettili ed effetti residui prima del livello successivo.
func _clear_field() -> void:
	for enemy in enemies.get_children():
		enemy.queue_free()
	for bullet in bullets.get_children():
		bullet.queue_free()
	for effect in effects.get_children():
		effect.queue_free()
	for pickup in pickups.get_children():
		pickup.queue_free()

func _open_victory() -> void:
	_phase = Phase.VICTORY
	hud.hide_banner()
	music.play_named("victory", false)
	var rank := SaveData.submit_score(score)
	pause_menu.open_victory(score, SaveData.best_score(), rank)

func _on_player_damaged() -> void:
	if _phase == Phase.GAME_OVER or _phase == Phase.VICTORY:
		return
	lives -= 1
	hud.set_lives(maxi(lives, 0))
	hud.flash_lives()
	if lives <= 0:
		_phase = Phase.GAME_OVER
		hud.hide_banner()
		player.die()
		_spawn_explosion(player.global_position, PLAYER_EXPLOSION_SOUND)
		music.play_named("game_over", false)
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

func _back_to_menu() -> void:
	music.stop()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menu.tscn")

func _quit() -> void:
	SaveData.save_data()
	music.stop()
	# Sul web get_tree().quit() lascia il canvas congelato: si torna alla pagina del progetto.
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.location.href = '%s';" % REPO_URL)
		return
	await get_tree().process_frame
	get_tree().quit()
