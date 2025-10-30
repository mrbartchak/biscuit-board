class_name Board
extends Control

signal drop_succeeded(drop_score: int)

const GRID_SIZE: Vector2i = Vector2i(5,5)
@export var tile_scene: PackedScene
@onready var tile_grid: GridContainer = $TileGrid


func _ready() -> void:
	_init_tile_grid()


func _init_tile_grid() -> void:
	for y in GRID_SIZE.y:
		for x in GRID_SIZE.x:
			var tile: Tile = tile_scene.instantiate()
			tile.set_grid_position(Vector2i(x,y))
			tile.hover_attempted.connect(_on_hover_attempted)
			tile.drop_attempted.connect(_on_drop_attempted)
			tile.mouse_exited_tile.connect(_on_mouse_exited_tile)
			tile_grid.add_child(tile)


func _is_within_grid_bounds(target_tile: Tile, offsets: Array[Vector2i]) -> bool:
	for offset in offsets:
		var test_postition: Vector2i =  target_tile.get_grid_postiion() + offset
		if test_postition.x >= GRID_SIZE.x or test_postition.x < 0:
			return false
		if test_postition.y >= GRID_SIZE.y or test_postition.y < 0:
			return false
	return true


func _is_valid_drop_position(target_tile: Tile, offsets: Array[Vector2i]) -> bool:
	for offset in offsets:
		var test_postition: Vector2i = target_tile.get_grid_postiion() + offset
		var test_tile: Tile = _get_tile_at(test_postition)
		if test_tile.is_occupied():
			return false
	return true

func _score_tiles(base_score: int, dropped_tiles: Array[Tile]) -> int:
	var drop_score := 0
	for tile in dropped_tiles:
		drop_score += 10
	return drop_score


# ========== Callbacks ==========
func _on_hover_attempted(target_tile: Tile, offsets: Array[Vector2i]) -> void:
	if not _is_within_grid_bounds(target_tile, offsets):
		return
	if not _is_valid_drop_position(target_tile, offsets):
		return
	var hovered_tiles = _get_tiles_from_offsets(target_tile, offsets)
	_highlight_tiles_ok(hovered_tiles)

func _on_drop_attempted(target_tile: Tile, offsets: Array[Vector2i], drop_texture: Texture2D) -> void:
	if not _is_within_grid_bounds(target_tile, offsets):
		return
	if not _is_valid_drop_position(target_tile, offsets):
		return
	var dropped_tiles = _get_tiles_from_offsets(target_tile, offsets)
	_set_tiles_occupied(dropped_tiles)
	
	var block_visual := TextureRect.new()
	block_visual.texture = drop_texture
	block_visual.expand_mode = TextureRect.EXPAND_KEEP_SIZE
	block_visual.stretch_mode = TextureRect.STRETCH_KEEP
	block_visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block_visual.position = target_tile.position + Vector2(6,6)
	$VisualDropLayer.add_child(block_visual)
	
	block_visual.pivot_offset = block_visual.size * 0.5
	block_visual.scale = Vector2(0.8, 0.8)
	var tween := create_tween()
	tween.tween_property(block_visual, "scale", Vector2.ONE, 0.15)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)
	
	drop_succeeded.emit(_score_tiles(10, dropped_tiles))

func _on_mouse_exited_tile(target_tile: Tile) -> void:
	_clear_all_tile_highlights()



# ========== Helpers ==========
func _set_tiles_occupied(tiles: Array[Tile]) -> void:
	for tile in tiles:
		tile.set_occupied(true)

func _highlight_tiles_ok(tiles: Array[Tile]) -> void:
	for tile in tiles:
		tile.highlight_ok()

func _clear_all_tile_highlights() -> void:
	for tile: Tile in tile_grid.get_children():
		if not tile.is_occupied():
			tile.hightlight_clear()

func _get_tiles_from_offsets(target_tile: Tile, offsets: Array[Vector2i]) -> Array[Tile]:
	var ret: Array[Tile] = []
	for offset in offsets:
		ret.append(_get_tile_at(target_tile.get_grid_postiion() + offset))
	return ret

func _get_tile_at(pos: Vector2i) -> Tile:
	for tile: Tile in tile_grid.get_children():
		if tile.get_grid_postiion() == pos:
			return tile
	return null
