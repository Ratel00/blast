extends AnimatedSprite2D

## Esplosione usa-e-getta: suona, si anima e si toglie da sola alla fine.
## `sound_override` permette di usare un suono diverso (es. morte del giocatore).

@export var sound_override: AudioStream

@onready var sound: AudioStreamPlayer = $Sound

func _ready() -> void:
	if sound_override != null:
		sound.stream = sound_override
	sound.play()
	animation_finished.connect(queue_free)
	play()
