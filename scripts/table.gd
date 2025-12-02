extends GridContainer
class_name Table


@export var server_host: String = 'http://127.0.0.1'
@export var server_port: int = 10090

@onready var cell_resource = preload("res://scenes/table_cell.tscn")
@onready var btn_cell_resource = preload("res://scenes/retry_button.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func add_row(values: Array) -> void:
	for value in values:
		var cell = cell_resource.instantiate()
		cell.text = value
		self.add_child(cell)
	var btn_cell = btn_cell_resource.instantiate()
	btn_cell.invoice = values[4]
	btn_cell.server = server_host
	btn_cell.port = server_port
	self.add_child(btn_cell)


func clear() -> void:
	for child in self.get_children():
		if child is TableCell or child is RetryButton:
			child.queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
