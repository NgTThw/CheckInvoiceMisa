extends LineEdit
class_name LineEditPath

@export var fillter: PackedStringArray = []

func _ready() -> void:
	get_viewport().files_dropped.connect(_on_file_dropped)

func _on_file_dropped(val: PackedStringArray):
	var pos: Vector2 = get_local_mouse_position()
	if pos.x > 0 and pos.y > 0 and pos.x < self.size.x and pos.y < self.size.y:
		if fillter:
			for path in val:
				if path.get_extension() in fillter:
					self.text = path
					break
		else:
			self.text = val[0]
