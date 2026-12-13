extends Node

## Colonna sonora del gioco.
##
## Usa le tracce CC-BY di Oblidivm incluse in res://assets/music/.
## Se trovi file audio in user://music/ (cartella locale, mai nel repository)
## usa quelli al loro posto: così puoi ascoltare la tua musica senza
## distribuirla.

const MUSIC_DIR := "res://assets/music/"
const LOCAL_DIR := "user://music/"

## Loop di gioco, nell'ordine in cui vengono riprodotti.
const TRACKS: Array[String] = [
	"rain_of_lasers.ogg",
	"battle_in_the_stars.ogg",
	"space_heroes.ogg",
	"alone_against_enemy.ogg",
	"without_fear.ogg",
]

## Altre tracce del pack, pronte per titolo, menu, boss e fine partita.
const EXTRA_TRACKS := {
	"title": "skyfire_title.ogg",
	"menu": "brave_pilots_menu.ogg",
	"boss": "deathmatch_boss.ogg",
	"victory": "victory.ogg",
	"game_over": "defeated_game_over.ogg",
}

@export var base_volume_db := -8.0
## Se impostato ("level", "boss", "title"…) parte direttamente con quel ruolo.
@export var start_key := ""

@onready var player: AudioStreamPlayer = $Player

var _playlist: Array[String] = []
var _index := 0
var _failures := 0
var _loop_current := true
var _using_local := false
var _current_key := ""

func _ready() -> void:
	SaveData.music_volume_changed.connect(_apply_volume)
	_apply_volume(SaveData.music_volume)
	player.finished.connect(_advance)
	_playlist = _build_playlist()
	if start_key != "":
		play_named(start_key)
	else:
		_play_current()

## Converte il volume lineare 0..1 in dB, mantenendo il livello massimo a base_volume_db.
func _apply_volume(value: float) -> void:
	player.volume_db = base_volume_db + linear_to_db(maxf(value, 0.001))

func _process(_delta: float) -> void:
	player.stream_paused = get_tree().paused

## Preferisce gli eventuali file locali in user://music/, altrimenti le tracce incluse.
func _build_playlist() -> Array[String]:
	var local := _local_tracks()
	if not local.is_empty():
		_using_local = true
		return local

	var bundled: Array[String] = []
	for track in TRACKS:
		bundled.append(MUSIC_DIR + track)
	return bundled

func _local_tracks() -> Array[String]:
	var local: Array[String] = []
	if DirAccess.dir_exists_absolute(LOCAL_DIR):
		for file in DirAccess.get_files_at(LOCAL_DIR):
			if file.get_extension().to_lower() in ["ogg", "mp3", "wav"]:
				local.append(LOCAL_DIR + file)
		local.sort()
	return local

## Riproduce una traccia per ruolo: "level", "boss", "victory", "game_over", "title", "menu".
## Come "music" di un livello si può usare anche un nome file di TRACKS
## (es. "space_heroes.ogg") per cambiare brano da un livello all'altro.
## Se l'utente ha musica locale, i ruoli di gioco usano quella playlist.
func play_named(key: String, loop := true) -> void:
	if key == _current_key and player.playing:
		return
	if key == "level" or key == "boss" or key in TRACKS:
		var local := _local_tracks()
		if not local.is_empty():
			if _using_local and player.playing:
				return
			_using_local = true
			_playlist = local
			_index = 0
			_loop_current = loop
			_failures = 0
			_current_key = key
			_play_current()
			return

	var file := ""
	if key == "level":
		file = TRACKS[0]
	elif key in TRACKS:
		file = key
	elif EXTRA_TRACKS.has(key):
		file = EXTRA_TRACKS[key]
	if file == "":
		return
	_using_local = false
	_playlist = [MUSIC_DIR + file]
	_index = 0
	_loop_current = loop
	_failures = 0
	_current_key = key
	_play_current()

func _play_current() -> void:
	if _playlist.is_empty():
		return
	_index %= _playlist.size()
	var path := _playlist[_index]
	var stream := _load_stream(path)
	if stream == null:
		_failures += 1
		if _failures >= _playlist.size():
			_failures = 0
			push_warning("Nessuna traccia audio caricabile.")
			return
		_advance()
		return
	_failures = 0
	player.stream = stream
	player.play()

func _load_stream(path: String) -> AudioStream:
	if path.begins_with("res://"):
		if ResourceLoader.exists(path):
			return load(path)
		return null
	match path.get_extension().to_lower():
		"ogg":
			return AudioStreamOggVorbis.load_from_file(path)
		"mp3":
			return AudioStreamMP3.load_from_file(path)
		"wav":
			return AudioStreamWAV.load_from_file(path)
	return null

func _advance() -> void:
	if not _loop_current or _playlist.is_empty():
		return
	_index = (_index + 1) % _playlist.size()
	_play_current()

func stop() -> void:
	player.stop()

## Rilascia il flusso audio alla chiusura della scena.
func _exit_tree() -> void:
	if player != null:
		player.stop()
		player.stream = null
