extends Area2D

## Potenziamento raccoglibile: entra da destra, oscilla e attraversa la scena
## verso sinistra. Il giocatore lo raccoglie toccandolo; se esce, sparisce.

@export var kind := "cluster"
@export var speed := 70.0
@export var bob_amplitude := 7.0
@export var bob_speed := 2.4

var _time := 0.0
var _base_y := 0.0
var _collected := false
var _base_scale := Vector2.ONE

@onready var sprite: Sprite2D = $Sprite
@onready var pickup_sound: AudioStreamPlayer = $PickupSound

func _ready() -> void:
	_base_y = position.y
	_base_scale = sprite.scale
	_time = randf() * TAU

func _physics_process(delta: float) -> void:
	if _collected:
		return
	_time += delta
	position.x -= speed * delta
	position.y = _base_y + sin(_time * bob_speed) * bob_amplitude
	# Pulsazione leggera: aiuta a notarlo fra nemici e proiettili.
	sprite.scale = _base_scale * (1.0 + 0.08 * sin(_time * 6.0))
	if position.x < -40.0:
		queue_free()

## Raccolto dal giocatore: nasconde l'oggetto, suona il jingle e lo rimuove.
## Il tipo si legge da `kind` prima di chiamare questa funzione.
func collect() -> void:
	if _collected:
		return
	_collected = true
	set_deferred("monitorable", false)
	visible = false
	if pickup_sound.stream != null:
		pickup_sound.play()
		await pickup_sound.finished
	queue_free()
