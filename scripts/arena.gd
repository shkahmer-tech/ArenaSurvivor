extends Node2D
# Arena v3 - FULL SPACE look, to match the coloured Space Shooter Remastered ships.
# Replace scripts/arena.gd with this file (it replaces arena_v2.gd).
# Change nothing else in it. The arena NUMBERS are exactly the same as v2:
#
# NUMBERS (all in pixels):
#   Arena outer half-size : 1280  (floor is 10 x 10 tiles of 256 px)
#   Wall inner edge       : 1152  (the meteor ring sits in the wall band)
#   PLAY_LIMIT            : 1136  (= 1152 - 16 player collision radius)
#   (player.gd, enemy.gd and main.gd must all use 1136 too - see GUIDE.md)
#
# WHAT CHANGED vs v2:
#   - Floor is no longer asphalt: it is the pack's starfield background
#     (blue.png, with a few darkPurple.png tiles), tiled 256 x 256.
#   - The yellow road-dash cross is GONE: there are no roads in space.
#   - The red-brown brick wall is GONE: the visible boundary is now a ring
#     of grey meteors sitting in the wall band (1152 to 1280).
#   - The invisible collision walls are UNCHANGED: same place, same size.
#     Only the pictures changed, never the gameplay.
#
# FILES this script needs (copy them from the Space Shooter Remastered pack
# BEFORE you press Play - see GUIDE.md Step 7):
#   art/backgrounds/blue.png, art/backgrounds/darkPurple.png
#   art/props/meteorGrey_big1.png ... meteorGrey_big4.png
#   art/props/star1.png, art/props/star2.png, art/props/star3.png

const ARENA_HALF := 1280.0
const WALL_INNER := 1152.0
const PLAY_LIMIT := 1136.0
const FLOOR_TILE := 256
const FLOOR_TILES := 5
const WALL_CENTRE := 1216.0
const RING_STEP := 104.0

const BG_BLUE_TEX := preload("res://art/backgrounds/blue.png")
const BG_PURPLE_TEX := preload("res://art/backgrounds/darkPurple.png")
const METEOR_TEXS := [
	preload("res://art/props/meteorGrey_big1.png"),
	preload("res://art/props/meteorGrey_big2.png"),
	preload("res://art/props/meteorGrey_big3.png"),
	preload("res://art/props/meteorGrey_big4.png"),
]
const STAR_TEXS := [
	preload("res://art/props/star1.png"),
	preload("res://art/props/star2.png"),
	preload("res://art/props/star3.png"),
]

func _ready() -> void:
	_build_floor()
	_build_stars()
	_build_meteor_ring()
	_build_walls()

func _make_tileset() -> TileSet:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(FLOOR_TILE, FLOOR_TILE)
	var sources: Array[Texture2D] = [BG_BLUE_TEX, BG_PURPLE_TEX]
	for i in sources.size():
		var source := TileSetAtlasSource.new()
		source.texture = sources[i]
		source.texture_region_size = Vector2i(FLOOR_TILE, FLOOR_TILE)
		tileset.add_source(source)
		source.create_tile(Vector2i.ZERO)
	return tileset

func _build_floor() -> void:
	var layer := TileMapLayer.new()
	layer.tile_set = _make_tileset()
	layer.z_index = -10
	add_child(layer)
	for tx in range(-FLOOR_TILES, FLOOR_TILES):
		for ty in range(-FLOOR_TILES, FLOOR_TILES):
			var cell := Vector2i(tx, ty)
			if (tx * 7 + ty * 13) % 7 == 0:
				layer.set_cell(cell, 1, Vector2i.ZERO)
			else:
				layer.set_cell(cell, 0, Vector2i.ZERO)

func _build_stars() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in 40:
		var star := Sprite2D.new()
		star.texture = STAR_TEXS[i % STAR_TEXS.size()]
		star.position = Vector2(rng.randf_range(-1100.0, 1100.0), rng.randf_range(-1100.0, 1100.0))
		star.scale = Vector2.ONE * rng.randf_range(0.7, 1.4)
		star.rotation = rng.randf_range(0.0, TAU)
		star.z_index = -9
		add_child(star)

func _build_meteor_ring() -> void:
	var count := int((WALL_CENTRE * 2.0) / RING_STEP) + 1
	for i in count:
		var offset := -WALL_CENTRE + float(i) * RING_STEP
		_add_meteor(Vector2(offset, -WALL_CENTRE), i)
		_add_meteor(Vector2(offset, WALL_CENTRE), i + 1)
		_add_meteor(Vector2(-WALL_CENTRE, offset), i + 2)
		_add_meteor(Vector2(WALL_CENTRE, offset), i + 3)

func _add_meteor(pos: Vector2, seed_index: int) -> void:
	var meteor := Sprite2D.new()
	meteor.texture = METEOR_TEXS[seed_index % METEOR_TEXS.size()]
	meteor.position = pos
	meteor.rotation_degrees = float((seed_index * 47) % 360)
	meteor.z_index = -5
	add_child(meteor)

func _build_walls() -> void:
	var half := ARENA_HALF
	var thick := ARENA_HALF - WALL_INNER
	var wall_centre := WALL_INNER + thick / 2.0
	var length := half * 2.0
	_add_wall(Vector2(0, -wall_centre), Vector2(length, thick))
	_add_wall(Vector2(0, wall_centre), Vector2(length, thick))
	_add_wall(Vector2(-wall_centre, 0), Vector2(thick, length))
	_add_wall(Vector2(wall_centre, 0), Vector2(thick, length))

func _add_wall(pos: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = pos
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)
	add_child(body)
