extends Button
class_name RetryButton

@export var invoice: String = ''
@export var server: String = 'http://127.0.0.1'
@export var port: int = 10090
var defaut_text: String = 'Gửi lại'
var hover_text: String = defaut_text
var message: String

signal request_started
signal request_finished

enum {SUCCESS, FAILED, LOADING}
@onready var status: int:
	get:
		return status
	set(new_status):
		status = new_status
		if status == SUCCESS:
			defaut_text = '✅'
			self.disabled = true
		elif status == FAILED:
			defaut_text = '❌'
			self.disabled = false
		else:
			defaut_text = '🔄'
			self.disabled = true

@onready var http_request: HTTPRequest = $HTTPRequest

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.pressed.connect(self._on_button_pressed)
	http_request.request_completed.connect(self._on_request_completed)

func _on_button_pressed() -> void:
	request_started.emit()
	var error: Error = http_request.request(
		server+':'+str(port), 
		[], 
		HTTPClient.METHOD_POST, 
		JSON.stringify({"invoice": invoice})
	)
	if error != OK:
		push_error("Post error ", error_string(error))
		status = FAILED
		request_finished.emit()
	else:
		status = LOADING

func resend() -> void:
	if !self.disabled:
		self._on_button_pressed()

func _on_request_completed(_result, _response_code, _headers, body) -> void:
	if body:
		var response = JSON.parse_string(body.get_string_from_utf8())
		self.message = response["message"]
		if response["state"] == "OK":
			status = SUCCESS
		else:
			status = FAILED
	else:
		status = FAILED
	request_finished.emit()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if is_hovered() and not self.disabled:
		self.text = hover_text
	else:
		self.text = defaut_text
