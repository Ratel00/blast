extends AnimatedSprite2D

## Esplosione usa-e-getta: si toglie da sola quando l'animazione finisce.

func _ready() -> void:
	animation_finished.connect(queue_free)
	play()
