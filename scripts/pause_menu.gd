extends CanvasLayer

## Menu di pausa e schermata di game over.
## Il nodo è sempre attivo (process_mode = Always) così ESC e i pulsanti funzionano
## anche mentre l'albero è in pausa.

signal restart_requested
signal quit_requested

@onready var panel: Control = $Panel
@onready var title: Label = $Panel/Center/VBox/Title
@onready var resume_button: Button = $Panel/Center/VBox/Resume
@onready var restart_button: Button = $Panel/Center/VBox/Restart
@onready var quit_button: Button = $Panel/Center/VBox/Quit

var _game_over := false

func _ready() -> void:
	panel.visible = false
	if OS.has_feature("web"):
		quit_button.text = "Torna al progetto"
	resume_button.pressed.connect(close)
	restart_button.pressed.connect(func() -> void: restart_requested.emit())
	quit_button.pressed.connect(func() -> void: quit_requested.emit())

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
	panel.visible = true
	get_tree().paused = true
	resume_button.grab_focus()

func open_game_over() -> void:
	_game_over = true
	title.text = "GAME OVER"
	resume_button.visible = false
	panel.visible = true
	get_tree().paused = true
	restart_button.grab_focus()

func close() -> void:
	panel.visible = false
	get_tree().paused = false
