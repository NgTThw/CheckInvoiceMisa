extends LineEdit
class_name TableCell

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.focus_exited.connect(self.deselect)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
