extends Node2D

## Fondale del livello, in due modalità:
## - procedurale: nebulosa + stelle con parallasse;
## - a texture: sfondo, stelle e oggetti (pianeti/asteroidi) con parallasse.
## Ogni livello sceglie la modalità con un dizionario (vedi LEVELS in main.gd).

const VIEW_SIZE := Vector2(576.0, 324.0)

@export var star_count := 80
@export var base_speed := 18.0
@export var star_tint := Color(0.55, 0.62, 0.85)
@export var seed_value := 20261212

@export_group("Nebulosa")
@export var nebula_enabled := true
@export var nebula_tint := Color(0.30, 0.28, 0.62)
@export var nebula_density := 0.45
@export var nebula_max_alpha := 0.35

var _stars: Array[Vector3] = []
var _nebula: ImageTexture
var _rng := RandomNumberGenerator.new()

var _tex_back: Texture2D
var _tex_mid: Texture2D
var _tex_stars: Texture2D
var _tex_scale := 2.0
var _back_speed := 10.0
var _mid_speed := 14.0
var _stars_speed := 18.0
var _back_offset := 0.0
var _mid_offset := 0.0
var _stars_offset := 0.0
var _props: Array[Dictionary] = []

func _ready() -> void:
	z_index = -10
	_apply({})

## Applica la configurazione di un livello e rigenera il fondale.
func configure(options: Dictionary) -> void:
	_apply(options)

func _apply(options: Dictionary) -> void:
	modulate = options.get("modulate", Color.WHITE)
	star_count = int(options.get("star_count", star_count))
	base_speed = float(options.get("speed", base_speed))
	star_tint = options.get("star_tint", star_tint)
	seed_value = int(options.get("seed", seed_value))
	nebula_enabled = bool(options.get("nebula", nebula_enabled))
	nebula_tint = options.get("nebula_tint", nebula_tint)
	nebula_density = float(options.get("nebula_density", nebula_density))
	nebula_max_alpha = float(options.get("nebula_max_alpha", nebula_max_alpha))
	_load_textures(options.get("textures", {}))
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if _tex_back != null else CanvasItem.TEXTURE_FILTER_LINEAR
	_regenerate()
	queue_redraw()

func _load_textures(textures: Dictionary) -> void:
	_tex_back = null
	_tex_mid = null
	_tex_stars = null
	_props.clear()
	_back_offset = 0.0
	_mid_offset = 0.0
	_stars_offset = 0.0
	if textures.is_empty():
		return
	_tex_scale = float(textures.get("scale", 2.0))
	_back_speed = float(textures.get("back_speed", 10.0))
	_mid_speed = float(textures.get("mid_speed", 14.0))
	_stars_speed = float(textures.get("stars_speed", 18.0))
	var back_path := str(textures.get("back", ""))
	if back_path != "":
		_tex_back = load(back_path)
	var mid_path := str(textures.get("mid", ""))
	if mid_path != "":
		_tex_mid = load(mid_path)
	var stars_path := str(textures.get("stars", ""))
	if stars_path != "":
		_tex_stars = load(stars_path)
	for entry in textures.get("props", []):
		if not entry is Dictionary:
			continue
		var path := str(entry.get("path", ""))
		if path == "":
			continue
		var tex: Texture2D = load(path)
		if tex == null:
			continue
		_props.append({
			"texture": tex,
			"position": Vector2(float(entry.get("x", 0.0)), float(entry.get("y", 0.0))),
			"speed": float(entry.get("speed", 0.0)),
		})

func _regenerate() -> void:
	_rng.seed = seed_value
	_stars.clear()
	for i in star_count:
		_stars.append(Vector3(_rng.randf() * VIEW_SIZE.x, _rng.randf() * VIEW_SIZE.y, _rng.randf_range(0.3, 1.0)))
	_nebula = _build_nebula() if nebula_enabled and _tex_back == null else null

func _build_nebula() -> ImageTexture:
	var width := int(VIEW_SIZE.x / 2.0)
	var height := int(VIEW_SIZE.y / 2.0)
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.02
	noise.fractal_octaves = 4
	var image := Image.create(width, height, false, Image.FORMAT_RGBA8)
	var range_size := maxf(1.0 - nebula_density, 0.001)
	for y in height:
		for x in width:
			var value := noise.get_noise_2d(x, y) * 0.5 + 0.5
			var alpha := clampf((value - nebula_density) / range_size, 0.0, 1.0)
			alpha = pow(alpha, 2.0) * nebula_max_alpha
			image.set_pixel(x, y, Color(nebula_tint.r, nebula_tint.g, nebula_tint.b, alpha))
	return ImageTexture.create_from_image(image)

func _process(delta: float) -> void:
	if _tex_back != null:
		_back_offset += _back_speed * delta
		_mid_offset += _mid_speed * delta
		_stars_offset += _stars_speed * delta
		for prop in _props:
			prop.position.x -= float(prop.speed) * delta
			var width: float = prop.texture.get_width() * _tex_scale
			if prop.position.x < -width:
				prop.position.x += VIEW_SIZE.x + width * 2.0
		queue_redraw()
		return
	if base_speed > 0.0:
		for i in _stars.size():
			var star := _stars[i]
			star.x -= base_speed * star.z * delta
			if star.x < -2.0:
				star.x += VIEW_SIZE.x + 4.0
				star.y = _rng.randf() * VIEW_SIZE.y
			_stars[i] = star
		queue_redraw()

func _draw() -> void:
	if _tex_back != null:
		_draw_textured()
		return
	if _nebula != null:
		draw_texture_rect(_nebula, Rect2(Vector2.ZERO, VIEW_SIZE), false)
	for star in _stars:
		var size := 1.0 if star.z < 0.7 else 2.0
		var color := star_tint.lerp(Color.WHITE, star.z)
		draw_rect(Rect2(Vector2(roundf(star.x), roundf(star.y)), Vector2(size, size)), color)

func _draw_textured() -> void:
	var tile: Vector2 = _tex_back.get_size() * _tex_scale
	var y := floorf((VIEW_SIZE.y - tile.y) / 2.0)
	var offset := fposmod(_back_offset, tile.x)
	draw_texture_rect(_tex_back, Rect2(Vector2(-offset, y), tile), false)
	draw_texture_rect(_tex_back, Rect2(Vector2(-offset + tile.x, y), tile), false)
	if _tex_mid != null:
		var mid_tile: Vector2 = _tex_mid.get_size() * _tex_scale
		var mid_offset := fposmod(_mid_offset, mid_tile.x)
		draw_texture_rect(_tex_mid, Rect2(Vector2(-mid_offset, y), mid_tile), false)
		draw_texture_rect(_tex_mid, Rect2(Vector2(-mid_offset + mid_tile.x, y), mid_tile), false)
	if _tex_stars != null:
		var stars_tile: Vector2 = _tex_stars.get_size() * _tex_scale
		var stars_offset := fposmod(_stars_offset, stars_tile.x)
		draw_texture_rect(_tex_stars, Rect2(Vector2(-stars_offset, y), stars_tile), false)
		draw_texture_rect(_tex_stars, Rect2(Vector2(-stars_offset + stars_tile.x, y), stars_tile), false)
	for prop in _props:
		var tex: Texture2D = prop.texture
		var size: Vector2 = tex.get_size() * _tex_scale
		var position: Vector2 = prop.position - size / 2.0
		draw_texture_rect(tex, Rect2(position, size), false)
