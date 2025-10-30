class_name BlockQueue
extends Control

@export var block_scene_small : PackedScene
@export var block_scene_medium : PackedScene
@export var block_scene_large : PackedScene

var _current_block: Node = null
var _block_pool: Array[PackedScene] = []

@export var float_height: float = 3.0
@export var float_speed: float = 1.25
var base_y: float

@onready var _block_container: CenterContainer = $BlockContainer

func _ready() -> void:
	_block_pool = [
		block_scene_small,
		block_scene_medium,
		block_scene_large
	]
	_spawn_block(_block_pool.pick_random())
	base_y = _block_container.global_position.y
	var tween = create_tween().set_loops()
	tween.tween_property(_block_container, "global_position:y", base_y - float_height, float_speed).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_block_container, "global_position:y", base_y, float_speed).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func change_block() -> void:
	_free_current_block()
	_spawn_block(_block_pool.pick_random())

func _spawn_block(block_scene: PackedScene) -> void:
	_current_block = block_scene.instantiate()
	_block_container.add_child(_current_block)

func _free_current_block() -> void:
	_block_container.get_child(0).free()
	_current_block = null
