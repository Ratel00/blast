extends AnimatedSprite2D

## Esplosione usa-e-getta: suona, si anima e si toglie da sola alla fine.
## `sound_override` permette di usare un suono diverso (es. morte del giocatore),
## `play_sound` di zittirla quando ne partono tante insieme.

@export var sound_override: AudioStream
@export var play_sound := true

@onready var sound: AudioStreamPlayer = $Sound

func _ready() -> void:
	if play_sound:
		if sound_override != null:
			sound.stream = sound_override
		sound.play()
	animation_finished.connect(queue_free)
	play()
