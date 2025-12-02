extends Control


@onready var button_check: Button = %ButtonCheck
@onready var path_misa: LineEditPath = %PathMisa
@onready var path_htparking: LineEditPath = %PathHTParking
@onready var htparking_table: Table = %HTParkingTable
@onready var misa_table: Table = %MisaTable
@onready var htparking_total: Label = %HTParkingTotal
@onready var misa_total: Label = %MisaTotal
@onready var button_htparking_send_all: Button = %ButtonHTSendAll
@onready var fill_disabled: FillDisabled = $FillDisabled

var cache: String = "res://cache.res"
var config: String = "res://config.json"

var request_count: int = 0
var thread: Thread = Thread.new()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if FileAccess.file_exists(cache):
		var cache_data: Resource = load(cache)
		path_htparking.text = cache_data['htparking_path']
		path_misa.text = cache_data['misa_path']
	else:
		_save_cache()
	if FileAccess.file_exists(config):
		var config_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(config))
		htparking_table.server_host = config_data["host"]
		htparking_table.server_port = config_data["port"]
	else:
		_save_config()
	htparking_total.text = '0'
	misa_total.text = '0'
	path_htparking.fillter = ["xlsx", "xls"]
	path_misa.fillter = ["xlsx", "xls"]
	button_check.pressed.connect(_on_button_check_pressed)
	button_htparking_send_all.pressed.connect(_on_button_htparking_send_all_pressed)
	%ButtonPathHTParking.pressed.connect(fill_disabled.show)
	%ButtonPathMisa.pressed.connect(fill_disabled.show)
	%ButtonPathHTParking.file_dialog_confirmed.connect(_on_file_dialog_changed)
	%ButtonPathMisa.file_dialog_confirmed.connect(_on_file_dialog_changed)
	%ButtonPathHTParking.file_dialog_canceled.connect(_on_file_dialog_changed)
	%ButtonPathMisa.file_dialog_canceled.connect(_on_file_dialog_changed)

func check_input_valid() -> Error:
	var check_msg: String = ""
	if not FileAccess.file_exists(path_misa.text):
		path_misa["theme_override_styles/normal"].border_color = Color.RED
		if not path_misa.text:
			check_msg = "Đường dẫn file báo cáo Misa không thể để trống\n"
		else:
			check_msg = "Đường dẫn file báo cáo Misa không hợp lệ hoặc file không tồn tại\n"
	else:
		path_misa["theme_override_styles/normal"].border_color = Color("0086edc9")
	if not FileAccess.file_exists(path_htparking.text):
		path_htparking["theme_override_styles/normal"].border_color = Color.RED
		if not path_htparking.text:
			check_msg += "Đường dẫn file báo cáo HTParking không thể để trống\n"
		else:
			check_msg += "Đường dẫn file báo cáo HTParking không hợp lệ hoặc file không tồn tại\n"
	else:
		path_htparking["theme_override_styles/normal"].border_color = Color("0086edc9")

	if check_msg:
		OS.alert(check_msg, "Đầu vào không hợp lệ")
		return FAILED
	return OK

func _on_button_check_pressed() -> void:
	if check_input_valid() != OK:
		return
	button_check.disabled = true
	htparking_table.clear()
	misa_table.clear()
	thread.start(check_data)


func check_data() -> void:
	var total: int = 0
	var invoice_misa: PackedStringArray
	var invoice_htparking: PackedStringArray
	var excel_misa: Dictionary = ExcelReader.new(path_misa.text).worksheet['sheet1']
	for row in range(6, excel_misa['max_row']):
		var invoice: String = excel_misa.get('K'+str(row), '')
		if invoice:
			invoice_misa.append(invoice)
		else:
			break
	var excel_htparking: Dictionary = ExcelReader.new(path_htparking.text).worksheet['sheet2']
	var count: int = 0
	for row in range(8, excel_htparking['max_row']):
		var stt: String = excel_htparking.get('A'+str(row), '')
		var invoice: String = excel_htparking.get('R'+str(row), '')
		if stt:
			if invoice:
				invoice_htparking.append(invoice)
				if invoice not in invoice_misa:
					var price: String = excel_htparking.get('N'+str(row), '')
					count += 1
					htparking_table.add_row.call_deferred([
						str(count), 
						excel_htparking.get('C'+str(row), ''),
						excel_htparking.get('F'+str(row), '')+' '+excel_htparking.get('G'+str(row), ''),
						excel_htparking.get('H'+str(row), '')+' '+excel_htparking.get('I'+str(row), ''),
						invoice,
						format_money(price)
					])
					total += int(price)
		else:
			break
	htparking_total.set_text.call_deferred(format_money(str(total)))
	total = 0
	count = 0
	for row in range(6, excel_misa['max_row']):
		var invoice: String = excel_misa.get('K'+str(row), '')
		if invoice: 
			if invoice not in invoice_htparking:
				var price: String = excel_misa.get('I'+str(row), '')
				count += 1
				misa_table.add_row.call_deferred([
					str(count),
					excel_misa.get('B'+str(row), ''),
					excel_misa.get('M'+str(row), ''),
					excel_misa.get('N'+str(row), ''),
					invoice,
					format_money(price)
				])
				total += int(price)
		else:
			break
	misa_total.set_text.call_deferred(format_money(str(total)))
	button_check.set_disabled.call_deferred(false)
	self._connect_request.call_deferred()
	thread.wait_to_finish.call_deferred()

func _connect_request() -> void:
	for child in htparking_table.get_children():
		if child is RetryButton:
			child.request_started.connect(request_start)
			child.request_finished.connect(request_finished)

func _on_button_htparking_send_all_pressed() -> void:
	var any_child: bool = false
	for child in htparking_table.get_children():
		if child is RetryButton:
			child.resend()
			any_child = true
	if any_child:
		button_htparking_send_all.disabled = true

func request_start() -> void:
	request_count += 1
	button_check.disabled = true

func request_finished() -> void:
	request_count -= 1
	if request_count == 0:
		button_check.disabled = false
		button_htparking_send_all.disabled = false

func _on_file_dialog_changed() -> void:
	fill_disabled.hide()

func _save_cache() -> void:
	var packed: PackedDataContainer = PackedDataContainer.new()
	packed.pack({"htparking_path": path_htparking.text, "misa_path": path_misa.text})
	ResourceSaver.save(packed, cache)

func _save_config() -> void:
	var data: String = JSON.stringify({"host": htparking_table.server_host, "port": htparking_table.server_port})
	var file: FileAccess = FileAccess.open(config, FileAccess.WRITE)
	if file:
		file.store_string(data)
		file.close()

func _exit_tree() -> void:
	_save_cache()
	_save_config()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func format_money(num: String) -> String:
	var result: String = ''
	for i in range(len(num)-1, -1, -1):
		result = num[i] + result
		if i > 0 and (len(num)-i) % 3 == 0:
			result = ',' + result
	return result
