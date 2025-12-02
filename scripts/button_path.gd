extends Button

@export var target: LineEdit
# Called when the node enters the scene tree for the first time.

var file_dialog: FileDialog = FileDialog.new()

signal file_dialog_canceled
signal file_dialog_confirmed

func _ready() -> void:
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.use_native_dialog = true
	file_dialog.clear_filters()
	file_dialog.add_filter("*.xlsx, *.xls", "Excel")
	self.add_child(file_dialog)
	file_dialog.file_selected.connect(on_file_dialog_file_selected)
	file_dialog.canceled.connect(file_dialog_canceled.emit)
	self.pressed.connect(on_self_pressed)

func on_file_dialog_file_selected(path: String) -> void:
	if target:
		target.text = path
	file_dialog_confirmed.emit()
	#get_tree().paused = false

func on_self_pressed() -> void:
	file_dialog.popup_centered()
	#get_tree().paused = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
