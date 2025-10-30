class_name Tile
extends TextureRect

signal hover_attempted(tile: Tile, offsets: Array[Vector2i])
signal drop_attempted(tile: Tile, offsets: Array[Vector2i], drop_texture: Texture2D)
signal mouse_exited_tile(tile: Tile)

@export var even_tile_texture: Texture2D
@export var odd_tile_texture: Texture2D

var _occupied: bool = false
var _grid_position: Vector2i

@onready var filter: ColorRect = $Filter

func _ready() -> void:
	hightlight_clear()

func get_grid_postiion() -> Vector2i:
	return _grid_position

func set_grid_position(pos: Vector2i) -> void:
	_grid_position = pos
	if (_grid_position.x + _grid_position.y) % 2 == 0:
		texture = even_tile_texture
	else:
		texture = odd_tile_texture

func set_occupied(v: bool) -> void:
	_occupied = v
	#highlight_occupied()
	hightlight_clear()

func is_occupied() -> bool:
	return _occupied

func highlight_ok() -> void:
	filter.visible = true
	filter.modulate = Color.LIGHT_GREEN

func highlight_bad() -> void:
	filter.visible = true
	filter.modulate = Color.LIGHT_CORAL

func highlight_occupied() -> void:
	filter.visible = true
	filter.modulate = Color.DARK_SLATE_GRAY

func hightlight_clear() -> void:
	filter.visible = false






func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if data["type"] != "block":
		return false
	hover_attempted.emit(self, data["offsets"])
	print(data["offsets"])
	return true

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	drop_attempted.emit(self, data["offsets"], data["texture"])
	print("drop attempted at: ", _grid_position.x, ",", _grid_position.y)


func _on_mouse_exited() -> void:
	mouse_exited_tile.emit(self)
