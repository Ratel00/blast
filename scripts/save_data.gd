extends Node

## Dati persistenti del gioco (user://save.cfg): volume musica e migliori punteggi.

signal music_volume_changed(value: float)
signal scores_changed

const PATH := "user://save.cfg"
const DEFAULT_MUSIC := 1.0
const MAX_SCORES := 5

var music_volume := DEFAULT_MUSIC
var scores: Array[int] = []

func _ready() -> void:
	load_data()

func load_data() -> void:
	var config := ConfigFile.new()
	if config.load(PATH) != OK:
		return
	music_volume = clampf(float(config.get_value("audio", "music_volume", DEFAULT_MUSIC)), 0.0, 1.0)
	var stored = config.get_value("scores", "list", [])
	if stored is Array:
		scores.clear()
		for value in stored:
			scores.append(int(value))
		_sort_and_trim()

func save_data() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "music_volume", music_volume)
	config.set_value("scores", "list", scores)
	config.save(PATH)

func set_music_volume(value: float, save := true) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	music_volume_changed.emit(music_volume)
	if save:
		save_data()

func best_score() -> int:
	return scores[0] if not scores.is_empty() else 0

## Registra un punteggio e restituisce la posizione (1-based) se entra in classifica, altrimenti 0.
func submit_score(value: int) -> int:
	if value <= 0:
		return 0
	var better := 0
	for entry in scores:
		if entry > value:
			better += 1
	scores.append(value)
	_sort_and_trim()
	save_data()
	scores_changed.emit()
	var rank := better + 1
	return rank if rank <= MAX_SCORES else 0

func _sort_and_trim() -> void:
	scores.sort()
	scores.reverse()
	if scores.size() > MAX_SCORES:
		scores.resize(MAX_SCORES)
