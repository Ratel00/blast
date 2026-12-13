extends Area2D

## Proiettile generico: usato sia dal giocatore (verso destra) sia dai nemici (verso sinistra).

@export var speed := 520.0
@export var direction := Vector2.RIGHT

@onready var sprite: Sprite2D = $Sprite

func _ready() -> void:
	# Lo sprite segue la traiettoria: serve per i colpi inclinati del grappolo.
	sprite.rotation = direction.angle()

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	if position.x < -48.0 or position.x > 624.0 or position.y < -48.0 or position.y > 372.0:
		queue_free()

## Chiamata dall'area colpita per togliere il proiettile dalla scena.
func consume() -> void:
	queue_free()
