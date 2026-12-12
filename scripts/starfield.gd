extends Node2D

## Campo stellato procedurale con parallasse a tre profondità.

const VIEW_SIZE := Vector2(576.0, 324.0)

@export var star_count := 80
@export var base_speed := 18.0

var _stars: Array[Vector3] = []
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	z_index = -10
	_rng.seed = 20261212
	for i in star_count:
		_stars.append(Vector3(_rng.randf() * VIEW_SIZE.x, _rng.randf() * VIEW_SIZE.y, _rng.randf_range(0.3, 1.0)))

func _process(delta: float) -> void:
	for i in _stars.size():
		var star := _stars[i]
		star.x -= base_speed * star.z * delta
		if star.x < -2.0:
			star.x += VIEW_SIZE.x + 4.0
			star.y = _rng.randf() * VIEW_SIZE.y
		_stars[i] = star
	queue_redraw()

func _draw() -> void:
	for star in _stars:
		var size := 1.0 if star.z < 0.7 else 2.0
		var color := Color(0.45, 0.5, 0.68).lerp(Color(1.0, 1.0, 1.0), star.z)
		draw_rect(Rect2(Vector2(roundf(star.x), roundf(star.y)), Vector2(size, size)), color)
