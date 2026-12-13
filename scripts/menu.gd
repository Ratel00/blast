extends Control

## Menu iniziale: gioca, classifica dei record e uscita.

const GAME_SCENE := "res://scenes/game.tscn"
const REPO_URL := "https://github.com/Ratel00/blast"

@onready var play_button: Button = $Center/VBox/Play
@onready var quit_button: Button = $Center/VBox/Quit
@onready var scores_rows: Label = $Center/VBox/ScoresRows
@onready var version_label: Label = $Version

func _ready() -> void:
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	version_label.text = "v" + version if version != "" else ""
	if OS.has_feature("web"):
		quit_button.text = "Torna al progetto"

	play_button.pressed.connect(_start_game)
	quit_button.pressed.connect(_quit)
	SaveData.scores_changed.connect(_refresh_scores)
	_refresh_scores()
	play_button.grab_focus()

func _refresh_scores() -> void:
	if SaveData.scores.is_empty():
		scores_rows.text = "Nessun record"
		return
	var lines := PackedStringArray()
	for i in SaveData.scores.size():
		lines.append("%d. %d" % [i + 1, SaveData.scores[i]])
	scores_rows.text = "\n".join(lines)

func _start_game() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)

func _quit() -> void:
	SaveData.save_data()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.location.href = '%s';" % REPO_URL)
		return
	get_tree().quit()
