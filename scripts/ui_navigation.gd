extends Node

## Aggiunge WASD alla navigazione dei menu (azioni ui_*),
## mantenendo frecce e gamepad già configurati da Godot.

const BINDINGS := {
	"ui_left": KEY_A,
	"ui_right": KEY_D,
	"ui_up": KEY_W,
	"ui_down": KEY_S,
}

func _ready() -> void:
	for action in BINDINGS:
		if not InputMap.has_action(action):
			continue
		var key: int = BINDINGS[action]
		var present := false
		for event in InputMap.action_get_events(action):
			if event is InputEventKey and event.physical_keycode == key:
				present = true
				break
		if present:
			continue
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)
