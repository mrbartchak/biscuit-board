extends Control


@export var offsets: Array[Vector2i]
@export var drop_texture: Texture2D

func _get_drag_data(_at_position: Vector2) -> Variant:
	var preview_texture = duplicate()
	var preview = Control.new()
	preview.add_child(preview_texture)
	set_drag_preview(preview)
	modulate.a = 0.75
	#preview.position += Vector2(10, 10)
	return {
		"type": "block",
		"offsets": offsets,
		"texture": drop_texture
	}

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		modulate.a = 1.0
