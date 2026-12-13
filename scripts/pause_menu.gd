extends CanvasLayer

## Menu di pausa e schermata di game over.
## Il nodo è sempre attivo (process_mode = Always) così ESC e i controlli funzionano
## anche mentre l'albero è in pausa.

signal restart_requested
signal quit_requested
signal menu_requested

@onready var panel: Control = $Panel
@onready var title: Label = $Panel/Center/VBox/Title
@onready var score_label: Label = $Panel/Center/VBox/Score
@onready var volume_row: HBoxContainer = $Panel/Center/VBox/VolumeRow
@onready var volume_slider: HSlider = $Panel/Center/VBox/VolumeRow/Slider
@onready var volume_value: Label = $Panel/Center/VBox/VolumeRow/Value
@onready var resume_button: Button = $Panel/Center/VBox/Resume
@onready var restart_button: Button = $Panel/Center/VBox/Restart
@onready var menu_button: Button = $Panel/Center/VBox/Menu
@onready var quit_button: Button = $Panel/Center/VBox/Quit

var _game_over := false

func _ready() -> void:
	panel.visible = false
	if OS.has_feature("web"):
		quit_button.text = "Torna al progetto"

	volume_slider.value = roundf(SaveData.music_volume * 100.0)
	_update_volume_label(volume_slider.value)
	volume_slider.value_changed.connect(_on_volume_changed)
	volume_slider.drag_ended.connect(func(_changed: bool) -> void: SaveData.save_data())

	resume_button.pressed.connect(close)
	restart_button.pressed.connect(func() -> void: restart_requested.emit())
	menu_button.pressed.connect(func() -> void: menu_requested.emit())
	quit_button.pressed.connect(func() -> void: quit_requested.emit())

func _on_volume_changed(value: float) -> void:
	_update_volume_label(value)
	SaveData.set_music_volume(value / 100.0, false)

func _update_volume_label(value: float) -> void:
	volume_value.text = "%d%%" % int(roundf(value))

func _unhandled_input(event: InputEvent) -> void:
	if _game_over:
		return
	if event.is_action_pressed("pause"):
		if panel.visible:
			close()
		else:
			open_pause()
		get_viewport().set_input_as_handled()

func open_pause() -> void:
	_game_over = false
	title.text = "PAUSA"
	resume_button.visible = true
	score_label.visible = false
	volume_row.visible = true
	menu_button.visible = false
	panel.visible = true
	get_tree().paused = true
	resume_button.grab_focus()

func open_game_over(score: int, best: int, rank: int) -> void:
	_show_result("GAME OVER", score, best, rank)

func open_victory(score: int, best: int, rank: int) -> void:
	_show_result("HAI VINTO", score, best, rank)

func _show_result(title_text: String, score: int, best: int, rank: int) -> void:
	_game_over = true
	title.text = title_text
	resume_button.visible = false
	volume_row.visible = false
	score_label.visible = true
	menu_button.visible = true
	var text := "PUNTI %d\nRECORD %d" % [score, best]
	if rank == 1:
		text += "\nNUOVO RECORD!"
	elif rank > 1:
		text += "\n%d° posto in classifica" % rank
	if SaveData.scores.size() > 1:
		var parts := PackedStringArray()
		for entry in SaveData.scores:
			parts.append(str(entry))
		text += "\nMIGLIORI " + ", ".join(parts)
	score_label.text = text
	panel.visible = true
	get_tree().paused = true
	restart_button.grab_focus()

func close() -> void:
	SaveData.save_data()
	panel.visible = false
	get_tree().paused = false
